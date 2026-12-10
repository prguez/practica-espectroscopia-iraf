# Práctica de espectroscopía de rendija con IRAF

Entorno listo para usar en el navegador con **GitHub Codespaces**: IRAF 2.18 (con el paquete NOAO), PyRAF, xgterm y DS9 en un escritorio Linux. No hay que instalar nada en el portátil: funciona igual en Windows, macOS o Linux, porque todo corre en un servidor de GitHub y se usa desde el navegador (Chrome, Edge, Firefox o Safari). Solo hace falta conexión a internet y una cuenta gratuita de GitHub.

Pablo Rodríguez Gil · Manuel A. Pérez Torres — IAC/ULL

---

## Para el alumnado

### Antes de la clase (5 minutos)

1. Crea una cuenta gratuita en [github.com](https://github.com) si no la tienes. Con la cuenta gratuita tienes 120 horas-núcleo al mes, unas 60 horas de uso de este entorno: sobra para la práctica.
2. Abre el enlace del repositorio que os daremos.
3. Pulsa el botón verde **Code → Codespaces → Create codespace on main**.
4. La primera vez tarda unos minutos en construirse. Cuando termine, verás un editor (VS Code) en el navegador.

### Abrir IRAF

1. Abajo, en la pestaña **PORTS**, busca el puerto **6080 "Escritorio (IRAF)"** y pulsa el icono del globo 🌐. Se abrirá una pestaña nueva.
2. Pulsa **Connect**: verás un escritorio Linux.
3. Clic derecho en el escritorio → **Terminal** y escribe:

   ```
   iraf-practica
   ```

   Se abren DS9 y una ventana xgterm con IRAF, ya en la carpeta de la práctica y con `noao`, `imred`, `specred`, `twodspec`, `longslit` y `apextract` cargados.

   Si prefieres PyRAF: `pyraf-practica`.

### Dónde está cada cosa

| Carpeta | Contenido |
|---|---|
| `datos/visible/` | Datos de OSIRIS+ (GTC) para la parte visible |
| `resultados/` | Guarda aquí tus espectros reducidos |

Para descargar un resultado a tu ordenador: en el editor, clic derecho sobre el fichero → **Download**.

### Al terminar

- **Detén el Codespace** (menú ☰ → *Codespaces: Stop Current Codespace*, o en [github.com/codespaces](https://github.com/codespaces)). Si no, se para solo tras 30 minutos de inactividad, pero gasta horas mientras tanto.
- Tus ficheros se conservan mientras no borres el Codespace. Al acabar el curso, descarga lo que quieras guardar y bórralo.

---

## Para el profesorado

### Puesta en marcha (una vez)

1. Crea un repositorio nuevo en GitHub (público o privado) y sube el contenido de esta carpeta.
2. En **Settings → General**, marca **Template repository** si quieres que cada alumno pueda crear su propia copia; si no, basta con que abran un Codespace sobre el repositorio (lo hacen desde su cuenta y con su cuota).
3. Copia los datos en `datos/visible/`. GitHub no admite ficheros de más de 100 MB; para FITS grandes activa Git LFS (ver `.gitattributes`) o comprímelos.
4. **Comprueba el entorno antes de la clase:** pestaña **Actions → Comprobar entorno → Run workflow**. Construye exactamente el mismo contenedor que verán los alumnos y ejecuta `scripts/comprobar.sh`. Debe acabar en verde.
5. Abre tú mismo un Codespace y prueba una tarea interactiva (`identify` sobre un arco, `apall` en modo interactivo) con DS9 abierto.

### Opcional: prebuilds

Para que el Codespace arranque en segundos en vez de minutos, activa un *prebuild* en **Settings → Codespaces → Set up prebuild**. Ojo: el almacenamiento de los prebuilds se cobra a la cuenta propietaria del repositorio.

### Qué contiene

- `.devcontainer/Dockerfile`: Debian 13 con `iraf`, `iraf-noao`, `xgterm`, `saods9`, `python3-pyraf` y astropy.
- `.devcontainer/devcontainer.json`: escritorio en el navegador (noVNC, puerto 6080, sin contraseña: el puerto es privado de cada usuario), máquina de 2 núcleos.
- `.devcontainer/post-create.sh`: crea `login.cl` con `mkiraf` y añade los paquetes de la práctica.
- `scripts/comprobar.sh`: comprueba IRAF, NOAO, PyRAF y DS9.

### Problemas frecuentes

- **El puerto 6080 no aparece:** espera a que termine la creación (mensaje "Entorno listo." en el terminal) o añádelo a mano en PORTS → *Forward a Port* → 6080.
- **DS9 no recibe `display`:** cierra y vuelve a abrir DS9 antes que IRAF (`iraf-practica` ya lo hace en ese orden).
- **El escritorio va lento:** en la página de noVNC, ajustes → *Scaling mode: Remote resizing* y calidad más baja.
