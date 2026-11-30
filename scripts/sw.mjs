import { readdir, readFile, writeFile } from 'node:fs/promises'
import { createHash } from 'node:crypto'
const paths = ['index.html', 'manifest.webmanifest', 'icon.svg', 'icon-192.png', 'icon-512.png', ...(await readdir('dist/assets')).map(name => 'assets/' + name)]
const hash = createHash('sha256')
for (const path of paths) hash.update(await readFile('dist/' + path))
await writeFile('dist/sw.js', `
const key = 'guitarfish-' + ${JSON.stringify(hash.digest('hex').slice(0, 16))}
const files = ${JSON.stringify(paths)}
self.addEventListener('install', event => event.waitUntil(caches.open(key).then(cache => cache.addAll(files)).then(() => self.skipWaiting())))
self.addEventListener('activate', event => event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(name => name.startsWith('guitarfish-') && name !== key).map(name => caches.delete(name)))).then(() => self.clients.claim())))
self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET' || new URL(event.request.url).origin !== self.location.origin) return
  event.respondWith(caches.open(key).then(async cache => {
    if (event.request.mode === 'navigate') return (await cache.match('index.html')) ?? fetch(event.request)
    return (await cache.match(event.request)) ?? fetch(event.request)
  }))
})
`)

