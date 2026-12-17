#!/usr/bin/env sh
# Verifica el servicio en ejecución: página principal, ruta de verificación y ruta inexistente.
# Uso: sh scripts/verificar_servicio.sh [URL_BASE]   (por defecto http://localhost:8080)
set -u
BASE="${1:-http://localhost:8080}"
fallos=0

revisar() {  # revisar <ruta> <código esperado> [texto esperado]
  codigo=$(curl -s -o /tmp/respuesta.html -w '%{http_code}' "$BASE$1")
  if [ "$codigo" != "$2" ]; then
    echo "  FALLA $1 -> HTTP $codigo (se esperaba $2)"; fallos=$((fallos + 1)); return
  fi
  if [ -n "${3:-}" ] && ! grep -q "$3" /tmp/respuesta.html; then
    echo "  FALLA $1 -> HTTP $codigo pero sin el texto \"$3\""; fallos=$((fallos + 1)); return
  fi
  echo "  OK    $1 -> HTTP $codigo ${3:+(contiene \"$3\")}"
}

echo "Verificando $BASE"
revisar /                    200 "AgendaTurnos"
revisar /verificacion.html   200 "ESTADO: OK"
revisar /styles.css          200
revisar /ruta-inexistente    404

if [ "$fallos" -eq 0 ]; then echo "Servicio verificado correctamente"; else echo "$fallos verificación(es) fallida(s)"; exit 1; fi
