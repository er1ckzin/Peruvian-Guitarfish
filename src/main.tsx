import { useEffect, useState, useRef } from 'react'
import type { FormEvent } from 'react'
import { createRoot } from 'react-dom/client'
import { Waves, Wifi, WifiOff, ShieldCheck, ChevronDown, Radio, MapPin, Plus, History, Camera, CloudUpload, ArrowRight, LocateFixed, Clock3, List, Fish, ArrowUpRight, X } from 'lucide-react'
import { demoLocation, listReports, saveReport, situations, syncReports } from './db'
import type { Report, Location } from './db'
import './style.css'

const dateText = (value: string) => new Intl.DateTimeFormat('es-PE', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'America/Lima' }).format(new Date(value))
const coords = ({ lat, lng }: Location) => [lat, lng].map(value => value.toFixed(5)).join(', ')
const code = (id: string) => 'PG-' + id.slice(0, 8).toUpperCase()

function duration(file: File): Promise<number> {
  return new Promise((resolve, reject) => {
    const video = document.createElement('video')
    const url = URL.createObjectURL(file)
    function finish(ok: boolean) {
      clearTimeout(timer)
      video.onloadedmetadata = video.onerror = null
      URL.revokeObjectURL(url)
      if (ok) resolve(video.duration)
      else reject(new Error('No se pudo leer el video.'))
    }
    const timer = window.setTimeout(() => finish(false), 10000)
    video.preload = 'metadata'
    video.onloadedmetadata = () => finish(true)
    video.onerror = () => finish(false)
    video.src = url
  })
}

function Evidence({ file }: { file: File }) {
  const [url, setUrl] = useState('')
  useEffect(() => {
    const objectURL = URL.createObjectURL(file)
    setUrl(objectURL)
    return () => URL.revokeObjectURL(objectURL)
  }, [file])
  return url && <figure>{file.type.startsWith('video/') ? <video src={url} controls/> : <img src={url} alt={file.name}/>}<figcaption>{file.name}</figcaption></figure>
}

