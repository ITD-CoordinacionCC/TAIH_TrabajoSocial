import { Component, DestroyRef, computed, inject, signal } from '@angular/core';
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
  // #3 — cambiar estado de una solicitud (atender / en proceso / rechazar)
  { base: '', path: 'solicitudes-intervencion/{folio}/estado', method: 'PATCH', fields: [
    { name: 'folio', location: 'path', type: 'string', required: true },
    { name: 'estado', location: 'body', type: 'string', required: true,
      enum: ['EN_PROCESO', 'ATENDIDA', 'RECHAZADA'] },
    { name: 'trabajadorSocialUuid', location: 'body', type: 'uuid', required: false },
    { name: 'observaciones', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'externa/v1/avisos', method: 'GET', fields: [] },
  // Consultas a OTROS módulos (TS hace de puente: Expediente, Piso, Consulta Externa, Quirófano)
  { base: '', path: 'integracion/paciente/{pacienteUuid}/expediente', method: 'GET', fields: [
    { name: 'pacienteUuid', location: 'path', type: 'uuid', required: true } ] },
  { base: '', path: 'integracion/paciente/{pacienteUuid}/ubicacion', method: 'GET', fields: [
    { name: 'pacienteUuid', location: 'path', type: 'uuid', required: true } ] },
  { base: '', path: 'integracion/paciente/{pacienteUuid}/citas', method: 'GET', fields: [
    { name: 'pacienteUuid', location: 'path', type: 'uuid', required: true } ] },
  { base: '', path: 'integracion/cirugias', method: 'GET', fields: [
    { name: 'fecha', location: 'query', type: 'date', required: false },
    { name: 'pacienteUuid', location: 'query', type: 'uuid', required: false } ] },
  { base: '', path: 'personal', method: 'GET', fields: [
    { name: 'rol', location: 'query', type: 'string', required: false } ] },
  { base: '', path: 'equipo-egreso/{folio}', method: 'GET', fields: [
    { name: 'folio', location: 'path', type: 'string', required: true } ] },
  // #4 — solicitar equipo de egreso a Almacén (formulario de una partida)
  { base: '', path: 'equipo-egreso/form', method: 'POST', fields: [
    { name: 'folioReferencia', location: 'body', type: 'string', required: true },
    { name: 'caso', location: 'body', type: 'uuid', required: false },
    { name: 'pacienteUuid', location: 'body', type: 'uuid', required: true },
    { name: 'fechaRequerida', location: 'body', type: 'string', required: false },
    { name: 'claveEquipo', location: 'body', type: 'string', required: true },
    { name: 'cantidad', location: 'body', type: 'number', required: true, minimum: 1 },
    { name: 'receptorNombre', location: 'body', type: 'string', required: true },
    { name: 'receptorRelacion', location: 'body', type: 'string', required: true },
    { name: 'indicacionReferencia', location: 'body', type: 'string', required: true },
    { name: 'indicacionPersonalUuid', location: 'body', type: 'uuid', required: true } ] },
];

// --- Recursos Humanos (P3): se exponen en el front (base '' => /api/<path>) ---
const rhOps: Operation[] = [
  // Empleados
  { base: '', path: 'empleados', method: 'GET', fields: [
    { name: 'area', location: 'query', type: 'uuid', required: false },
    { name: 'estado', location: 'query', type: 'string', required: false, enum: ['Activo', 'Baja'] } ] },
  { base: '', path: 'empleados/{uuid}', method: 'GET', fields: [
    { name: 'uuid', location: 'path', type: 'uuid', required: true } ] },
  { base: '', path: 'empleados', method: 'POST', fields: [
    { name: 'nombre', location: 'body', type: 'string', required: true },
    { name: 'curp', location: 'body', type: 'string', required: false },
    { name: 'contacto', location: 'body', type: 'string', required: false },
    { name: 'puesto', location: 'body', type: 'uuid', required: true },
    { name: 'area', location: 'body', type: 'uuid', required: true },
    { name: 'tipoContrato', location: 'body', type: 'string', required: false },
    { name: 'fechaIngreso', location: 'body', type: 'date-time', required: true },
    { name: 'especialidad', location: 'body', type: 'string', required: false },
    { name: 'cedulaProfesional', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'empleados', method: 'PATCH', fields: [
    { name: 'uuid', location: 'body', type: 'uuid', required: true },
    { name: 'nombre', location: 'body', type: 'string', required: false },
    { name: 'curp', location: 'body', type: 'string', required: false },
    { name: 'contacto', location: 'body', type: 'string', required: false },
    { name: 'tipoContrato', location: 'body', type: 'string', required: false },
    { name: 'especialidad', location: 'body', type: 'string', required: false },
    { name: 'cedulaProfesional', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'empleados/baja', method: 'POST', fields: [
    { name: 'uuid', location: 'body', type: 'uuid', required: true },
    { name: 'motivo', location: 'body', type: 'string', required: false },
    { name: 'fechaBaja', location: 'body', type: 'date-time', required: false },
    { name: 'forzar', location: 'body', type: 'boolean', required: false } ] },
  { base: '', path: 'empleados/movimientos', method: 'POST', fields: [
    { name: 'empleado', location: 'body', type: 'uuid', required: true },
    { name: 'puesto', location: 'body', type: 'uuid', required: true },
    { name: 'area', location: 'body', type: 'uuid', required: true },
    { name: 'fechaVigencia', location: 'body', type: 'date-time', required: true },
    { name: 'motivo', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'empleados/{uuid}/movimientos', method: 'GET', fields: [
    { name: 'uuid', location: 'path', type: 'uuid', required: true } ] },
  { base: '', path: 'empleados/trabajadores-sociales', method: 'GET', fields: [
    { name: 'fecha', location: 'query', type: 'date-time', required: false } ] },
  // Organización
  { base: '', path: 'organizacion/areas', method: 'GET', fields: [] },
  { base: '', path: 'organizacion/areas', method: 'POST', fields: [
    { name: 'nombre', location: 'body', type: 'string', required: true },
    { name: 'tipo', location: 'body', type: 'string', required: false },
    { name: 'areaPadre', location: 'body', type: 'uuid', required: false },
    { name: 'jefe', location: 'body', type: 'uuid', required: false } ] },
  { base: '', path: 'organizacion/puestos', method: 'GET', fields: [] },
  { base: '', path: 'organizacion/puestos', method: 'POST', fields: [
    { name: 'nombre', location: 'body', type: 'string', required: true },
    { name: 'rol', location: 'body', type: 'string', required: true },
    { name: 'descripcion', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'organizacion/roles', method: 'GET', fields: [] },
  { base: '', path: 'organizacion/roles', method: 'POST', fields: [
    { name: 'nombre', location: 'body', type: 'string', required: true },
    { name: 'descripcion', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'organizacion/plazas', method: 'GET', fields: [] },
  { base: '', path: 'organizacion/plazas', method: 'POST', fields: [
    { name: 'puesto', location: 'body', type: 'uuid', required: true },
    { name: 'area', location: 'body', type: 'uuid', required: true },
    { name: 'cantidad', location: 'body', type: 'number', required: true, minimum: 1 } ] },
  { base: '', path: 'organizacion/roles-modulo', method: 'GET', fields: [] },
  { base: '', path: 'organizacion/roles-modulo', method: 'POST', fields: [
    { name: 'area', location: 'body', type: 'uuid', required: true },
    { name: 'rol', location: 'body', type: 'string', required: true } ] },
  // Jornada
  { base: '', path: 'jornada/turnos', method: 'GET', fields: [] },
  { base: '', path: 'jornada/asistencia', method: 'GET', fields: [] },
  { base: '', path: 'jornada/asistencia', method: 'POST', fields: [
    { name: 'empleado', location: 'body', type: 'uuid', required: true },
    { name: 'fecha', location: 'body', type: 'date-time', required: true },
    { name: 'hora', location: 'body', type: 'string', required: true },
    { name: 'tipo', location: 'body', type: 'string', required: true, enum: ['Entrada', 'Salida'] } ] },
  { base: '', path: 'jornada/incidencias', method: 'GET', fields: [] },
  { base: '', path: 'jornada/incidencias', method: 'POST', fields: [
    { name: 'empleado', location: 'body', type: 'uuid', required: true },
    { name: 'tipo', location: 'body', type: 'string', required: true },
    { name: 'fechaInicio', location: 'body', type: 'date-time', required: true },
    { name: 'fechaFin', location: 'body', type: 'date-time', required: true },
    { name: 'motivo', location: 'body', type: 'string', required: false },
    { name: 'documento', location: 'body', type: 'string', required: false } ] },
  { base: '', path: 'jornada/incidencias', method: 'PATCH', fields: [
    { name: 'uuid', location: 'body', type: 'uuid', required: true },
    { name: 'estado', location: 'body', type: 'string', required: true } ] },
  { base: '', path: 'jornada/rol-turnos', method: 'POST', fields: [
    { name: 'empleado', location: 'body', type: 'uuid', required: true },
    { name: 'turno', location: 'body', type: 'string', required: true },
    { name: 'area', location: 'body', type: 'uuid', required: true },
    { name: 'fecha', location: 'body', type: 'date-time', required: true },
    { name: 'esGuardia', location: 'body', type: 'boolean', required: false } ] },
];

const operations: Operation[] = [...operationsJson, ...integracionOps, ...rhOps];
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
    ['integracion', 'Consultar otros módulos', 'arrow'],
  ] },
  { title: 'Recursos Humanos', items: [
    ['empleados', 'Empleados', 'users'],
    ['organizacion', 'Áreas, puestos y roles', 'clipboard'],
    ['jornada', 'Turnos y asistencia', 'calendar'],
  ] },
];

const actionLabels: Record<string, string> = {
  'GET donadores/{gestion}/resultados': 'Consultar resultados de donadores',
  'POST donadores/{gestion}/resultados': 'Registrar resultado de donador',
  'PATCH solicitudes-intervencion/{folio}/estado': 'Atender / cambiar estado',
  'POST equipo-egreso/form': 'Solicitar equipo a Almacén',
  'GET integracion/paciente/{pacienteUuid}/expediente': 'Ficha en Expediente Clínico',
  'GET integracion/paciente/{pacienteUuid}/ubicacion': 'Ubicación en Piso',
  'GET integracion/paciente/{pacienteUuid}/citas': 'Citas en Consulta Externa',
  'GET integracion/cirugias': 'Programa de Quirófano',
  'GET empleados': 'Ver empleados',
  'POST empleados': 'Registrar personal',
  'PATCH empleados': 'Actualizar empleado',
  'POST empleados/baja': 'Dar de baja',
  'POST empleados/movimientos': 'Registrar movimiento',
  'GET empleados/trabajadores-sociales': 'Trabajadores sociales',
  'GET organizacion/areas': 'Ver áreas', 'POST organizacion/areas': 'Crear área',
  'GET organizacion/puestos': 'Ver puestos', 'POST organizacion/puestos': 'Crear puesto',
  'GET organizacion/roles': 'Ver roles', 'POST organizacion/roles': 'Crear rol',
  'GET organizacion/plazas': 'Ver plazas', 'POST organizacion/plazas': 'Crear plazas',
  'POST organizacion/roles-modulo': 'Asignar rol a módulo',
  'GET jornada/turnos': 'Ver turnos',
  'GET jornada/asistencia': 'Ver asistencia', 'POST jornada/asistencia': 'Registrar asistencia',
  'GET jornada/incidencias': 'Ver incidencias', 'POST jornada/incidencias': 'Registrar incidencia',
  'PATCH jornada/incidencias': 'Resolver incidencia',
  'POST jornada/rol-turnos': 'Asignar turno',
  'GET solicitudes-intervencion': 'Ver solicitudes recibidas',
  'GET externa/v1/avisos': 'Ver avisos recibidos',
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
  // Lista completa de casos (para elegir sin escribir el ID) + filtro de texto.
  readonly allCases = signal<Row[] | null>(null);
  readonly allCasesLoading = signal(false);
  readonly caseFilter = signal('');
  readonly filteredCases = computed(() => {
    const list = this.allCases() ?? [];
    const q = this.caseFilter().trim().toLowerCase();
    if (!q) return list;
    return list.filter(r =>
      String(r['pacienteNombre'] ?? '').toLowerCase().includes(q) ||
      String(r['pacienteCurp'] ?? '').toLowerCase().includes(q) ||
      String(r['episodio'] ?? '').toLowerCase().includes(q) ||
      String(r['idPaciente'] ?? '').includes(q));
  });
  readonly token = signal('');
  readonly mobileNav = signal(false);
  readonly notificaciones = signal<Notificacion[]>([]);   // tiempo real (SignalR)
  readonly rtState = signal<'conectando' | 'en-vivo' | 'sin-conexion'>('conectando');   // estado del hub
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
    // Estado del tiempo real (para el indicador del header).
    conn.onreconnecting(() => this.rtState.set('conectando'));
    conn.onreconnected(() => this.rtState.set('en-vivo'));
    conn.onclose(() => this.rtState.set('sin-conexion'));
    conn.start()
      .then(() => this.rtState.set('en-vivo'))
      .catch(() => this.rtState.set('sin-conexion'));   // la API puede no estar arriba todavía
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
    if (field.type === 'date') return 'date';
    if (['int32', 'int64', 'number', 'double', 'float'].includes(field.type)) return 'number';
    return 'text';
  }

  // TS guarda en UTC sin zona; los otros módulos mandan su hora local sin zona (horaLocal).
  display(value: unknown, horaLocal = false): string {
    if (value === undefined || value === null || value === '') return '—';
    if (typeof value === 'boolean') return value ? 'Sí' : 'No';
    if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) {
      const utc = /(?:Z|[+-]\d\d:\d\d)$/i.test(value) || horaLocal ? value : value + 'Z';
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

  // Carga la lista completa de casos (con datos de paciente) al abrir el diálogo.
  async loadAllCases(): Promise<void> {
    if (this.allCasesLoading()) return;
    this.allCasesLoading.set(true);
    this.caseMessage.set('');
    const identity = this.token();
    try {
      const response = await firstValueFrom(this.http.get<ApiResponse>('/api/casos', {
        headers: this.headers(),
      }).pipe(takeUntilDestroyed(this.destroyRef)));
      const rows = unwrap(response);
      this.connection.set('online');
      if (identity === this.token()) this.allCases.set(Array.isArray(rows) ? rows : rows ? [rows] : []);
    } catch (error) {
      if (identity === this.token()) this.caseMessage.set(await this.describeError(error));
    } finally {
      this.allCasesLoading.set(false);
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
      // El caso se toma de "Buscar caso" (sirve en query y en body, aunque el campo esté oculto).
      const fromCase = name === 'caso' && field.location !== 'path' && this.caseUuid() ? this.caseUuid() : undefined;
      // El uuid propio de un registro nuevo se genera solo (el usuario no lo teclea).
      const autoUuid = this.esUuidAuto(field, operation) ? crypto.randomUUID() : undefined;
      return [field.name, autoUuid ?? fromRow ?? fromCase ?? field.default ?? (name === 'limite' ? 50 : name === 'offset' ? 0 : '')];
    }));
  }

  // Campo "uuid" propio del registro, en el body de un alta (POST): lo generamos
  // nosotros y lo ocultamos del formulario. No aplica a uuids de ruta (editar) ni a
  // referencias como caso/pacienteUuid, que sí los da el usuario.
  esUuidAuto(field: Field, operation: Operation = this.active()): boolean {
    return field.name.toLowerCase() === 'uuid'
      && field.location === 'body'
      && operation.method === 'POST';
  }

  // UUID opcional (no obligatorio) en body/query: se oculta del formulario para no teclearlo.
  // El "caso" igual se auto-llena desde "Buscar caso"; los demás van vacíos (el backend los acepta null).
  esUuidOpcional(field: Field): boolean {
    return field.type === 'uuid' && !field.required
      && (field.location === 'body' || field.location === 'query');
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
