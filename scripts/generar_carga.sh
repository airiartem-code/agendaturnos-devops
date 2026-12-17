#!/usr/bin/env sh
# Genera N solicitudes controladas y muestra código HTTP y tiempo total de cada una.
# Uso: sh scripts/generar_carga.sh [N] [URL]   (por defecto 20 solicitudes a http://localhost:8080/)
N="${1:-20}"
URL="${2:-http://localhost:8080/}"
i=1
while [ "$i" -le "$N" ]; do
  printf '%02d ' "$i"
  curl -s -o /dev/null -w '%{http_code} %{time_total}s\n' "$URL"
  i=$((i + 1))
done