function App() {
  const [officer, setOfficer] = useState(false)
  const [history, setHistory] = useState(false)
  const [sim, setSim] = useState(localStorage.getItem('pg-connectivity') !== 'offline')
  const [network, setNetwork] = useState(navigator.onLine)
  const connected = sim && network
  const [reports, setReports] = useState<Report[]>([])
  const [type, setType] = useState<Report['type'] | ''>('')
  const [description, setDescription] = useState('')
  const [location, setLocation] = useState(demoLocation)
  const [date, setDate] = useState(() => new Date().toISOString())
  const [files, setFiles] = useState<File[]>([])
  const [selected, setSelected] = useState<Report>()
  const [filter, setFilter] = useState('')
  const [notice, setNotice] = useState('')
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  const [validating, setValidating] = useState(false)
  const [locating, setLocating] = useState(false)
  const lock = useRef(false)
  const draft = useRef('')
  const dialog = useRef<HTMLDialogElement>(null)

  async function refresh() {
    try { setReports(await listReports()) }
    catch { setError('No se pudo acceder al almacenamiento local.') }
  }
  async function sync() {
    try { await syncReports(); await refresh() }
    catch { setError('No se pudo sincronizar. Los reportes siguen guardados.') }
  }
  useEffect(() => {
    void refresh()
    const update = () => setNetwork(navigator.onLine)
    window.addEventListener('online', update)
    window.addEventListener('offline', update)
    return () => {
      window.removeEventListener('online', update)
      window.removeEventListener('offline', update)
    }
  }, [])
  useEffect(() => { if (connected) void sync() }, [connected])
  useEffect(() => { if (selected) dialog.current?.showModal() }, [selected])

  function locate() {
    setLocating(true)
    navigator.geolocation.getCurrentPosition(({ coords: gps, timestamp }) => {
      setLocation({ lat: gps.latitude, lng: gps.longitude, simulated: false })
      setDate(new Date(timestamp).toISOString())
      setNotice('Ubicación GPS capturada.')
      setLocating(false)
    }, () => {
      setError('No se pudo acceder al GPS. Puedes utilizar la ubicación simulada.')
      setLocating(false)
    }, { enableHighAccuracy: true, timeout: 8000 })
  }
  async function attach(added: File[]) {
    setValidating(true)
    setError('')
    try {
      for (const file of added) {
        if (file.type.startsWith('video/')) {
          const seconds = await duration(file)
          if (!Number.isFinite(seconds) || seconds <= 0 || seconds > 30) throw new Error('Cada video debe durar como máximo 30 segundos.')
        } else if (!file.type.startsWith('image/')) throw new Error('Selecciona una foto o un video.')
      }
      setFiles(previous => [...previous, ...added].filter((file, index, all) => all.findIndex(item => file.name === item.name && file.size === item.size && file.lastModified === item.lastModified) === index))
    } catch (reason) { setError(reason instanceof Error ? reason.message : 'No se pudo adjuntar la evidencia.') }
    finally { setValidating(false) }
  }
  async function submit(event: FormEvent) {
    event.preventDefault()
    if (!type || lock.current || validating || locating) return
    lock.current = true
    setBusy(true)
    setError('')
    try {
      const id = draft.current ||= crypto.randomUUID()
      await saveReport({ id, type, description: description.trim(), location, date: location.simulated ? new Date().toISOString() : date, files, status: 'pending' })
      draft.current = ''
      setFiles([])
      setType('')
      setDescription('')
      setLocation(demoLocation)
      setDate(new Date().toISOString())
      if (connected) await sync()
      else await refresh()
      setHistory(true)
      setNotice('Registro ' + code(id) + ' guardado.')
    } catch { setError('No se pudo guardar. Revisa el espacio disponible e inténtalo otra vez.') }
    finally { setBusy(false); lock.current = false }
  }
  const alerts = reports.filter(report => report.status === 'synced')
  const pending = reports.length - alerts.length
  const shown = alerts.filter(report => !filter || report.type === filter)
  const rows = (items: Report[]) => items.map(report => <button className="report-row" key={report.id} onClick={() => setSelected(report)}><span className="tile"><Fish size={17}/></span><span className="row-label"><strong>{report.type}</strong><small>{code(report.id)} · {dateText(report.date)}</small></span><span className={'badge ' + (report.status === 'pending' ? 'pending' : '')}>{report.status === 'pending' ? 'Pendiente de sincronización' : 'Alerta preliminar'}</span><ArrowUpRight size={16}/></button>)
  const title = (Icon: typeof Waves, heading: string, text: string) => <div className="card-title"><span className="tile"><Icon size={21}/></span><div><h2>{heading}</h2><p>{text}</p></div></div>
  const empty = (heading: string, text: string) => <div className="empty"><Radio size={28}/><strong>{heading}</strong><p>{text}</p></div>
  function navigate(next: boolean) { setHistory(next); setNotice(''); setError('') }
  return <>
    <header className="top"><div className="wrap top-inner">
      <div className="brand"><span className="brand-icon"><Waves size={24}/></span><span><strong>Peruvian Guitarfish</strong><small>Monitoreo marino · Chorrillos</small></span></div>
      <div className="controls"><button type="button" className={'connect ' + (connected ? '' : 'offline')} aria-pressed={!sim} onClick={() => { localStorage.setItem('pg-connectivity', sim ? 'offline' : 'online'); setSim(!sim) }}>{connected ? <Wifi size={16}/> : <WifiOff size={16}/>} {connected ? 'En línea' : 'Sin conexión'}</button>
        <label className="profile"><ShieldCheck size={17}/><select aria-label="Perfil" value={officer ? 'officer' : 'fisher'} onChange={event => { setOfficer(event.target.value === 'officer'); navigate(false); void refresh() }}><option value="fisher">Pescador artesanal</option><option value="officer">Fiscalización pesquera</option></select><ChevronDown size={14}/></label></div>
    </div></header>
    <main className="wrap">
      <section className="hero"><div className="hero-lines" aria-hidden="true"><Waves/></div><div className="hero-content">
        <div className="eyebrow"><Radio size={15}/> {officer ? 'FISCALIZACIÓN PESQUERA · HU04' : 'PESCADOR ARTESANAL · HU01'}</div>
        <h1>{officer ? 'Panel de alertas' : 'Registra una situación en el mar'}</h1>
        <p>{officer ? 'Consulta los reportes sincronizados de la comunidad pesquera de Chorrillos.' : 'Documenta avistamientos de fauna marina y posibles actividades de pesca ilegal desde Chorrillos.'}</p>
      </div><span className="hero-tag"><MapPin size={14}/> Chorrillos, Lima</span></section>
      <div className="demo"><span><Radio size={15}/><strong>Entorno de demostración</strong></span><span>Usa datos ficticios. El botón de conexión permite simular el trabajo sin internet.</span></div>
      {error && <div className="feedback error" role="alert">{error}</div>}
      {notice && <div className="feedback" role="status">{notice}</div>}
      {officer ? <>
        <section className="metrics" aria-label="Indicadores">{[
          { label: 'Alertas sincronizadas', value: alerts.length, Icon: Radio },
          { label: 'Avistamientos', value: alerts.filter(item => item.type === situations[0]).length, Icon: Fish },
          { label: 'Posible pesca ilegal', value: alerts.filter(item => item.type === situations[1]).length, Icon: ShieldCheck },
        ].map(({label, value, Icon}) => <article className="card metric" key={label}><span className="tile"><Icon size={20}/></span><div><strong>{value}</strong><span>{label}</span></div></article>)}</section>
        <div className="columns dashboard">
          <section className="card">{title(List, 'Alertas preliminares', 'Reportes que requieren revisión.')}
          {alerts.length > 0 && <label className="field">Filtrar por situación<select value={filter} onChange={event => setFilter(event.target.value)}><option value="">Todas las situaciones</option>{situations.map(item => <option key={item}>{item}</option>)}</select></label>}
          {shown.length ? rows(shown) : alerts.length ? empty('Sin resultados para este filtro', 'Selecciona otro tipo de situación.') : empty('Aún no hay alertas sincronizadas', 'Los registros aparecerán aquí cuando se sincronicen desde el perfil pescador.')}</section>
          <section className="card">{title(MapPin, 'Mapa de Chorrillos', 'Vista ilustrativa de los reportes.')}
            <div className="map" aria-label="Mapa ilustrativo de Chorrillos">
              <svg viewBox="0 0 600 340" preserveAspectRatio="none" aria-hidden="true">
                <defs><pattern id="grid" width="30" height="30" patternUnits="userSpaceOnUse"><path d="M30 0H0V30" fill="none" stroke="#a1cccf"/></pattern></defs>
                <rect width="600" height="340" fill="url(#grid)"/>
                <path d="M344 -10Q300 47 316 99T375 174Q409 209 372 260T355 350H610V-10Z" fill="#eef2df" stroke="#8abeb7" strokeWidth="3"/>
                <path d="M380 0Q350 80 394 144T415 257L395 340M480 0L443 130 521 213 474 340M344 69L600 43M368 128L600 111M406 205L600 174M404 274L600 245" fill="none" stroke="#fff" strokeWidth="6"/>
                <text x="55" y="190" fill="#3b7482" letterSpacing="3" fontSize="12">OCÉANO PACÍFICO</text><text x="430" y="152" fill="#4e675a" fontWeight="bold" fontSize="13">CHORRILLOS</text>
              </svg>
              {shown.slice(0, 12).map((item, index) => <button className="pin" key={item.id} aria-label={'Abrir alerta ' + code(item.id)} style={{ left: (44 + index * 9 % 24) + '%', top: (21 + index * 17 % 60) + '%' }} onClick={() => setSelected(item)}><MapPin size={17}/></button>)}
              <span className="map-note">Ubicaciones simuladas{shown.length > 12 ? ' · Últimas 12' : ''}</span>
            </div>
          </section>
        </div>
      </> : <>
        <nav className="tabs" aria-label="Secciones del pescador"><button className={!history ? 'active' : ''} aria-current={!history ? 'page' : undefined} onClick={() => navigate(false)}><Plus size={18}/> Nuevo registro</button><button className={history ? 'active' : ''} aria-current={history ? 'page' : undefined} onClick={() => navigate(true)}><History size={18}/> Historial <span>{reports.length}</span></button></nav>
        <div className="columns">
          {history ? <section className="card">{title(History, 'Historial de registros', 'Reportes guardados en este dispositivo.')}{reports.length ? rows(reports) : empty('Aún no hay registros', 'Los registros que guardes aparecerán aquí.')}</section> : <form className="card" id="report" onSubmit={submit}>
            {title(Plus, 'Nuevo registro', 'Completa los datos de la situación observada.')}
            <label className="field">Tipo de situación <span className="required">*</span><select required value={type} onChange={event => setType(event.target.value as typeof type)}><option value="">Selecciona una situación</option>{situations.map(item => <option key={item}>{item}</option>)}</select></label>
            <label className="field">Descripción <span className="optional">Opcional</span><textarea rows={3} maxLength={1000} value={description} placeholder="Describe lo que observaste…" onChange={event => setDescription(event.target.value)}/><small className="count">{description.length}/1000</small></label>
            <div className="field">Evidencia <span className="optional">Opcional</span><label className="upload"><Camera size={21}/><span><strong>Adjuntar fotos o videos</strong><small>Videos de hasta 30 segundos</small></span><input type="file" multiple accept="image/*,video/*" aria-label="Adjuntar fotos o videos" disabled={validating || busy} onChange={event => { void attach(Array.from(event.target.files ?? [])); event.target.value = '' }}/></label></div>
            {validating && <p role="status">Validando evidencia…</p>}
            {files.length > 0 && <ul className="files">{files.map((file, index) => <li key={index}>{file.name}<button type="button" aria-label={'Quitar ' + file.name} onClick={() => setFiles(files.filter((_, position) => index !== position))}><X size={16}/></button></li>)}</ul>}
            <button className="primary desktop-submit" disabled={validating || busy || locating}><CloudUpload size={19}/>{busy ? 'Guardando…' : 'Guardar registro'}<ArrowRight size={17}/></button>
          </form>}
          <aside className="side">
            {!history && <section className="card">{title(MapPin, 'Ubicación y momento', 'Datos asociados al registro.')}
              <div className="location"><MapPin size={17}/><div><strong>{location.simulated ? 'Chorrillos, Lima' : 'Ubicación GPS'}</strong><small>{coords(location)}</small>{location.simulated && <span className="badge">Ubicación simulada</span>}</div></div>
              <div className="location"><Clock3 size={17}/><div><strong>Fecha y hora de Lima</strong><small>{dateText(date)}</small></div></div>
              <button className="secondary" onClick={locate} disabled={locating || busy}><LocateFixed size={17}/>{locating ? 'Buscando GPS…' : 'Obtener ubicación GPS'}</button>
              <button className="primary mobile-submit" form="report" disabled={validating || busy || locating}><CloudUpload size={19}/>{busy ? 'Guardando…' : 'Guardar registro'}<ArrowRight size={17}/></button>
            </section>}
            <section className="card sync">{title(CloudUpload, 'Sincronización', pending + (pending === 1 ? ' registro pendiente' : ' registros pendientes'))}<p>Los registros se guardan en este dispositivo. Al recuperar la conexión, se simula el envío al panel de fiscalización.</p>{connected && pending > 0 && <button className="secondary" onClick={() => void sync()}>Sincronizar ahora</button>}</section>
          </aside>
        </div>
      </>}
    </main>
    <footer><div className="wrap"><span><Waves size={17}/> Peruvian Guitarfish</span><span>UPC · Ingeniería de Requisitos · Grupo 51</span></div></footer>
    <dialog ref={dialog} onClose={() => setSelected(undefined)} aria-labelledby="detail-title">{selected && <>
      <div className="dialog-top"><span className="badge">{selected.status === 'synced' ? 'Alerta preliminar' : 'Pendiente de sincronización'}</span><button aria-label="Cerrar detalle" onClick={() => dialog.current?.close()}><X size={22}/></button></div>
      <h2 id="detail-title">{selected.type}</h2><p className="report-id">{code(selected.id)}</p>
      <dl><dt>Coordenadas {selected.location.simulated ? 'simuladas' : 'GPS'}</dt><dd>{coords(selected.location)}</dd><dt>Fecha y hora de Lima</dt><dd>{dateText(selected.date)}</dd><dt>Descripción</dt><dd>{selected.description || 'Sin descripción'}</dd><dt>Evidencia</dt><dd>{selected.files.length ? selected.files.map((file, index) => <Evidence file={file} key={index}/>) : 'Sin evidencia adjunta'}</dd></dl>
    </>}</dialog>
  </>
}

createRoot(document.getElementById('root')!).render(<App />)
if (import.meta.env.PROD && 'serviceWorker' in navigator) {
  navigator.serviceWorker.register('./sw.js').catch(console.error)
}
