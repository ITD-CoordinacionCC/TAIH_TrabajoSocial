import { Component, DestroyRef, inject, signal } from '@angular/core';
import { HttpClient, HttpErrorResponse, HttpHeaders, HttpParams } from '@angular/common/http';
import { FormsModule } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import * as signalR from '@microsoft/signalr';
import operationsJson from './operations.json';

type Value = string | number | boolean | null;
type Row = Record<string, unknown>;
interface JsonApiResource {
  type: string;
  attributes: Row;
}
type ApiResponse = Row | Row[] | { data: JsonApiResource | JsonApiResource[] | null } | null;

function unwrap(response: ApiResponse): Row | Row[] | null {
  if (!response || Array.isArray(response) || !('data' in response)) return response;
  const data = response.data as JsonApiResource | JsonApiResource[] | null;
  if (data === null) return null;
  if (Array.isArray(data)) return data.map(resource => resource.attributes);
  return data.attributes;
}
interface Field {
  name: string;
  location: string;
  type: string;
  required?: boolean;
  enum?: Value[];
  minimum?: number;
  maximum?: number;
  minLength?: number;
  maxLength?: number;
  default?: Value;
}
interface Operation {
  path: string;
  method: string;
  fields: Field[];
  base?: string;   // prefijo bajo /api/ (default "trabajo-social/"); "" para endpoints de integración
}
interface Notificacion {
  id: string;
  tipo: string;       // "solicitud" | "aviso"
  folio?: string;
  modulo?: string;
  resumen: string;
  fecha: string;
}

// Endpoints de integración (fuera de /api/trabajo-social/). base: '' => /api/<path>.
const integracionOps: Operation[] = [
  { base: '', path: 'solicitudes-intervencion', method: 'GET', fields: [
    { name: 'estado', location: 'query', type: 'string', required: false,
      enum: ['PENDIENTE', 'EN_PROCESO', 'ATENDIDA', 'RECHAZADA'] } ] },
  { base: '', path: 'solicitudes-intervencion/{folio}', method: 'GET', fields: [
    { name: 'folio', location: 'path', type: 'string', required: true } ] },
  { base: '', path: 'externa/v1/avisos', method: 'GET', fields: [] },
  { base: '', path: 'personal', method: 'GET', fields: [
    { name: 'rol', location: 'query', type: 'string', required: false } ] },
  { base: '', path: 'equipo-egreso/{folio}', method: 'GET', fields: [
    { name: 'folio', location: 'path', type: 'string', required: true } ] },
];

const operations: Operation[] = [...operationsJson, ...integracionOps];
const groups = [
  { title: 'Atención', items: [
    ['orientaciones', 'Orientaciones', 'message'],
    ['donadores', 'Donadores', 'heart'],
    ['tramites', 'Trámites', 'clipboard'],
    ['derivaciones', 'Derivaciones', 'arrow'],
    ['quejas', 'Quejas', 'flag'],
    ['notas-sociales', 'Notas sociales', 'file'],
  ] },
  { title: 'Egreso y seguimiento', items: [
    ['planes-egreso', 'Planes de egreso', 'door'],
    ['seguimientos', 'Seguimientos', 'calendar'],
    ['validaciones-prequirurgicas', 'Validación prequirúrgica', 'clipboard'],
    ['formatos-egreso-rn', 'Egreso neonatal', 'heart'],
  ] },
  { title: 'Situaciones especiales', items: [
    ['crisis', 'Intervención en crisis', 'flag'],
    ['contactos-familiares', 'Contactos familiares', 'users'],
    ['identificaciones', 'Identificaciones', 'users'],
    ['avisos-autoridad', 'Avisos a la autoridad', 'flag'],
    ['defunciones', 'Atención por defunción', 'heart'],
  ] },
  { title: 'Documentos y consultas', items: [
    ['informes', 'Informes sociales', 'file'],
    ['estudios', 'Estudios socioeconómicos', 'clipboard'],
    ['estadisticas', 'Estadísticas', 'chart'],
    ['quirofano', 'Dictamen para Quirófano', 'clipboard'],
    ['piso', 'Formato para Piso', 'file'],
  ] },
  { title: 'Integración (otros módulos)', items: [
    ['solicitudes-intervencion', 'Solicitudes recibidas', 'arrow'],
    ['externa', 'Avisos recibidos', 'flag'],
    ['personal', 'Personal por rol', 'users'],
    ['equipo-egreso', 'Equipo de egreso', 'clipboard'],
  ] },
];

