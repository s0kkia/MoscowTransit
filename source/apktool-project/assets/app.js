const APP_VERSION_NAME = '3.7';
const APP_VERSION_CODE = 37;
const UPDATE_MANIFEST = 'https://raw.githubusercontent.com/s0kkia/MoscowTransit/main/version.json';
const UPDATE_PAGE = 'https://github.com/s0kkia/MoscowTransit';
const STOPS_URL = 'data/stops.json';
const API = 'https://api.moscowapp.mos.ru/v8.2';
const PROXY = 'https://api.allorigins.win/raw?url=';
const LOCAL = 'http://127.0.0.1:8000';
const SPEED = 6; // м/с, средняя скорость для анимации

const map = L.map('map', { zoomControl: false }).setView([55.7558, 37.6173], 12);
L.control.zoom({ position: 'bottomleft' }).addTo(map);
// Надёжная подложка OSM + резервный сервер на случай сбоя
const baseTiles = L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
  maxZoom: 19, attribution: '&copy; OpenStreetMap'
}).addTo(map);
let tileErr = 0, tileFallback = false;
baseTiles.on('tileerror', () => {
  tileErr++;
  if (!tileFallback && tileErr >= 3) {
    tileFallback = true;
    map.removeLayer(baseTiles);
    L.tileLayer('https://{s}.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png', {
      maxZoom: 19, subdomains: 'abc', attribution: '&copy; OpenStreetMap'
    }).addTo(map);
  }
});

const canvasRenderer = L.canvas({ padding: 0.5 });
let allStops = [];
const markersLayer = L.layerGroup().addTo(map);
const vehiclesLayer = L.layerGroup().addTo(map);
const userLayer = L.layerGroup().addTo(map);
let selectedStopId = null;
let refreshTimer = null;
let vehiclesOn = true;
let vehiclesTimer = null;
let vehiclesBusy = false;
let vehiclesDirty = false;
let lastPos = null;
let stopById = new Map();

const activeVehicles = new Map(); // tmId -> {marker, info, targetDist, arrival, ...}
const pathCache = new Map();      // routeId|pathId -> Promise<info|null>
const routeCache = new Map();     // routeId -> Promise<route|null>
const boardCache = new Map();     // stopId -> {t, p}

const bridgePending = {};
let bridgeSeq = 0;

const panel = document.getElementById('panel');
const $ = id => document.getElementById(id);

function openPanel(){ panel.classList.add('open'); document.body.classList.add('panelOpen'); }
function closePanel(){ panel.classList.remove('open'); document.body.classList.remove('panelOpen'); }

/* ---------- избранное и верхняя панель «рядом» ---------- */
function getFavs(){
  try { const a = JSON.parse(localStorage.getItem('favStops') || '[]'); return Array.isArray(a) ? a : []; }
  catch(e){ return []; }
}
function isFav(id){ return getFavs().indexOf(id) >= 0; }
function toggleFav(id){
  let f = getFavs();
  if (f.indexOf(id) >= 0) f = f.filter(x => x !== id);
  else { f.unshift(id); f = f.slice(0, 20); }
  localStorage.setItem('favStops', JSON.stringify(f));
  updateFavBtn();
  renderNearBar();
}
function updateFavBtn(){
  const b = $('favBtn'); if (!b) return;
  if (!selectedStopId){ b.hidden = true; return; }
  b.hidden = false;
  const on = isFav(selectedStopId);
  b.textContent = on ? '★' : '☆';
  b.title = on ? 'Убрать из избранного' : 'Добавить в избранное';
}
function nearChip(s, d, fav){
  return '<div class="nb-chip' + (fav ? ' fav' : '') + '" data-id="' + s[0] + '">' +
    (fav ? '<span class="st">★</span>' : '') +
    '<span class="nm">' + escapeHtml(s[1]) + '</span>' +
    (d != null ? '<span class="ds">' + fmtDist(d) + '</span>' : '') + '</div>';
}
function updateClock(){
  const el = $('nbClock'); if (!el) return;
  const d = new Date();
  el.textContent = ('0' + d.getHours()).slice(-2) + ':' + ('0' + d.getMinutes()).slice(-2);
}
let toastTimer = null;
function toast(msg){
  const el = $('toast'); if (!el) return;
  el.textContent = msg;
  el.classList.add('show');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.classList.remove('show'), 2600);
}
function renderNearBar(lat, lon, label){
  const box = $('nearBar'), list = $('nbList');
  if (!box || !list) return;
  if (lat == null){ const c = map.getCenter(); lat = c.lat; lon = c.lng; }
  const favs = getFavs(), parts = [];
  for (const id of favs){
    const s = stopById.get(id);
    if (s) parts.push(nearChip(s, haversine([lat, lon], [s[2], s[3]]), true));
  }
  if (allStops.length){
    const arr = allStops.map(s => ({ s, d: haversine([lat, lon], [s[2], s[3]]) })).sort((a, b) => a.d - b.d);
    let cnt = 0;
    for (const o of arr){
      if (favs.indexOf(o.s[0]) >= 0) continue;
      parts.push(nearChip(o.s, o.d, false));
      if (++cnt >= 5) break;
    }
  }
  list.innerHTML = parts.join('');
  list.querySelectorAll('.nb-chip').forEach(el => el.addEventListener('click', () => selectStop(el.dataset.id)));
  $('nbTitle').textContent = label || (lastPos ? 'Рядом' : 'В центре');
  box.hidden = parts.length === 0;
  updateClock();
}
setInterval(updateClock, 15000);

