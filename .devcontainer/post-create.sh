#!/usr/bin/env bash
# Se ejecuta una vez, al crear el Codespace: prepara login.cl en la carpeta
# de trabajo con los ajustes de la práctica.
set -uo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

if [ ! -f login.cl ] && command -v mkiraf >/dev/null 2>&1; then
    # mkiraf pregunta el tipo de terminal: respondemos xgterm.
    printf 'xgterm\n' | mkiraf >/dev/null 2>&1 || true
fi

AJUSTES='# --- PRACTICA-ESPECTROSCOPIA: ajustes de la practica ---
set imtype = "fits"
set stdimage = "imt4096"
noao
imred
ccdred
specred
onedspec
twodspec
longslit
apextract
# --- fin de ajustes ---'

if [ -f login.cl ]; then
    if ! grep -q "PRACTICA-ESPECTROSCOPIA" login.cl; then
        # Insertar los ajustes justo antes de la línea 'keep' (o al final).
        awk -v a="$AJUSTES" '
            /^keep/ && !hecho { print a; hecho=1 }
            { print }
            END { if (!hecho) print a }
        ' login.cl > login.cl.tmp && mv login.cl.tmp login.cl
    fi
    echo "login.cl preparado en $REPO"
else
    echo "AVISO: no se creó login.cl. IRAF 2.18 arranca igualmente;"
    echo "       carga los paquetes a mano: noao, imred, specred, twodspec, longslit."
fi

mkdir -p resultados
echo "Entorno listo."
