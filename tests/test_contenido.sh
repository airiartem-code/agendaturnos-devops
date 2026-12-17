#!/usr/bin/env sh
# Pruebas de contenido de AgendaTurnos (no requieren Docker).
# Revisan que existan los archivos obligatorios y que el portal tenga la funcionalidad mínima.
set -eu
fallos=0

ok()    { echo "  OK    $1"; }
falla() { echo "  FALLA $1"; fallos=$((fallos + 1)); }

contiene() {  # contiene <archivo> <texto> <descripción>
  if grep -q "$2" "$1"; then ok "$3"; else falla "$3"; fi
}

echo "1) Archivos obligatorios"
for f in src/index.html src/verificacion.html src/styles.css src/app.js \
         nginx/default.conf Dockerfile compose.yaml .gitignore .env.example README.md; do
  if [ -f "$f" ]; then ok "$f"; else falla "falta $f"; fi
done

echo "2) Contenido del portal (index.html)"
contiene src/index.html "Especialidades disponibles"  "muestra especialidades"
contiene src/index.html "Horarios disponibles"        "muestra horarios simulados"
contiene src/index.html 'id="form-solicitud"'         "incluye formulario de solicitud"
contiene src/index.html "Estado general del servicio" "muestra estado del servicio"
contiene src/index.html 'href="verificacion.html"'    "enlaza la ruta de verificación"

echo "3) Ruta de verificación (verificacion.html)"
contiene src/verificacion.html "ESTADO: OK"           "declara ESTADO: OK"
contiene src/verificacion.html "agendaturnos-web"     "identifica el servicio"

echo "4) Higiene del repositorio"
if [ -f .env ]; then falla ".env no debe versionarse"; else ok "no hay .env en el repositorio"; fi
if grep -rEiq "(password|passwd|secret|token|api[_-]?key)[[:space:]]*[:=]" src nginx compose.yaml .env.example; then
  falla "posible credencial en archivos del proyecto"
else
  ok "sin credenciales en el código"
fi

echo
if [ "$fallos" -eq 0 ]; then echo "Resultado: todas las pruebas de contenido aprobadas"; else echo "Resultado: $fallos prueba(s) fallida(s)"; exit 1; fi