$('toggle').addEventListener('click', () => panel.classList.toggle('open'));
$('closeBtn').addEventListener('click', closePanel);
$('vehToggle').addEventListener('click', () => {
  vehiclesOn = !vehiclesOn;
  $('vehToggle').classList.toggle('on', vehiclesOn);
  if (vehiclesOn) { refreshVehicles(); vehiclesTimer = setInterval(refreshVehicles, 15000); }
  else { if (vehiclesTimer) clearInterval(vehiclesTimer); clearVehicles(); }
});
$('locBtn').addEventListener('click', locate);
$('geoBtn').addEventListener('click', locate);
$('favBtn').addEventListener('click', () => { if (selectedStopId) toggleFav(selectedStopId); });
$('checkUpdateBtn').addEventListener('click', checkForUpdates);

function checkForUpdates(){
  if (window.AndroidBridge && typeof window.AndroidBridge.checkUpdate === 'function'){
    toast('Проверяем обновления…');
    try { window.AndroidBridge.checkUpdate(); }
    catch(e){ toast('Не удалось проверить обновление'); }
    return;
  }
  toast('Проверяем обновления…');
  fetch(UPDATE_MANIFEST, { cache: 'no-store' })
    .then(r => r.json())
    .then(v => {
      const rc = parseInt(v.versionCode, 10) || 0;
      const rn = v.versionName || v.version || '';
      if (rc > APP_VERSION_CODE && v.url){
        if (confirm('Доступна версия ' + rn + '. Скачать обновление?')) window.open(v.url, '_blank');
      } else {
        toast('У вас последняя версия ' + APP_VERSION_NAME);
      }
    })
    .catch(() => toast('Не удалось проверить обновления. Откройте ' + UPDATE_PAGE));
}

