import { expect, test } from '@playwright/test';

const caso = 'a7643d13-3918-4d18-be65-bdacdb3a73f7';
const folio = 'a3b2af77-f576-4c69-9d64-07724a5de543';
const resource = (type: string, attributes: object) => ({ type, attributes });

test('busca un caso y muestra los resultados en el formato actual de la API', async ({ page }) => {
  await page.route('**/api/casos/paciente/1001', route => route.fulfill({
    json: { data: [resource('caso', { uuid: caso, idPaciente: 1001, estado: 'Abierto' })] },
  }));
  await page.route('**/api/trabajo-social/orientaciones?**', async route => {
    expect(new URL(route.request().url()).searchParams.get('Caso')).toBe(caso);
    await route.fulfill({
      json: { data: [resource('orientacion', { uuid: folio, caso, tema: 'Horario de visitas' })] },
    });
  });

  await page.goto('/');
  await page.getByRole('button', { name: 'Buscar caso' }).click();
  const dialog = page.getByRole('dialog', { name: 'Buscar caso' });
  await dialog.getByLabel('ID del paciente').fill('1001');
  await dialog.getByRole('button', { name: 'Buscar', exact: true }).click();
  await dialog.getByRole('button', { name: 'Seleccionar' }).click();
  await expect(page.getByLabel('Caso (UUID)')).toHaveValue(caso);
  await page.getByRole('button', { name: 'Consultar', exact: true }).click();
  await expect(page.getByRole('cell', { name: 'Horario de visitas' })).toBeVisible();
  await page.getByRole('button', { name: 'Ver detalle' }).click();
  await expect(page.getByRole('dialog', { name: 'Detalle del registro' })).toContainText(folio);
});

test('envía el token y reutiliza la clave de idempotencia al reintentar', async ({ page }) => {
  const keys: string[] = [];
  await page.route('**/api/trabajo-social/orientaciones?**', async route => {
    const request = route.request();
    expect(request.method()).toBe('POST');
    expect(request.headers()['authorization']).toBe('Bearer token-de-prueba');
    expect(new URL(request.url()).searchParams.get('caso')).toBe(caso);
    expect(request.postDataJSON()).toEqual({
      dirigidoA: 'Familiar', tema: 'Horario', contenido: 'Orientación de prueba',
    });
    keys.push(request.headers()['idempotency-key']);
    await route.fulfill({
      status: 201, json: { data: resource('respuesta', { mensaje: 'Guardado', uuid: folio }) },
    });
  });

  await page.goto('/');
  await page.getByRole('button', { name: 'Configurar acceso' }).click();
  await page.getByLabel('Token de acceso').fill('token-de-prueba');
  await page.getByRole('button', { name: 'Usar token' }).click();
  await page.getByRole('button', { name: 'Nuevo registro' }).click();
  const save = page.getByRole('button', { name: 'Guardar' });
  await expect(save).toBeDisabled();
  await page.getByLabel('Caso (UUID)').fill(caso);
  await page.getByLabel('Dirigido A').fill('Familiar');
  await page.getByLabel('Tema').fill('Horario');
  await page.getByLabel('Contenido').fill('Orientación de prueba');
  await save.click();
  await expect(page.getByRole('status')).toContainText(folio);
  await save.click();
  await expect.poll(() => keys.length).toBe(2);
  expect(keys[0]).toMatch(/^[a-f\d-]{36}$/i);
  expect(keys[1]).toBe(keys[0]);
});

test('muestra el requisito de acceso en una pantalla móvil', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.route('**/api/trabajo-social/quejas?**', route => route.fulfill({ status: 401 }));
  await page.goto('/');
  await page.getByRole('button', { name: 'Menú' }).click();
  await page.getByRole('button', { name: 'Quejas', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Quejas', exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Consultar', exact: true }).click();
  await expect(page.getByRole('alert')).toContainText('Inicia sesión con Seguridad');
});

test('descarga un PDF al indicar el folio', async ({ page }) => {
  await page.route(`**/api/trabajo-social/informes/${folio}/pdf`, route => route.fulfill({
    contentType: 'application/pdf', body: '%PDF-1.4\n%%EOF',
  }));
  await page.goto('/');
  await page.getByRole('button', { name: 'Informes sociales', exact: true }).click();
  await page.getByRole('button', { name: 'Descargar PDF', exact: true }).click();
  await page.getByLabel('Folio (UUID)').fill(folio);
  const download = page.waitForEvent('download');
  await page.locator('form').getByRole('button', { name: 'Descargar PDF', exact: true }).click();
  expect((await download).suggestedFilename()).toBe(`informes-${folio}.pdf`);
});

test('el proxy llega a la API real y la ruta protegida rechaza solicitudes anónimas', async ({ request }) => {
  test.skip(process.env['TAIH_TEST_REAL_API'] !== '1', 'Requiere la API local y SQL Server disponibles');
  const cases = await request.get('/api/casos/paciente/1001');
  expect(cases.status()).toBe(200);
  const payload = await cases.json();
  expect(Array.isArray(Array.isArray(payload) ? payload : payload.data)).toBe(true);
  expect((await request.get('/api/trabajo-social/orientaciones')).status()).toBe(401);
});