const actionLabels: Record<string, string> = {
  'GET donadores/{gestion}/resultados': 'Consultar resultados de donadores',
  'POST donadores/{gestion}/resultados': 'Registrar resultado de donador',
  'PATCH planes-egreso/{uuid}/apoyo': 'Actualizar apoyo de egreso',
  'PATCH planes-egreso/{uuid}/sin-red': 'Gestionar egreso sin red',
  'PATCH informes/{uuid}/firma': 'Firmar informe',
  'PATCH formatos-egreso-rn/{uuid}/firma': 'Firmar formato',
  'PATCH formatos-egreso-rn/{uuid}/autorizacion': 'Autorizar formato',
};

const fieldLabels: Record<string, string> = {
  uuid: 'Folio (UUID)', caso: 'Caso (UUID)', gestion: 'Gestión de donadores (UUID)',
  paciente: 'ID del paciente', pacienteMadre: 'ID de la madre', pacienteBebe: 'ID del bebé',
  cirugiaRef: 'Referencia de cirugía', limite: 'Registros por página', offset: 'Desplazamiento',
  hasta: 'Hasta (exclusivo)', tramite: 'Trámite', medicoLegal: 'Médico-legal',
  acompanamiento: 'Acompañamiento', anonima: 'Anónima', moduloDestino: 'Módulo de destino',
  proximoContacto: 'Próximo contacto', clasificacionVigente: 'Clasificación vigente',
  quienRecibe: 'Quién recibe', revisionCitas: 'Revisión de citas', numeroOficio: 'Número de oficio',
};

@Component({
  selector: 'taih-app',
  imports: [FormsModule],
  templateUrl: './trabajo-social.html',
})
export class TrabajoSocialApp {
  private readonly http = inject(HttpClient);
  private readonly destroyRef = inject(DestroyRef);
  private requestVersion = 0;
  private previousWrite?: { signature: string; key: string; confirmed: boolean };
  readonly groups = groups;
  readonly selected = signal('orientaciones');
  readonly active = signal(operations.find(item => item.path === 'orientaciones' && item.method === 'GET')!);
  readonly loading = signal(false);
  readonly connection = signal<'idle' | 'online' | 'error'>('idle');
  readonly result = signal<Row[] | null>(null);
  readonly selectedRow = signal<Row | null>(null);
  readonly message = signal<{ text: string; error: boolean } | null>(null);
  readonly caseUuid = signal('');
  readonly caseResults = signal<Row[] | null>(null);
  readonly caseMessage = signal('');
  readonly caseLoading = signal(false);
  readonly token = signal('');
  readonly mobileNav = signal(false);
  readonly notificaciones = signal<Notificacion[]>([]);   // tiempo real (SignalR)
  tokenInput = '';
  patientId: number | null = null;
  values: Record<string, Value> = this.initialValues(this.active());

  constructor() {
    // Tiempo real: nos suscribimos al hub y recibimos avisos de nuevas solicitudes/avisos.
    const conn = new signalR.HubConnectionBuilder()
      .withUrl('/hubs/notificaciones')
      .withAutomaticReconnect()
      .build();
    conn.on('nuevaNotificacion', (n: Omit<Notificacion, 'id'>) =>
      this.notificaciones.update(list => [{ ...n, id: crypto.randomUUID() }, ...list].slice(0, 6)));
    conn.start().catch(() => { /* la API puede no estar arriba todavía */ });
    this.destroyRef.onDestroy(() => { conn.stop().catch(() => {}); });
  }

