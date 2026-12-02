// si se abre sin servidor, apunta a localhost:8080
const BASE_API = location.protocol.startsWith('http') ? '' : 'http://localhost:8080';

async function llamarApi(metodo, ruta, cuerpo) {
  let r;
  try {
    r = await fetch(BASE_API + ruta, {
      method: metodo,
      headers: { 'Content-Type': 'application/json' },
      body: cuerpo ? JSON.stringify(cuerpo) : undefined
    });
  } catch (e) {
    throw { status: 0, mensaje: 'No se pudo conectar con el servidor. Verifique que Spring Boot esté en ejecución (puerto 8080).', detalles: [] };
  }
  let datos = null;
  try { datos = await r.json(); } catch (e) { }
  if (!r.ok) {
    throw { status: r.status, mensaje: (datos && datos.mensaje) || r.statusText, detalles: (datos && datos.detalles) || [] };
  }
  return { status: r.status, datos: datos };
}

const aIso = d => { const m = /^(\d{2})\/(\d{2})\/(\d{4})$/.exec(d); return m ? m[3] + '-' + m[2] + '-' + m[1] : d; };
const aLocal = d => { const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(d); return m ? m[3] + '/' + m[2] + '/' + m[1] : d; };
const fechaLocal = f => String(f.getDate()).padStart(2, '0') + '/' + String(f.getMonth() + 1).padStart(2, '0') + '/' + f.getFullYear();

function alertaError(e) {
  const det = (e.detalles || []).map(d => '<br>' + esc(d)).join('');
  return '<div class="alert"><b>No se pudo continuar' + (e.status ? ' (HTTP ' + e.status + ')' : '') + '.</b><br>' + esc(e.mensaje) + det + '</div>';
}

function dialogoOk(html) {
  $('#shade').style.display = 'block';
  const d = $('#dlg');
  d.style.display = 'block';
  d.innerHTML = '<div class="t">Mensaje del sistema</div><div class="m">' + html + '</div><div class="b p" id="ac">Aceptar</div>';
  $('#ac').onclick = () => { d.style.display = 'none'; $('#shade').style.display = 'none'; };
}

const pant80 = SC.find(s => s.id === '8.0');
pant80.fields[0].ro = false;
pant80.fields.find(f => f.k === 'correo').req = true;
pant80.api = async function () {
  const cuerpo = {};
  cur.fields.forEach((x, i) => { cuerpo[x.k] = $('#f' + i).value.trim(); });
  try {
    const r = await llamarApi('POST', '/api/proveedores', cuerpo);
    const p = r.datos;
    log(cur.name, 'P-' + String(p.id).padStart(6, '0'));
    $('#al').innerHTML = '';
    dialogoOk('Proveedor registrado correctamente.<br><b>' + esc(p.razonSocial) + '</b><br>RUC ' + esc(p.ruc) +
      '<br><small>Respuesta del servidor: HTTP ' + r.status + ' Created</small>');
  } catch (e) {
    $('#al').innerHTML = alertaError(e);
  }
};

let proveedoresPreseleccionados = [];

function vista11() {
  $('.body').innerHTML =
    '<h2>Buscar Proveedor</h2><div id="al"></div>' +
    '<fieldset><legend>Criterios de búsqueda</legend><div class="grid"><label>RUC o razón social</label><div><input class="f" id="q"></div><label></label><div></div></div></fieldset>' +
    '<div class="btns" style="margin:0 0 12px"><div class="b p" id="bb">Buscar</div><div class="b" id="bn">Registrar nuevo</div><div class="b" id="bs">Salir</div></div>' +
    '<fieldset><legend>Resultados</legend><div id="res"></div>' +
    '<div class="btns"><div class="b p" id="bsel">Usar en solicitud</div></div></fieldset>';
  let lista = [], elegido = -1;
  const pintar = () => {
    $('#res').innerHTML = '<table><tr><th>RUC</th><th>Razón social</th><th>Contacto</th><th>Teléfono</th><th>Estado</th></tr>' +
      (lista.map((p, i) => '<tr data-i="' + i + '"><td>' + esc(p.ruc) + '</td><td>' + esc(p.razonSocial) + '</td><td>' + esc(p.contacto || '') +
        '</td><td>' + esc(p.telefono || '') + '</td><td>' + esc(p.estado) + '</td></tr>').join('') ||
        '<tr><td colspan="5">No se encontraron proveedores.</td></tr>') + '</table>';
    $('#res').querySelectorAll('tr[data-i]').forEach(tr => tr.onclick = () => {
      elegido = +tr.dataset.i;
      $('#res').querySelectorAll('tr').forEach(r => r.classList.remove('selrow'));
      tr.classList.add('selrow');
    });
  };
  const buscar = async () => {
    try {
      const r = await llamarApi('GET', '/api/proveedores?q=' + encodeURIComponent($('#q').value.trim()));
      lista = r.datos; elegido = -1; $('#al').innerHTML = ''; pintar();
      log('Consulta: Buscar Proveedor', '—');
    } catch (e) { $('#al').innerHTML = alertaError(e); }
  };
  $('#bb').onclick = buscar;
  $('#q').onkeydown = e => { if (e.key === 'Enter') buscar(); };
  $('#bn').onclick = () => go('8.0');
  $('#bs').onclick = home;
  $('#bsel').onclick = () => {
    if (elegido < 0) { $('#al').innerHTML = '<div class="alert">Seleccione un proveedor de la lista.</div>'; return; }
    proveedoresPreseleccionados = [lista[elegido].id];
    go('1.0');
  };
  buscar();
}

