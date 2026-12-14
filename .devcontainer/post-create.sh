#!/usr/bin/env bash
# Se ejecuta una vez, al crear el Codespace.
# No crea login.cl: cada alumno lo hace con mkiraf como parte de la práctica.
# Solo deja una red de seguridad en ~/.iraf/loginuser.cl, que se usa si se
# arranca IRAF sin haber hecho mkiraf (login.cl por defecto de ~/.iraf).
set -uo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$HOME/.iraf"
cat > "$HOME/.iraf/loginuser.cl" <<'CL'
# Ajustes por defecto (solo si no hay login.cl propio en la carpeta de trabajo)
set imtype = "fits"
set stdimage = "imt4096"
keep
CL

# Por si quedó de una versión anterior del entorno.
rm -f "$REPO/loginuser.cl"

# Datos originales en solo lectura: ninguna tarea de IRAF puede sobrescribirlos.
# (Solo los ficheros; las carpetas siguen escribibles para que git pull funcione.)
find "$REPO/datos" -type f -exec chmod a-w {} + 2>/dev/null || true

mkdir -p "$REPO/trabajo" "$REPO/resultados"
echo "Entorno listo. Trabaja en la carpeta trabajo/; los datos originales son de solo lectura."
