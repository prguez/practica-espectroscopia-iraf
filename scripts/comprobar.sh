#!/usr/bin/env bash
# Comprueba que IRAF, el paquete NOAO, PyRAF y DS9 están instalados y funcionan.
# Uso: bash scripts/comprobar.sh
set -u
ok=0; fallo=0
check() { if eval "$2" >/dev/null 2>&1; then echo "  OK    $1"; ok=$((ok+1)); else echo "  FALLO $1"; fallo=$((fallo+1)); fi; }

echo "Comprobando el entorno de la práctica..."
check "IRAF (irafcl o cl)"   "command -v irafcl || command -v cl"
check "xgterm"               "command -v xgterm"
check "DS9"                  "command -v ds9"
check "PyRAF (import)"       "python3 -c 'import pyraf'"
check "astropy"              "python3 -c 'import astropy'"

# Prueba no interactiva: cargar NOAO y listar tareas de longslit.
CL=$(command -v irafcl || command -v cl || true)
if [ -n "$CL" ]; then
    tmp=$(mktemp -d); cd "$tmp"
    printf 'noao\ntwodspec\nlongslit\n?\nlogout\n' > prueba.cl
    if "$CL" < prueba.cl 2>&1 | grep -qi "fitcoords"; then
        echo "  OK    IRAF carga noao.twodspec.longslit (fitcoords encontrado)"; ok=$((ok+1))
    else
        echo "  FALLO IRAF no cargó longslit"; fallo=$((fallo+1))
    fi
    cd - >/dev/null; rm -rf "$tmp"
fi

echo "Resultado: $ok correctos, $fallo fallos."
[ "$fallo" -eq 0 ]