async function vista10() {
  $('.body').innerHTML = '<h2>Solicitar Cotización</h2><p>Cargando datos del servidor...</p>';
  let productos = [], proveedores = [];
  try {
    productos = (await llamarApi('GET', '/api/productos')).datos;
    proveedores = (await llamarApi('GET', '/api/proveedores')).datos;
  } catch (e) {
    $('.body').innerHTML = '<h2>Solicitar Cotización</h2>' + alertaError(e);
    return;
  }
  const hoy = new Date(), limite = new Date(Date.now() + 7 * 86400000);
  const opciones = productos.map(p => '<option value="' + p.id + '">' + esc(p.codigo + ' - ' + p.nombre) + '</option>').join('');
  const fila = () => '<tr><td><select class="f pr">' + opciones + '</select></td><td><input class="f qt" value="1"></td></tr>';
  $('.body').innerHTML =
    '<h2>Solicitar Cotización</h2><div id="al"></div>' +
    '<fieldset><legend>Datos del documento</legend><div class="grid">' +
    '<label>Número</label><div><input class="f ro" readonly value="Se asigna al emitir"></div>' +
    '<label>Estado</label><div><input class="f ro" readonly value="Emitida"></div>' +
    '<label>Fecha *</label><div><input class="f" id="fe" value="' + fechaLocal(hoy) + '"></div>' +
    '<label>Fecha límite *</label><div><input class="f" id="fl" value="' + fechaLocal(limite) + '"></div></div></fieldset>' +
    '<fieldset><legend>Detalle (producto y cantidad)</legend><table id="it"><tr><th>Producto</th><th style="width:120px">Cantidad</th></tr>' + fila() + '</table>' +
    '<div style="display:flex;gap:8px"><div class="b sb" id="addr">Agregar fila</div><div class="b sb" id="delr">Quitar fila</div></div></fieldset>' +
    '<fieldset><legend>Proveedores a consultar *</legend><table id="pv"><tr><th style="width:30px"></th><th>RUC</th><th>Razón social</th><th>Contacto</th></tr>' +
    proveedores.map(p => '<tr><td><input type="checkbox" value="' + p.id + '"' + (proveedoresPreseleccionados.includes(p.id) ? ' checked' : '') + '></td><td>' +
      esc(p.ruc) + '</td><td>' + esc(p.razonSocial) + '</td><td>' + esc(p.contacto || '') + '</td></tr>').join('') +
    '</table><div class="b sb" id="bpv">Buscar / registrar proveedor</div></fieldset>' +
    '<div class="btns"><div class="b p" id="bp">Enviar solicitud</div><div class="b" id="bs">Salir</div></div>';
  proveedoresPreseleccionados = [];
  $('#addr').onclick = () => { $('#it').insertAdjacentHTML('beforeend', fila()); };
  $('#delr').onclick = () => { const t = $('#it'); if (t.rows.length > 2) t.deleteRow(-1); };
  $('#bpv').onclick = () => go('1.1');
  $('#bs').onclick = home;
  $('#bp').onclick = async () => {
    const errs = [];
    ['fe', 'fl'].forEach(id => $('#' + id).classList.remove('err'));
    if (!dateOk($('#fe').value.trim())) { errs.push('Fecha: use el formato dd/mm/aaaa'); $('#fe').classList.add('err'); }
    if (!dateOk($('#fl').value.trim())) { errs.push('Fecha límite: use el formato dd/mm/aaaa'); $('#fl').classList.add('err'); }
    const items = [];
    document.querySelectorAll('#it tr').forEach((tr, i) => {
      if (i === 0) return;
      const cant = tr.querySelector('.qt').value.trim();
      if (!/^[1-9]\d*$/.test(cant)) errs.push('Fila ' + i + ': la cantidad debe ser un entero mayor a cero');
      items.push({ idProducto: +tr.querySelector('.pr').value, cantidad: +cant });
    });
    const ids = [...document.querySelectorAll('#pv input:checked')].map(c => +c.value);
    if (!ids.length) errs.push('Elija al menos un proveedor');
    if (errs.length) { $('#al').innerHTML = '<div class="alert"><b>No se pudo continuar.</b><br>' + errs.map(esc).join('<br>') + '</div>'; return; }
    try {
      const r = await llamarApi('POST', '/api/solicitudes-cotizacion',
        { fecha: aIso($('#fe').value.trim()), fechaLimite: aIso($('#fl').value.trim()), items: items, idsProveedores: ids });
      const s = r.datos;
      log('Solicitar Cotización', s.nro);
      $('#al').innerHTML = '';
      dialogoOk('Solicitud emitida correctamente.<br><b>' + esc(s.nro) + '</b><br>' + s.items.length + ' ítem(s) · ' + s.proveedores.length +
        ' proveedor(es)<br><small>Respuesta del servidor: HTTP ' + r.status + ' Created</small>');
    } catch (e) { $('#al').innerHTML = alertaError(e); }
  };
}

// reemplaza go() para dibujar las pantallas conectadas
const irA = go;
go = function (id) {
  irA(id);
  if (id === '1.0') vista10();
  else if (id === '1.1') vista11();
};
