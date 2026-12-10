#!/usr/bin/env bash
# Comprueba que IRAF, el paquete NOAO, PyRAF y DS9 están instalados y funcionan.
# Uso: bash scripts/comprobar.sh
set -u
ok=0; fallo=0
check() { if eval "$2" >/dev/null 2>&1; then echo "  OK    $1"; ok=$((ok+1)); else echo "  FALLO $1"; fallo=$((fallo+1)); fi; }

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

echo "Comprobando el entorno de la práctica..."
check "IRAF (irafcl o cl)"   "command -v irafcl || command -v cl"
check "xgterm"               "command -v xgterm"
check "DS9"                  "command -v ds9"
check "PyRAF (import)"       "python3 -c 'import pyraf'"
check "astropy"              "python3 -c 'import astropy'"

# Ficheros del paquete NOAO instalados (tareas de longslit y apextract).
check "NOAO: longslit/fitcoords instalado" \
      "find / -path /proc -prune -o -name 'fitcoords.par' -print 2>/dev/null | grep -q twodspec"
check "NOAO: apextract/apall instalado" \
      "find / -path /proc -prune -o -name 'apall.par' -print 2>/dev/null | grep -q ."

# Prueba real: PyRAF carga noao.twodspec.longslit y encuentra fitcoords.
salida=$(cd "$REPO" && python3 - <<'PY' 2>&1
from pyraf import iraf
iraf.noao(_doprint=0); iraf.twodspec(_doprint=0); iraf.longslit(_doprint=0)
iraf.onedspec(_doprint=0); iraf.apextract(_doprint=0)
print("TAREAS:", iraf.fitcoords.getName(), iraf.identify.getName(), iraf.apall.getName())
PY
)
if echo "$salida" | grep -q "TAREAS: fitcoords identify apall"; then
    echo "  OK    PyRAF carga longslit, onedspec y apextract"; ok=$((ok+1))
else
    echo "  FALLO PyRAF no cargó los paquetes. Salida:"; echo "$salida" | tail -n 25 | sed 's/^/        /'
    fallo=$((fallo+1))
fi

# Prueba con el CL de IRAF (sin terminal interactiva puede no funcionar:
# solo informa, no cuenta como fallo).
CL=$(command -v irafcl || command -v cl || true)
if [ -n "$CL" ]; then
    salida_cl=$(printf 'noao\ntwodspec\nlongslit\nlpar fitcoords\nlogout\n' | timeout 60 "$CL" 2>&1)
    if echo "$salida_cl" | grep -qi "fitcoords\|database"; then
        echo "  OK    CL de IRAF carga longslit"
    else
        echo "  AVISO CL de IRAF sin terminal: no se pudo comprobar. Salida:"
        echo "$salida_cl" | tail -n 15 | sed 's/^/        /'
    fi
fi

echo "Resultado: $ok correctos, $fallo fallos."
[ "$fallo" -eq 0 ]