  descartarNotificacion(id: string): void {
    this.notificaciones.update(list => list.filter(n => n.id !== id));
  }

  get title(): string {
    return groups.flatMap(group => group.items).find(item => item[0] === this.selected())?.[1] ?? 'Trabajo Social';
  }

  get available(): Operation[] {
    const resource = this.selected();
    return operations.filter(item => item.path.split('/')[0] === resource)
      .sort((a, b) => this.rank(a) - this.rank(b));
  }

  get columns(): string[] {
    const rows = this.result();
    if (!rows?.length) return [];
    const keys = [...new Set(rows.flatMap(Object.keys))];
    const priority = ['uuid', 'paciente', 'fecha', 'estado', 'tipo', 'tema', 'dictamen', 'caso'];
    return [...priority.filter(key => keys.includes(key)), ...keys.filter(key => !priority.includes(key))].slice(0, 6);
  }

  get paginated(): boolean {
    return this.active().fields.some(field => field.name.toLowerCase() === 'offset');
  }

  get offset(): number { return Number(this.values['Offset'] ?? 0); }
  get limit(): number { return Number(this.values['Limite'] || 50); }

  navigate(resource: string): void {
    this.selected.set(resource);
    this.mobileNav.set(false);
    this.choose(this.available[0]);
  }

  choose(operation: Operation, row?: Row): void {
    this.requestVersion++;
    this.active.set(operation);
    this.values = this.initialValues(operation, row);
    this.result.set(null);
    this.selectedRow.set(null);
    this.message.set(null);
    this.loading.set(false);
  }

  action(operation: Operation): string {
    const explicit = actionLabels[`${operation.method} ${operation.path}`];
    if (explicit) return explicit;
    if (operation.path.endsWith('/pdf')) return 'Descargar PDF';
    if (operation.method === 'PATCH') return 'Actualizar registro';
    if (operation.method === 'POST') return 'Nuevo registro';
    return 'Consultar registros';
  }

  label(name: string): string {
    const key = name.charAt(0).toLowerCase() + name.slice(1);
    return fieldLabels[key] ?? (name.charAt(0).toUpperCase() + name.slice(1))
      .replace(/([a-záéíóú])([A-Z])/g, '$1 $2').replace(/ Ref$/, ' de referencia');
  }

  inputType(field: Field): string {
    if (field.type === 'date-time') return 'datetime-local';
    if (['int32', 'int64', 'number', 'double', 'float'].includes(field.type)) return 'number';
    return 'text';
  }