function status(msg){ $('status').textContent = msg; }
function updateStatus(){
  let t = 'Остановок: ' + allStops.length;
  if (vehiclesOn) t += ' · транспорта: ' + activeVehicles.size;
  status(t);
  const c = $('nbCount');
  if (c) c.textContent = vehiclesOn ? ('🚌 ' + activeVehicles.size) : '';
}
function escapeHtml(s){ return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
function fmtDist(m){ return m < 1000 ? Math.round(m) + ' м' : (m/1000).toFixed(m < 10000 ? 1 : 0) + ' км'; }

/* ---------- geometry ---------- */
function haversine(a, b){
  const R = 6371000, dLat = (b[0]-a[0]) * Math.PI/180, dLon = (b[1]-a[1]) * Math.PI/180;
  const la1 = a[0]*Math.PI/180, la2 = b[0]*Math.PI/180;
  const h = Math.sin(dLat/2)**2 + Math.cos(la1)*Math.cos(la2)*Math.sin(dLon/2)**2;
  return 2*R*Math.asin(Math.min(1, Math.sqrt(h)));
}
function decodePolyline(str){
  if (!str) return [];
  let i = 0, lat = 0, lng = 0; const out = [];
  while (i < str.length){
    let sh = 0, res = 0, b;
    do { b = str.charCodeAt(i++) - 63; res |= (b & 0x1f) << sh; sh += 5; } while (b >= 0x20);
    lat += (res & 1) ? ~(res >> 1) : (res >> 1);
    sh = 0; res = 0;
    do { b = str.charCodeAt(i++) - 63; res |= (b & 0x1f) << sh; sh += 5; } while (b >= 0x20);
    lng += (res & 1) ? ~(res >> 1) : (res >> 1);
    out.push([lat * 1e-6, lng * 1e-6]);
  }
  return out;
}
function buildCum(pts){
  const cum = [0]; let acc = 0;
  for (let i = 1; i < pts.length; i++){ acc += haversine(pts[i-1], pts[i]); cum.push(acc); }
  return cum;
}
function nearestCum(pts, cum, p){
  let best = Infinity, bi = 0;
  for (let i = 0; i < pts.length; i++){ const d = haversine(pts[i], p); if (d < best){ best = d; bi = i; } }
  return cum[bi];
}
function pointAt(pts, cum, d){
  if (!pts.length) return null;
  if (d <= 0) return pts[0];
  const total = cum[cum.length-1];
  if (d >= total) return pts[pts.length-1];
  let lo = 0, hi = cum.length - 1;
  while (lo + 1 < hi){ const mid = (lo + hi) >> 1; if (cum[mid] <= d) lo = mid; else hi = mid; }
  const a = pts[lo], b = pts[hi];
  const seg = (cum[hi] - cum[lo]) || 1, t = (d - cum[lo]) / seg;
  return [a[0] + (b[0]-a[0])*t, a[1] + (b[1]-a[1])*t];
}

/* ---------- data loading ---------- */
function loadStops(){
  if (Array.isArray(window.STOPS_DATA)){ allStops = window.STOPS_DATA; initStops(); return Promise.resolve(); }
  return fetch(STOPS_URL).then(r => r.json()).then(d => { allStops = Array.isArray(d) ? d : []; initStops(); })
    .catch(e => { allStops = []; status('Ошибка загрузки: ' + e.message); });
}
function initStops(){
  stopById = new Map(allStops.map(s => [s[0], s]));
  updateStatus();
  refreshMarkers();
  renderNearBar();
  if (vehiclesOn){ setTimeout(refreshVehicles, 250); vehiclesTimer = setInterval(refreshVehicles, 15000); }
}

function stopMarker(s){
  return L.circleMarker([s[2], s[3]], {
    renderer: canvasRenderer, radius: 6.5, weight: 2,
    color: '#ffffff', fillColor: '#2563eb', fillOpacity: 1
  });
}
function refreshMarkers(){
  const zoom = map.getZoom();
  markersLayer.clearLayers();
  if (zoom < 11){ updateStatus(); return; }
  const b = map.getBounds();
  const show = allStops.filter(s => b.contains([s[2], s[3]])).slice(0, 3000);
  for (const s of show){
    const m = stopMarker(s);
    m.on('click', (e) => { if (e && e.originalEvent) L.DomEvent.stopPropagation(e.originalEvent); selectStop(s[0]); });
    m.bindTooltip(s[1], { direction: 'top', offset: [0, -6] });
    markersLayer.addLayer(m);
  }
  updateStatus();
}
map.on('moveend zoomend', () => { refreshMarkers(); if (vehiclesOn) refreshVehicles(); });
map.on('moveend', () => { if (!lastPos) renderNearBar(); });

function nearestStop(latlng){
  if (map.getZoom() < 13) return null;
  const pt = map.latLngToContainerPoint(latlng);
  const b = map.getBounds();
  let best = null, bestD = 30;
  for (const s of allStops){
    if (!b.contains([s[2], s[3]])) continue;
    const p = map.latLngToContainerPoint([s[2], s[3]]);
    const d = Math.hypot(p.x - pt.x, p.y - pt.y);
    if (d < bestD){ bestD = d; best = s; }
  }
  return best;
}
map.on('click', (e) => {
  const s = nearestStop(e.latlng);
  if (s) selectStop(s[0]); else closePanel();
});

/* ---------- api ---------- */
function fetchJson(url){
  return fetch(url).then(r => { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); });
}
function apiPath(kind, id){ return '/api/' + kind + '/' + encodeURIComponent(id); }
function bridgeCall(method, id){
  return new Promise((resolve, reject) => {
    const cb = 'c' + (++bridgeSeq);
    const to = setTimeout(() => { if (bridgePending[cb]){ delete bridgePending[cb]; reject(new Error('timeout')); } }, 12000);
    bridgePending[cb] = { resolve: d => { clearTimeout(to); resolve(d); }, reject: e => { clearTimeout(to); reject(e); } };
    try { window.AndroidBridge[method](id, cb); }
    catch(e){ clearTimeout(to); delete bridgePending[cb]; reject(e); }
  });
}
function fetchStop(id){
  const direct = API + '/stop_v2/' + encodeURIComponent(id);
  const rel = apiPath('stop', id);
  const viaFetch = () => fetchJson(rel)
    .catch(() => fetchJson(LOCAL + rel))
    .catch(() => fetchJson(direct))
    .catch(() => fetchJson(PROXY + encodeURIComponent(direct)));
  if (window.AndroidBridge && typeof window.AndroidBridge.fetchStop === 'function'){
    return bridgeCall('fetchStop', id).catch(() => viaFetch());
  }
  return viaFetch();
}
function fetchRoute(id){
  const direct = API + '/route_v3/' + encodeURIComponent(id);
  const rel = apiPath('route', id);
  const viaFetch = () => fetchJson(rel)
    .catch(() => fetchJson(LOCAL + rel))
    .catch(() => fetchJson(direct))
    .catch(() => fetchJson(PROXY + encodeURIComponent(direct)));
  if (window.AndroidBridge && typeof window.AndroidBridge.fetchRoute === 'function'){
    return bridgeCall('fetchRoute', id).catch(() => viaFetch());
  }
  return viaFetch();
}
window.onBridgeStop = function(cb, b64, err){
  const p = bridgePending[cb]; if (!p) return; delete bridgePending[cb];
  if (err){ p.reject(new Error(err)); return; }
  try { p.resolve(JSON.parse(decodeURIComponent(escape(atob(b64))))); } catch(e){ p.reject(e); }
};
function getRoute(routeId){
  if (!routeCache.has(routeId)){
    routeCache.set(routeId, fetchRoute(routeId).catch(() => null));
  }
  return routeCache.get(routeId);
}
function getPathInfo(routeId, pathId){
  const key = routeId + '|' + pathId;
  if (!pathCache.has(key)){
    pathCache.set(key, getRoute(routeId).then(r => {
      if (!r) return null;
      for (const dir of (r.directions || [])){
        for (const p of (dir.routePaths || [])){
          if (p.id === pathId){
            const pts = decodePolyline(p.encodedPolyline || '');
            if (pts.length < 2) return null;
            return { pts, cum: buildCum(pts), stops: p.stops || [] };
          }
        }
      }
      return null;
    }));
  }
  return pathCache.get(key);
}

