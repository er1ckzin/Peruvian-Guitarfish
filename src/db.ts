export const situations = ['Avistamiento de fauna marina', 'Posible pesca ilegal', 'Fauna marina herida', 'Otra situación'] as const
export type Location = { lat: number; lng: number; simulated: boolean }
export type Report = {
  id: string
  type: typeof situations[number]
  description: string
  location: Location
  date: string
  files: File[]
  status: 'pending' | 'synced'
}
export const demoLocation = { lat: -12.1647, lng: -77.0336, simulated: true }

const database = new Promise<IDBDatabase>((resolve, reject) => {
  const request = indexedDB.open('peruvian-guitarfish', 1)
  request.onupgradeneeded = () => request.result.createObjectStore('reports', { keyPath: 'id' })
  request.onsuccess = () => resolve(request.result)
  request.onerror = () => reject(request.error)
})
export async function listReports(): Promise<Report[]> {
  const db = await database
  return new Promise((resolve, reject) => {
    const request = db.transaction('reports').objectStore('reports').getAll()
    request.onsuccess = () => resolve((request.result as Report[]).sort((a, b) => b.date.localeCompare(a.date)))
    request.onerror = () => reject(request.error)
  })
}
async function write(change: (store: IDBObjectStore) => void) {
  const db = await database
  return new Promise<void>((resolve, reject) => {
    const tx = db.transaction('reports', 'readwrite')
    tx.oncomplete = () => resolve()
    tx.onabort = () => reject(tx.error)
    change(tx.objectStore('reports'))
  })
}
export function saveReport(report: Report) {
  return write(store => {
    const request = store.get(report.id)
    request.onsuccess = () => { if (!request.result) store.add(report) }
  })
}
export function syncReports() {
  return write(store => {
    const request = store.openCursor()
    request.onsuccess = () => {
      const cursor = request.result
      if (!cursor) return
      if (cursor.value.status === 'pending') cursor.update({ ...cursor.value, status: 'synced' })
      cursor.continue()
    }
  })
}