  display(value: unknown): string {
    if (value === undefined || value === null || value === '') return '—';
    if (typeof value === 'boolean') return value ? 'Sí' : 'No';
    if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) {
      const utc = /(?:Z|[+-]\d\d:\d\d)$/i.test(value) ? value : value + 'Z';
      const date = new Date(utc);
      if (!Number.isNaN(+date)) return date.toLocaleString('es-MX', { dateStyle: 'medium', timeStyle: 'short' });
    }
    if (typeof value === 'object') return JSON.stringify(value);
    return String(value);
  }

  entries(row: Row): [string, unknown][] { return Object.entries(row); }

  saveToken(): void {
    this.token.set(this.tokenInput.trim().replace(/^Bearer\s+/i, ''));
    this.tokenInput = '';
    this.resetSessionData();
  }

  clearToken(): void {
    this.tokenInput = '';
    this.token.set('');
    this.resetSessionData();
  }

  private resetSessionData(): void {
    this.previousWrite = undefined;
    this.caseUuid.set('');
    this.caseResults.set(null);
    this.caseMessage.set('');
    this.choose(this.active());
  }

  async findCases(): Promise<void> {
    if (!this.patientId || !Number.isInteger(this.patientId) || this.patientId < 1 || this.caseLoading()) return;
    this.caseLoading.set(true);
    this.caseMessage.set('');
    this.caseResults.set(null);
    const identity = this.token();
    const patientId = this.patientId;
    try {
      const response = await firstValueFrom(this.http.get<ApiResponse>(`/api/casos/paciente/${patientId}`, {
        headers: this.headers(),
      }).pipe(takeUntilDestroyed(this.destroyRef)));
      const rows = unwrap(response);
      this.connection.set('online');
      if (identity === this.token()) this.caseResults.set(Array.isArray(rows) ? rows : rows ? [rows] : []);
    } catch (error) {
      if (identity === this.token()) this.caseMessage.set(await this.describeError(error));
    } finally {
      this.caseLoading.set(false);
    }
  }

  selectCase(row: Row): void {
    if (typeof row['uuid'] === 'string') {
      this.caseUuid.set(row['uuid']);
      for (const field of this.active().fields) {
        if (field.location === 'query' && field.name.toLowerCase() === 'caso') this.values[field.name] = row['uuid'];
        if (field.name.toLowerCase() === 'paciente' && typeof row['idPaciente'] === 'number') {
          this.values[field.name] = row['idPaciente'];
        }
      }
    }
  }

  clearCase(): void {
    this.caseUuid.set('');
    for (const field of this.active().fields) {
      if (field.location === 'query' && field.name.toLowerCase() === 'caso') this.values[field.name] = '';
    }
  }

  async page(direction: number): Promise<void> {
    this.values['Offset'] = Math.max(0, this.offset + direction * this.limit);
    await this.submit(false);
  }

  async submit(resetPage = true): Promise<void> {
    if (this.loading()) return;
    const operation = this.active();
    const version = ++this.requestVersion;
    if (resetPage && this.paginated) this.values['Offset'] = 0;
    this.message.set(null);
    this.result.set(null);
    this.selectedRow.set(null);
    let path = operation.path;
    let params = new HttpParams();
    const body: Record<string, Value> = {};
    for (const field of operation.fields) {
      let value = this.values[field.name];
      if (typeof value === 'string') value = value.trim();
      if (value === undefined || value === null || value === '') {
        if (field.required) {
          this.message.set({ text: `Completa el campo ${this.label(field.name)}.`, error: true });
          return;
        }
        continue;
      }
      if (field.type === 'uuid' && (typeof value !== 'string' ||
          !/^[a-f\d]{8}(?:-[a-f\d]{4}){3}-[a-f\d]{12}$/i.test(value) || /^0(?:0|-)+$/.test(value))) {
        this.message.set({ text: `${this.label(field.name)} debe ser un UUID válido.`, error: true });
        return;
      }
      if (field.type === 'date-time') {
        const date = new Date(String(value));
        if (Number.isNaN(+date)) {
          this.message.set({ text: `Revisa la fecha de ${this.label(field.name)}.`, error: true });
          return;
        }
        value = date.toISOString();
      }
      if (field.location === 'path') path = path.replace(`{${field.name}}`, encodeURIComponent(String(value)));
      if (field.location === 'query') params = params.set(field.name, String(value));
      if (field.location === 'body') body[field.name] = value;
    }
    let headers = this.headers();
    let write: typeof this.previousWrite;
    if (operation.method !== 'GET') {
      const signature = JSON.stringify([operation.method, path, params.toString(), body]);
      if (this.previousWrite?.signature !== signature) {
        this.previousWrite = { signature, key: crypto.randomUUID(), confirmed: false };
      }
      write = this.previousWrite;
      headers = headers.set('Idempotency-Key', write.key);
    }
    const url = `/api/${operation.base ?? 'trabajo-social/'}${path}`;
    this.loading.set(true);
    try {
      if (operation.path.endsWith('/pdf')) {
        const pdf = await firstValueFrom(this.http.get(url, { headers, params, responseType: 'blob' })
          .pipe(takeUntilDestroyed(this.destroyRef)));
        if (version !== this.requestVersion) return;
        const link = document.createElement('a');
        const href = URL.createObjectURL(pdf);
        link.href = href;
        link.download = `${this.selected()}-${this.values['uuid']}.pdf`;
        link.click();
        setTimeout(() => URL.revokeObjectURL(href), 1000);
        this.message.set({ text: 'PDF descargado.', error: false });
      } else {
        const response = await firstValueFrom(this.http.request<ApiResponse>(operation.method, url, {
          headers, params, body: operation.method === 'GET' ? undefined : body,
        }).pipe(takeUntilDestroyed(this.destroyRef)));
        const data = unwrap(response);
        if (write) write.confirmed = true;
        if (version !== this.requestVersion) return;
        if (operation.method === 'GET') this.result.set(Array.isArray(data) ? data : data ? [data] : []);
        else this.message.set({ text: data && !Array.isArray(data)
          ? [data['mensaje'] || 'Operación registrada.', data['uuid'] ? `Folio: ${data['uuid']}` : ''].filter(Boolean).join(' ')
          : 'Operación registrada.', error: false });
      }
      this.connection.set('online');
    } catch (error) {
      const text = await this.describeError(error);
      if (version === this.requestVersion) this.message.set({ text, error: true });
    } finally {
      if (version === this.requestVersion) this.loading.set(false);
    }
  }

  newOperation(): void {
    if (!this.previousWrite?.confirmed) return;
    this.previousWrite = undefined;
    this.choose(this.active());
  }

  get canStartNew(): boolean { return this.active().method !== 'GET' && !!this.previousWrite?.confirmed; }

  private initialValues(operation: Operation, row?: Row): Record<string, Value> {
    return Object.fromEntries(operation.fields.map(field => {
      const name = field.name.toLowerCase();
      const folio = row?.['uuid'];
      const fromRow = field.location === 'path' && typeof folio === 'string' ? folio : undefined;
      const fromCase = field.location === 'query' && name === 'caso' ? this.caseUuid() : undefined;
      return [field.name, fromRow ?? fromCase ?? field.default ?? (name === 'limite' ? 50 : name === 'offset' ? 0 : '')];
    }));
  }

  private rank(item: Operation): number {
    return item.path.includes('/') ? 2 : item.method === 'GET' ? 0 : 1;
  }

  private headers(): HttpHeaders {
    const token = this.token();
    return token ? new HttpHeaders({ Authorization: `Bearer ${token}` }) : new HttpHeaders();
  }

  private async describeError(error: unknown): Promise<string> {
    if (!(error instanceof HttpErrorResponse)) return 'No se pudo completar la operación.';
    if (error.status === 0 || error.status === 502 || error.status === 504) {
      this.connection.set('error');
      return 'No hay conexión con la API. Comprueba que esté ejecutándose.';
    }
    this.connection.set('online');
    if (error.status === 401) return 'Inicia sesión con Seguridad o proporciona un token vigente.';
    if (error.status === 403) return 'Tu cuenta no tiene permiso para realizar esta operación.';
    if (error.status === 500) return 'La API devolvió un error interno. Verifica su configuración de Seguridad y base de datos.';
    let data = error.error;
    if (data instanceof Blob) {
      try { data = JSON.parse(await data.text()); } catch { data = null; }
    }
    if (data && typeof data === 'object') {
      if (data.errors) return Object.values(data.errors).flat().join(' ');
      if (data.detail || data.title) return String(data.detail ?? data.title);
      const result = unwrap(data);
      if (result && !Array.isArray(result) && result['mensaje']) return String(result['mensaje']);
    }
    return error.status === 404 ? 'No se encontró el registro solicitado.' : `No se completó la operación (HTTP ${error.status}).`;
  }
}
