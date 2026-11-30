import { test, expect } from '@playwright/test'
import type { Page } from '@playwright/test'

const situation = 'Avistamiento de fauna marina'
const description = 'Tres ejemplares ficticios frente al muelle.'
const officer = (page: Page) => page.getByLabel('Perfil').selectOption('officer')
async function create(page: Page, text = '', attachPhoto = false) {
  await page.locator('select[required]').selectOption(situation)
  if (text) await page.getByLabel(/Descripción/).fill(text)
  if (attachPhoto) {
    await page.getByLabel('Adjuntar fotos o videos').setInputFiles({
      name: 'evidencia-ficticia.png',
      mimeType: 'image/png',
      buffer: Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2uoAAAAASUVORK5CYII=', 'base64'),
    })
  }
  await page.getByRole('button', { name: 'Guardar registro' }).click()
  await expect(page.getByRole('heading', { name: 'Historial de registros' })).toBeVisible()
}
test.beforeEach(async ({ page }) => { await page.goto('/') })

test('1. Guarda sin conexión, persiste tras recargar y sincroniza al reconectar', async ({ page, context }) => {
  await page.evaluate(() => navigator.serviceWorker.ready.then(() => undefined))
  await expect.poll(() => page.evaluate(() => Boolean(navigator.serviceWorker.controller))).toBe(true)
  await page.getByRole('button', { name: 'En línea' }).click()
  await context.setOffline(true)
  await create(page, description)
  await expect(page.getByText('Pendiente de sincronización')).toBeVisible()
  await page.reload()
  await page.getByRole('button', { name: /Historial/ }).click()
  await expect(page.getByText('Pendiente de sincronización')).toBeVisible()
  await officer(page)
  await expect(page.getByText('Aún no hay alertas sincronizadas')).toBeVisible()
  await context.setOffline(false)
  await page.getByRole('button', { name: 'Sin conexión' }).click()
  await expect(page.getByRole('button', { name: new RegExp(situation) })).toHaveCount(1)
})
test('2. Guarda un registro con descripción', async ({ page }) => {
  await create(page, description)
  await page.getByRole('button', { name: new RegExp(situation) }).click()
  await expect(page.getByRole('dialog')).toContainText(description)
})
test('3. Guarda un registro sin descripción', async ({ page }) => {
  await create(page)
  await page.getByRole('button', { name: new RegExp(situation) }).click()
  await expect(page.getByRole('dialog')).toContainText('Sin descripción')
})
test('4. Exige seleccionar el tipo', async ({ page }) => {
  await page.getByRole('button', { name: 'Guardar registro' }).click()
  await expect(page.locator('select:invalid')).toHaveCount(1)
  await page.getByRole('button', { name: /Historial/ }).click()
  await expect(page.getByText('Aún no hay registros')).toBeVisible()
})
test('5. Visualiza alertas preliminares e indicadores', async ({ page }) => {
  await create(page)
  await officer(page)
  await expect(page.getByRole('heading', { name: 'Panel de alertas' })).toBeVisible()
  await expect(page.getByRole('button', { name: new RegExp(situation) })).toContainText('Alerta preliminar')
  await expect(page.locator('.metric').first()).toContainText('1')
  await expect(page.getByRole('button', { name: /Abrir alerta PG-/ })).toHaveCount(1)
})
test('6. Consulta detalle con fecha, coordenadas, descripción y evidencia', async ({ page }) => {
  await create(page, description, true)
  await officer(page)
  await page.getByRole('button', { name: new RegExp(situation) }).click()
  const detail = page.getByRole('dialog')
  await expect(detail).toContainText('Coordenadas simuladas')
  await expect(detail).toContainText('-12.16470, -77.03360')
  await expect(detail).toContainText('Fecha y hora de Lima')
  await expect(detail).toContainText(description)
  await expect(detail.getByRole('img', { name: 'evidencia-ficticia.png' })).toBeVisible()
})
test('7. Muestra el dashboard vacío', async ({ page }) => {
  await officer(page)
  await expect(page.getByText('Aún no hay alertas sincronizadas')).toBeVisible()
  await expect(page.locator('.metric').first()).toContainText('0')
  await expect(page.getByRole('button', { name: /Abrir alerta PG-/ })).toHaveCount(0)
})
