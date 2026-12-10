# Entorno para la práctica de espectroscopía de rendija con IRAF/PyRAF.
# Debian 13 (trixie) trae IRAF 2.18 en sus repositorios oficiales.
FROM mcr.microsoft.com/devcontainers/base:trixie

ENV DEBIAN_FRONTEND=noninteractive

# Paquetes imprescindibles: IRAF, paquete NOAO (onedspec, twodspec, imred...),
# terminal gráfica xgterm, visor DS9 y PyRAF.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        iraf iraf-noao xgterm saods9 python3-pyraf \
        python3-astropy python3-numpy python3-matplotlib python3-scipy \
        xterm x11-utils fonts-dejavu-core \
 && rm -rf /var/lib/apt/lists/*

# Paquetes extra de IRAF que pueden no existir en todas las versiones:
# si alguno falta, la imagen se construye igualmente.
RUN apt-get update \
 && for p in iraf-fitsutil iraf-mscred iraf-rvsao; do \
        apt-get install -y --no-install-recommends "$p" || echo "AVISO: $p no disponible"; \
    done \
 && rm -rf /var/lib/apt/lists/*

COPY iraf-practica /usr/local/bin/iraf-practica
COPY pyraf-practica /usr/local/bin/pyraf-practica
RUN chmod +x /usr/local/bin/iraf-practica /usr/local/bin/pyraf-practica