/* ---------- stop board ---------- */
function renderBoard(data){
  const routes = data.routePath || [];
  const arrivals = [];
  for (const rp of routes) for (const f of (rp.externalForecast || [])) arrivals.push({ rp, f });
  arrivals.sort((a, b) => a.f.time - b.f.time);
  const top = arrivals.slice(0, 5);
  let html = '<div class="stop-title">' + escapeHtml(data.name || 'Остановка') + '</div>';
  html += '<div class="stop-meta">Маршрутов: ' + routes.length + ' · ближайших: ' + top.length + ' · ' + new Date().toLocaleTimeString() + '</div>';
  if (!top.length){ html += '<div class="empty">Нет прогноза прибытия</div>'; $('board').innerHTML = html; return; }
  for (const a of top){
    const rp = a.rp, f = a.f;
    const color = rp.color || '#94a3b8';
    const min = Math.max(1, Math.round(f.time / 60));
    const dest = rp.lastStopName ? ('→ ' + escapeHtml(rp.lastStopName)) : '';
    const electro = rp.electrobus ? ' · электробус' : '';
    const live = f.byTelemetry === 1 ? '<small>● GPS</small>' : '<small style="color:#64748b">расписание</small>';
    html += '<div class="arr">' +
      '<div class="badge" style="background:' + escapeHtml(color) + '">' + escapeHtml(rp.number || '?') + '</div>' +
      '<div class="dest"><b>' + escapeHtml((rp.type || '').toString()) + '</b> ' + dest + escapeHtml(electro) + '</div>' +
      '<div class="eta">' + min + ' мин' + live + '</div>' +
    '</div>';
  }
  $('board').innerHTML = html;
}
async function selectStop(id){
  selectedStopId = id;
  updateFavBtn();
  const s = stopById.get(id);
  if (s) map.flyTo([s[2], s[3]], Math.max(map.getZoom(), 15), { duration: 0.6 });
  $('board').innerHTML = '<div class="empty">Загрузка расписания…</div>';
  openPanel();
  try { renderBoard(await fetchStop(id)); }
  catch(e){ $('board').innerHTML = '<div class="empty">Не удалось получить данные.<br>Ошибка: ' + escapeHtml(e.message) + '</div>'; }
  if (refreshTimer) clearInterval(refreshTimer);
  refreshTimer = setInterval(async () => {
    if (!selectedStopId) return;
    try { renderBoard(await fetchStop(selectedStopId)); } catch(e){}
  }, 30000);
}

