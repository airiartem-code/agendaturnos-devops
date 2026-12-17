// AgendaTurnos: comportamiento mínimo del portal (sin backend).

// 1) El formulario es solo de demostración: no envía ni guarda datos.
document.getElementById('form-solicitud').addEventListener('submit', function (evento) {
  evento.preventDefault();
  document.getElementById('mensaje').hidden = false;
  this.reset();
});

// 2) Estado general: consulta la ruta de verificación del mismo servidor.
function marcarEstado(ok) {
  const texto = ok ? 'Servicio operativo' : 'Servicio no disponible';
  document.getElementById('estado-texto').textContent = texto;
  document.getElementById('estado-portal').textContent = ok ? 'Operativo (verificacion.html respondió 200)' : 'Sin respuesta de verificacion.html';
  document.getElementById('estado-chip').classList.add(ok ? 'ok' : 'error');
}

fetch('verificacion.html', { cache: 'no-store' })
  .then(function (r) { marcarEstado(r.ok); })
  .catch(function () { marcarEstado(false); });
