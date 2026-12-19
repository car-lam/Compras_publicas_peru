#!/usr/bin/env bash
# Descarga los CSV anuales del OCP Data Registry (fuente: OECE, CC BY 4.0).
# Uso: ./descargar.sh 2024 2025 2026
set -euo pipefail
cd "$(dirname "$0")"
base="https://data.open-contracting.org/en/publication/135/download"
# Solo las tablas que usa el proyecto (parties trae correos y teléfonos: no publicarla).
tablas=(main awards awards_suppliers contracts tender_tenderers tender_items parties)

[ $# -gt 0 ] || { echo "Uso: $0 AÑO [AÑO...]" >&2; exit 1; }
for a in "$@"; do
  [[ "$a" =~ ^20[0-9]{2}$ ]] || { echo "Año no válido: $a" >&2; exit 1; }
  dir="datos/crudos/$a"
  if [ -f "$dir/main.csv" ]; then echo "$a: ya existe, lo salto"; continue; fi
  mkdir -p "$dir"
  tgz="datos/crudos/$a.csv.tar.gz"
  echo "$a: descargando..."
  curl -fL --retry 3 -o "$tgz.parcial" "$base?name=$a.csv.tar.gz"
  mv "$tgz.parcial" "$tgz"
  miembros=(); for t in "${tablas[@]}"; do miembros+=("$a/$t.csv"); done
  tar xzf "$tgz" -C "$dir" --strip-components=1 --no-same-owner "${miembros[@]}"
  rm "$tgz"
  echo "$a: listo en $dir"
done