/* ---------- vehicles (animated) ---------- */
function modeOf(type, electro){
  const t = (type || '').toLowerCase();
  if (t.indexOf('tram') >= 0 || t.indexOf('трам') >= 0) return 'tram';
  if (electro) return 'electro';
  return 'bus';
}
function modeIcon(mode){
  return mode === 'tram' ? '🚋' : '🚌';
}
function vehicleIcon(num, color, mode, live){
  const border = mode === 'tram' ? '#f87171' : (mode === 'electro' ? '#4ade80' : '#38bdf8');
  return L.divIcon({
    className: '',
    html: '<div class="veh' + (live ? '' : ' sched') + '" style="border-color:' + border + '">' +
          '<span class="vi">' + modeIcon(mode) + '</span><span class="vn">' + escapeHtml(num) + '</span></div>',
    iconSize: [0, 0]
  });
}
function clearVehicles(){
  for (const v of activeVehicles.values()) vehiclesLayer.removeLayer(v.marker);
  activeVehicles.clear();
  updateStatus();
}
function mapLimit(items, limit, fn){
  return new Promise(resolve => {
    const out = new Array(items.length);
    let i = 0, active = 0, done = 0;
    if (!items.length) return resolve(out);
    const next = () => {
      while (active < limit && i < items.length){
        const idx = i++;
        active++;
        Promise.resolve().then(() => fn(items[idx], idx))
          .then(r => { out[idx] = r; }, () => { out[idx] = null; })
          .then(() => { active--; done++; if (done === items.length) resolve(out); else next(); });
      }
    };
    next();
  });
}
function sampleStops(){
  const b = map.getBounds();
  const zoom = map.getZoom();
  const N = zoom >= 16 ? 4 : (zoom >= 14 ? 5 : 6);
  const sw = b.getSouthWest(), ne = b.getNorthEast();
  const latStep = (ne.lat - sw.lat) / N, lngStep = (ne.lng - sw.lng) / N;
  const cos = Math.max(0.2, Math.cos(((sw.lat + ne.lat) / 2) * Math.PI / 180));
  const chosen = new Map();
  const lim = latStep * latStep;
  for (let y = 0; y < N; y++){
    for (let x = 0; x < N; x++){
      const clat = sw.lat + (y + 0.5) * latStep;
      const clng = sw.lng + (x + 0.5) * lngStep;
      let best = null, bestD = Infinity;
      for (let k = 0; k < allStops.length; k++){
        const s = allStops[k];
        const dy = s[2] - clat, dx = (s[3] - clng) * cos;
        const d = dx * dx + dy * dy;
        if (d < bestD){ bestD = d; best = s; }
      }
      if (best && bestD <= lim) chosen.set(best[0], best);
    }
  }
  if (chosen.size < 12){
    const inb = allStops.filter(s => b.contains([s[2], s[3]]));
    const step = Math.max(1, Math.floor(inb.length / 24));
    for (let k = 0; k < inb.length; k += step) chosen.set(inb[k][0], inb[k]);
  }
  return Array.from(chosen.values()).slice(0, 64);
}
function fmtDist(m){
  if (m == null || !isFinite(m)) return '—';
  return m >= 1000 ? (m / 1000).toFixed(1).replace('.', ',') + ' км' : Math.round(m) + ' м';
}
function vehStopName(st){
  if (!st) return '—';
  const byId = st.id ? stopById.get(st.id) : null;
  return st.name || (byId ? byId[1] : '—');
}
function buildVehiclePopup(av){
  const c = av.data || {};
  const now = Date.now();
  const mode = av.mode || modeOf(c.type, c.electrobus);
  const mins = av.arrival ? Math.max(0, Math.round((av.arrival - now) / 60000)) : null;
  const reportName = vehStopName(stopById.get(c.stopId) ? { name: (stopById.get(c.stopId) || [])[1] } : null);
  let h = '<div class="vp-head"><span class="vp-ico">' + modeIcon(mode) + '</span>' +
    '<b>' + escapeHtml(c.number || '?') + '</b>' +
    '<span class="vp-live ' + (c.live ? 'on' : 'off') + '">' + (c.live ? 'GPS' : 'расписание') + '</span></div>';
  h += '<div class="vp-row"><span>Прибытие</span><b>' + escapeHtml(reportName) +
    (mins != null ? ' · ' + mins + ' мин' : '') + '</b></div>';
  const info = av.info;
  if (info && info.stops && info.stops.length){
    if (av.stopCumFor !== info){
      av.stopCumFor = info;
      av.stopCum = info.stops.map(st => nearestCum(info.pts, info.cum, [st.lat, st.lon]));
    }
    const cum = av.stopCum, stops = info.stops;
    const cur = (av.curDist != null) ? av.curDist : (av.targetDist != null ? av.targetDist : 0);
    let nx = stops.length - 1;
    for (let i = 0; i < cum.length; i++){ if (cum[i] >= cur){ nx = i; break; } }
    const pv = Math.max(0, nx - 1);
    const nextName = vehStopName(stops[nx]);
    const prevName = vehStopName(stops[pv]);
    const tail = stops.slice(nx + 1, nx + 4).map(vehStopName).filter(Boolean);
    h += '<div class="vp-row"><span>Сейчас</span><b>' + escapeHtml(prevName) + ' → ' + escapeHtml(nextName) + '</b></div>';
    h += '<div class="vp-row"><span>До следующей</span><b>' + fmtDist(cum[nx] - cur) + '</b></div>';
    if (tail.length) h += '<div class="vp-row"><span>Далее</span><b>' + escapeHtml(tail.join(' · ')) + '</b></div>';
    h += '<div class="vp-row"><span>Направление</span><b>' + escapeHtml(vehStopName(stops[0])) + ' → ' +
      escapeHtml(vehStopName(stops[stops.length - 1])) + '</b></div>';
  } else {
    h += '<div class="vp-row"><span>Маршрут</span><b>геометрия недоступна</b></div>';
  }
  h += '<div class="vp-foot">борт ' + escapeHtml(String(c.tmId || '—')) + ' · путь ' + escapeHtml(String(c.pathId || '—')) + '</div>';
  return h;
}
function fetchStopCached(id){
  const c = boardCache.get(id);
  if (c && Date.now() - c.t < 8000) return c.p;
  const p = fetchStop(id);
  boardCache.set(id, { t: Date.now(), p });
  p.catch(() => boardCache.delete(id));
  return p;
}
function upsertVehicle(c, info, now){
  let targetDist = null;
  if (info){
    const idx = info.stops.findIndex(s => s.id === c.stopId);
    if (idx >= 0){ const st = info.stops[idx]; targetDist = nearestCum(info.pts, info.cum, [st.lat, st.lon]); }
    else { const st = stopById.get(c.stopId); if (st) targetDist = nearestCum(info.pts, info.cum, [st[2], st[3]]); }
  }
  let av = activeVehicles.get(c.tmId);
  if (!av){
    const st = stopById.get(c.stopId);
    const start = info ? info.pts[0] : (st ? [st[2], st[3]] : null);
    if (!start) return;
    const m = L.marker(start, { icon: vehicleIcon(c.number, c.color, modeOf(c.type, c.electrobus), c.live), zIndexOffset: 1000 });
    m.bindTooltip('', { direction: 'top', offset: [0, -10] });
    m.on('click', (e) => { if (e && e.originalEvent) L.DomEvent.stopPropagation(e.originalEvent); });
    const holder = { marker: m, curDist: null, data: c };
    m.bindPopup(() => buildVehiclePopup(holder), { className: 'veh-pop', maxWidth: 300, minWidth: 230, offset: [0, -12], closeButton: true });
    vehiclesLayer.addLayer(m);
    av = holder;
    activeVehicles.set(c.tmId, av);
  } else {
    av.marker.setIcon(vehicleIcon(c.number, c.color, modeOf(c.type, c.electrobus), c.live));
  }
  av.info = info;
  av.targetDist = targetDist;
  av.arrival = now + c.time * 1000;
  av.number = c.number;
  av.live = c.live;
  av.data = c;
  av.mode = modeOf(c.type, c.electrobus);
  const mins = Math.max(0, Math.round(c.time / 60));
  av.marker.setTooltipContent((c.number || '?') + ' · ' + mins + ' мин' + (c.live ? ' · GPS' : ' · расписание'));
  updateStatus();
}
async function refreshVehicles(){
  if (!vehiclesOn) return;
  if (vehiclesBusy){ vehiclesDirty = true; return; }
  if (map.getZoom() < 12){ clearVehicles(); return; }
  vehiclesBusy = true;
  try {
    const stops = sampleStops();
    const boards = await mapLimit(stops, 10, s => fetchStopCached(s[0]).then(d => ({ s, d })).catch(() => null));
    const byTm = new Map();
    for (const r of boards){
      if (!r || !r.d) continue;
      for (const rp of (r.d.routePath || [])){
        for (const f of (rp.externalForecast || [])){
          if (!f.tmId || !f.time) continue;
          const cand = { tmId: f.tmId, stopId: r.s[0], routeId: rp.id, pathId: f.routePathId,
            number: rp.number, color: rp.color, type: rp.type, electrobus: rp.electrobus,
            time: f.time, live: f.byTelemetry === 1 };
          const prev = byTm.get(f.tmId);
          if (!prev || cand.time < prev.time || (cand.time === prev.time && cand.live && !prev.live)) byTm.set(f.tmId, cand);
        }
      }
    }
    const now = Date.now();
    const list = Array.from(byTm.values());
    const keep = new Set(list.map(v => v.tmId));
    for (const [k, v] of activeVehicles){ if (!keep.has(k)){ vehiclesLayer.removeLayer(v.marker); activeVehicles.delete(k); } }
    await mapLimit(list, 6, async (c) => {
      const info = await getPathInfo(c.routeId, c.pathId);
      upsertVehicle(c, info, now);
    });
  } finally {
    vehiclesBusy = false;
    updateStatus();
    if (vehiclesDirty){ vehiclesDirty = false; setTimeout(refreshVehicles, 200); }
  }
}
let animStarted = false;
function animateVehicles(){
  const now = Date.now();
  for (const v of activeVehicles.values()){
    if (!v.info || v.targetDist == null) continue;
    const remain = Math.max(0, (v.arrival - now) / 1000);
    let target = v.targetDist - SPEED * remain;
    if (target < 0) target = 0;
    if (v.curDist == null) v.curDist = target;
    else v.curDist += (target - v.curDist) * 0.12;
    const p = pointAt(v.info.pts, v.info.cum, v.curDist);
    if (p) v.marker.setLatLng(p);
  }
  requestAnimationFrame(animateVehicles);
}
if (!animStarted){ animStarted = true; requestAnimationFrame(animateVehicles); }

/* ---------- geolocation & nearest ---------- */
function locate(){
  if (!navigator.geolocation){ toast('Геолокация недоступна'); $('nearList').innerHTML = '<div class="empty">Геолокация недоступна на устройстве.</div>'; return; }
  toast('Определяем местоположение…');
  $('nearList').innerHTML = '<div class="empty">Определяем местоположение…</div>';
  navigator.geolocation.getCurrentPosition(onPos, onPosErr, { enableHighAccuracy: true, timeout: 15000, maximumAge: 0 });
}
function onPos(pos){
  const lat = pos.coords.latitude, lon = pos.coords.longitude;
  lastPos = [lat, lon];
  map.flyTo([lat, lon], 15, { duration: 0.8 });
  userLayer.clearLayers();
  L.marker([lat, lon], { icon: L.divIcon({ className: '', html: '<div class="userdot"></div>', iconSize: [0,0] }), zIndexOffset: 2000 }).addTo(userLayer);
  renderNearest(lat, lon);
  renderNearBar(lat, lon, 'Рядом');
  if (vehiclesOn) refreshVehicles();
}
function onPosErr(e){
  const msg = (e && e.code === 1) ? 'Доступ к геолокации запрещён. Разрешите его в настройках.' : 'Не удалось определить местоположение.';
  toast(msg);
  $('nearList').innerHTML = '<div class="empty">' + msg + '</div>';
}
function renderNearest(lat, lon){
  if (!allStops.length){ $('nearList').innerHTML = '<div class="empty">Остановки ещё загружаются…</div>'; return; }
  const n = parseInt($('nearCount').value, 10) || 3;
  const arr = allStops.map(s => ({ s, d: haversine([lat, lon], [s[2], s[3]]) }))
    .sort((a, b) => a.d - b.d).slice(0, n);
  $('nearList').innerHTML = arr.map(o => {
    const s = o.s;
    return '<div class="nearItem" data-id="' + s[0] + '">' +
      '<div class="pin">🚏</div>' +
      '<div class="nm">' + escapeHtml(s[1]) + '</div>' +
      '<div class="ds" title="Примерное время пешком">' + fmtDist(o.d) + (o.d < 3000 ? ' · ' + Math.max(1, Math.round(o.d / 80)) + ' мин' : '') + '</div>' +
    '</div>';
  }).join('');
  $('nearList').querySelectorAll('.nearItem').forEach(el => {
    el.addEventListener('click', () => selectStop(el.dataset.id));
  });
}
$('nearCount').addEventListener('change', () => { if (lastPos) renderNearest(lastPos[0], lastPos[1]); });
const saved = parseInt(localStorage.getItem('nearCount'), 10);
if (saved >= 1 && saved <= 3) $('nearCount').value = String(saved);
$('nearCount').addEventListener('change', () => localStorage.setItem('nearCount', $('nearCount').value));

/* ---------- search ---------- */
let searchTimer = null;
$('search').addEventListener('focus', openPanel);
$('search').addEventListener('input', () => {
  openPanel();
  clearTimeout(searchTimer);
  searchTimer = setTimeout(() => {
    const q = $('search').value.trim().toLowerCase();
    if (q.length < 2){ $('results').innerHTML = ''; return; }
    const hits = allStops.filter(s => s[1].toLowerCase().includes(q)).slice(0, 25);
    $('results').innerHTML = hits.map(s =>
      '<div class="res" data-id="' + s[0] + '">' + escapeHtml(s[1]) + '<br><small>' + s[2].toFixed(4) + ', ' + s[3].toFixed(4) + '</small></div>'
    ).join('');
    $('results').querySelectorAll('.res').forEach(el => {
      el.addEventListener('click', () => { selectStop(el.dataset.id); $('results').innerHTML = ''; $('search').value = ''; });
    });
  }, 150);
});

loadStops();
