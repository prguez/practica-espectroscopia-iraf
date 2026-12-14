# Guía de la práctica: reducción de un espectro de rendija larga con IRAF

**Datos:** OSIRIS en el GTC, grisma R300B, noche del 15 al 16 de noviembre de 2020 (programa GTC50-20B).
**Objeto:** ASASSN-15cc. **Estrella estándar:** Feige 110.

Esta guía está pensada para que la sigas por tu cuenta, de principio a fin. Cada paso tiene cuatro partes:

- **Qué vamos a hacer y por qué**, en dos o tres frases.
- **Los comandos**, en recuadros grises: cópialos y pégalos en la ventana de IRAF.
- **Qué deberías ver**: si lo que ves no se parece, para y revisa antes de seguir.
- **Para pensar**: una pregunta corta. La respuesta está plegada debajo; intenta contestarla antes de abrirla.

Al final tienes un resumen de teclas y una lista de problemas frecuentes.

> **Consejo:** no corras. Lo importante no es llegar al espectro final, sino entender cada paso. Si un resultado no te cuadra, vuelve atrás: casi todo se puede rehacer.

---

## 0. Antes de empezar

### 0.1. Qué vamos a hacer

Un espectro «en crudo» no se puede usar tal cual: tiene un nivel electrónico de fondo, píxeles con distinta sensibilidad, cielo superpuesto, y no sabemos a qué longitud de onda corresponde cada píxel ni cuánto flujo representa cada cuenta. La reducción quita todo eso, paso a paso:

```
crudo → overscan y recorte → bias → flat → combinar → extraer (apall)
      → calibrar en λ (identify, dispcor) → calibrar en flujo (standard, sensfunc, calibrate)
```

### 0.2. Los datos

| Tipo | Cuántas | Para qué sirven |
|---|---|---|
| Bias | 11 | Nivel electrónico con tiempo de exposición cero |
| Flat de lámpara | 5 (3.2 s) | Sensibilidad de cada píxel |
| Arcos | 3: HgAr, Ne, Xe | Líneas de longitud de onda conocida |
| Objeto | 3 × 300 s | El espectro científico |
| Estándar | 1 × 12 s (Feige 110) | Estrella de flujo conocido para calibrar |

El detector de OSIRIS tiene dos CCD; **solo usaremos la CCD2**, que está en la **extensión [2]** de cada fichero FITS. En la carpeta también hay imágenes de adquisición (sin grisma); no las usaremos.

### 0.3. Cómo están orientadas las imágenes

- **Eje x (columnas):** la dirección **espacial**, a lo largo de la rendija.
- **Eje y (filas):** la dirección de **dispersión**: la longitud de onda **aumenta hacia arriba** (filas más altas = más rojo).

Por eso, en DS9 el espectro del objeto se ve como una **línea vertical**, y las líneas del cielo y de los arcos como **rayas horizontales**.

### 0.4. Cómo se trabaja con IRAF

- Escribe los comandos en la ventana **IRAF** (xgterm). Las gráficas salen en otra ventana de xgterm; las imágenes, en **DS9**.
- Las líneas que empiezan por `#` son comentarios: no hace falta copiarlas.
- Una línea que termina en `\` continúa en la siguiente: copia el bloque entero.
- Cada tarea tiene parámetros. Tres comandos útiles:
  - `lpar apall` — lista los parámetros de `apall`.
  - `epar apall` — los edita: muévete con las flechas, escribe el valor y pulsa Intro; sal con `:q`.
  - `unlearn apall` — devuelve todos los parámetros a sus valores por defecto.
- `help apall` muestra la ayuda de una tarea (`q` para salir).
- **Las ventanas gráficas se manejan con teclas, con el ratón encima de la gráfica.** `?` muestra la ayuda y `q` sale. Los comandos que empiezan por `:` se escriben con el ratón sobre la gráfica y aparecen abajo.

### 0.5. Prepara IRAF y tu carpeta de trabajo

Lanza IRAF desde el escritorio (clic derecho → Terminal) con `iraf-practica`. En la ventana de IRAF, entra en la carpeta de trabajo (`trabajo/`, ya creada en tu Codespace). **Todo lo que generes irá ahí**; los datos originales, en `datos/`, no se tocan nunca:

```
cd /workspaces/practica-espectroscopia-iraf/trabajo
copy ../lineas_osiris_r300b.dat .
```

Ajusta dos opciones: que las imágenes se guarden en formato FITS y que DS9 pueda mostrar imágenes de hasta 4096 × 4096 píxeles (si no, las verías cortadas):

```
set imtype   = "fits"
set stdimage = imt4096
```

Carga los paquetes y di dónde están los datos en crudo:

```
noao ; imred ; ccdred ; specred ; twodspec ; longslit
set raw = "/workspaces/practica-espectroscopia-iraf/datos/visible/GTC50-20B/OB0084/"
```

Si tus datos están en otra carpeta, cambia la ruta (debe terminar en `/`).

> **Si cierras IRAF** y lo vuelves a abrir, repite este apartado (salvo `copy`, que solo hace falta la primera vez): IRAF no recuerda la carpeta ni estas opciones entre sesiones.

---

## 1. Copiar la CCD2 con nombres cortos

**Qué y por qué.** Los ficheros originales tienen nombres largos y dos CCD. Copiamos solo la extensión [2] con nombres cortos y fáciles de recordar. Los originales no se tocan nunca.

```
imcopy raw$bias/0002761778-20201115-OSIRIS-OsirisBias.fits[2] bias01 verbose-
imcopy raw$bias/0002761779-20201115-OSIRIS-OsirisBias.fits[2] bias02 verbose-
imcopy raw$bias/0002761780-20201115-OSIRIS-OsirisBias.fits[2] bias03 verbose-
imcopy raw$bias/0002761781-20201115-OSIRIS-OsirisBias.fits[2] bias04 verbose-
imcopy raw$bias/0002761782-20201115-OSIRIS-OsirisBias.fits[2] bias05 verbose-
imcopy raw$bias/0002761783-20201115-OSIRIS-OsirisBias.fits[2] bias06 verbose-
imcopy raw$bias/0002761784-20201115-OSIRIS-OsirisBias.fits[2] bias07 verbose-
imcopy raw$bias/0002761785-20201115-OSIRIS-OsirisBias.fits[2] bias08 verbose-
imcopy raw$bias/0002761786-20201115-OSIRIS-OsirisBias.fits[2] bias09 verbose-
imcopy raw$bias/0002761787-20201115-OSIRIS-OsirisBias.fits[2] bias10 verbose-
imcopy raw$bias/0002761788-20201115-OSIRIS-OsirisBias.fits[2] bias11 verbose-
imcopy raw$flat/0002761706-20201115-OSIRIS-OsirisSpectralFlat.fits[2] flat01 verbose-
imcopy raw$flat/0002761707-20201115-OSIRIS-OsirisSpectralFlat.fits[2] flat02 verbose-
imcopy raw$flat/0002761708-20201115-OSIRIS-OsirisSpectralFlat.fits[2] flat03 verbose-
imcopy raw$flat/0002761709-20201115-OSIRIS-OsirisSpectralFlat.fits[2] flat04 verbose-
imcopy raw$flat/0002761710-20201115-OSIRIS-OsirisSpectralFlat.fits[2] flat05 verbose-
imcopy raw$arc/0002761703-20201115-OSIRIS-OsirisCalibrationLamp.fits[2] arc_HgAr verbose-
imcopy raw$arc/0002761704-20201115-OSIRIS-OsirisCalibrationLamp.fits[2] arc_Ne verbose-
imcopy raw$arc/0002761705-20201115-OSIRIS-OsirisCalibrationLamp.fits[2] arc_Xe verbose-
imcopy raw$object/0002761728-20201115-OSIRIS-OsirisLongSlitSpectroscopy.fits[2] obj1 verbose-
imcopy raw$object/0002761729-20201115-OSIRIS-OsirisLongSlitSpectroscopy.fits[2] obj2 verbose-
imcopy raw$object/0002761730-20201115-OSIRIS-OsirisLongSlitSpectroscopy.fits[2] obj3 verbose-
imcopy raw$stds/0002761583-20201115-OSIRIS-OsirisLongSlitSpectroscopy.fits[2] std1 verbose-
```

Comprueba que la cabecera de cada imagen tiene el objeto, el tiempo de exposición y la masa de aire (vienen de la cabecera principal del fichero):

```
hselect obj?,std1 $I,OBJECT,EXPTIME,AIRMASS yes
```

Y dile a IRAF que la dispersión va a lo largo de las filas (eje 2):

```
hedit bias*,flat*,arc_*,obj?,std1 DISPAXIS 2 add+ verify- show-
```

**Qué deberías ver.** Cuatro líneas, una por imagen: `obj1`, `obj2`, `obj3` con ASASSN-15cc, 300 s y masa de aire ~1.14; `std1` con Feige 110, 12 s y ~1.25. Si falta algún valor, avisa al profesorado.

---

## 2. Mirar los datos antes de tocarlos

**Qué y por qué.** El error más común es reducir sin haber mirado. Antes de nada, abre cada tipo de imagen en DS9.

```
display bias01 1
display flat01 1
display arc_Ne 1
display obj1 1
display std1 1
```

En DS9, ajusta el contraste con *Scale → zscale* y arrastrando con el botón derecho.

**Qué deberías ver.**
- **bias01:** casi uniforme. Una franja estrecha a la izquierda (columnas 1–25) es el **overscan**.
- **flat01:** iluminado desde la fila ~800 hacia arriba, muy brillante hacia la fila 1500, y una **mancha muy brillante abajo (filas ~150–190)**: es el **orden cero** del grisma. La rendija termina hacia la columna 965.
- **arc_Ne:** rayas horizontales (las líneas de emisión), casi todas en la mitad superior.
- **obj1:** una línea vertical débil en x ≈ 249 (**nuestro objeto**) y **otra más brillante en x ≈ 289**. Además, rayas horizontales: líneas del cielo. Algunos puntos sueltos muy brillantes: rayos cósmicos.
- **std1:** una línea vertical muy brillante en x ≈ 250.

> **Para pensar:** ¿por qué el objeto se ve como una línea vertical y no como un punto?
> <details><summary>Respuesta</summary>El grisma dispersa la luz a lo largo del eje y: cada fila es una longitud de onda distinta. El punto (la estrella) se convierte en una línea, una «copia» de la imagen de la rendija para cada λ.</details>

---

## 3. El bias y el overscan

**Qué y por qué.** El detector añade un nivel electrónico constante (*bias*) a todas las imágenes. Hay dos formas de medirlo: el **overscan** (columnas que no reciben luz, leídas en cada imagen) y las **imágenes de bias** (exposiciones de 0 s). Usaremos las dos.

```
imstat bias01[3:22,5:2051],bias01[26:950,801:2045] fields="image,mean,midpt,stddev"
```

**Qué deberías ver.** ~1062 ADU en el overscan y ~1068 en la zona de datos: el bias tiene unos 6 ADU más que el overscan. Ese pequeño resto es lo que corregirá el bias maestro.

Ahora mide el **ruido de lectura**: la diferencia de dos bias solo tiene ruido, y su dispersión es √2 veces la de una imagen.

```
imarith bias01 - bias02 dbias
imstat dbias[26:950,801:2045] fields="stddev"
imdelete dbias verify-
```

**Qué deberías ver.** Unos 7.4 ADU. Entonces el ruido de lectura es 7.4/√2 ≈ 5.2 ADU; con una ganancia de 0.95 e⁻/ADU (está en la cabecera, palabra `GAIN`), unos **5.0 e⁻**. Apunta los dos números: los usarás en `imcombine` y en `apall`.

Mira también si el overscan es plano a lo largo de las filas:

```
implot bias01
```

Con el ratón sobre la gráfica, escribe `:c 3 22` (promedia las columnas 3 a 22 y las dibuja en función de la fila). Debe salir una línea plana en ~1062. Sal con `q`.

> **Para pensar:** si el overscan es plano, ¿qué orden de polinomio usarías para ajustarlo?
> <details><summary>Respuesta</summary>Una constante (order = 1 en IRAF). Un orden mayor solo ajustaría ruido.</details>

---

## 4. ¿Están saturados los flats?

**Qué y por qué.** Un píxel saturado ya no responde a la luz: si lo usamos para corregir la sensibilidad, introducimos un error. Este detector satura en 65535 ADU (16 bits).

```
imstat flat* fields="image,min,max,midpt"
```

**Qué deberías ver.** `max = 65535` en los cinco flats: **hay saturación**. ¿Dónde?

```
imstat flat01[26:950,1:300] fields="image,max"
imstat flat01[26:950,801:2045] fields="image,max"
```

En las filas 1–300 el máximo es 65535; en las filas 801–2045, ~42000. La saturación está solo en el **orden cero** (filas ~150–190), que no forma parte del espectro. Verlo con tus ojos:

```
implot flat01
```

Escribe `:c 240 260`: verás un pico estrecho y plano por arriba (saturado) cerca de la fila 170, casi nada hasta la fila ~800 y luego la luz de la lámpara, con un máximo hacia la fila 1500. Escribe `:l 1300` para ver una fila: la rendija está iluminada hasta la columna ~965. Sal con `q`.

> **Para pensar:** ¿hay que tirar estos flats?
> <details><summary>Respuesta</summary>No. La zona saturada queda fuera de la región que vamos a usar; la recortaremos en el paso 6. Lo que importa es que no haya saturación en la zona útil.</details>

---

## 5. ¿Hasta dónde hay señal del objeto?

**Qué y por qué.** Antes de recortar la imagen hay que decidir qué filas tienen información útil.

```
implot obj1
```

Escribe `:c 245 253` (promedia las columnas del objeto).

**Qué deberías ver.**
- Por debajo de la fila ~800 no hay señal (λ < 3500 Å: la atmósfera y el instrumento apenas dejan pasar luz).
- El objeto aparece hacia la fila ~830 (≈ 3600 Å) y llega hasta el final.
- La última fila (2051) es defectuosa.

Escribe `:l 1300`: verás el objeto (x ≈ 249), la fuente vecina más brillante (x ≈ 289) y el nivel del cielo. Sal con `q`.

**La decisión.** Recortamos las columnas 26–950 (dentro de la rendija y sin overscan) y las filas 801–2045. La cabecera trae una sección de recorte (`TRIMSEC = [26:950,1:2000]`), pero **no la usaremos**: incluye el orden cero saturado y 800 filas sin luz.

---

## 6. Restar el overscan y recortar

**Qué y por qué.** `ccdproc` resta a cada fila el nivel del overscan y recorta la imagen. Lo hacemos con todas las imágenes a la vez.

```
ccdproc bias*,flat*,arc_*,obj?,std1 output="" ccdtype="" noproc- fixpix- \
   overscan+ trim+ zerocor- darkcor- flatcor- illumcor- fringecor- readcor- scancor- \
   biassec="[3:22,5:2051]" trimsec="[26:950,801:2045]" \
   function="chebyshev" order=1 niterate=3 low_reject=3. high_reject=3. interactive-
```

`output=""` significa que las imágenes se sobrescriben (por eso trabajamos con copias).

**Qué deberías ver.** Un mensaje por imagen. Comprueba el tamaño nuevo con `imhead obj1`: debe ser `[925,1245]`.

> **Importante:** a partir de aquí todas las coordenadas son las **recortadas**: x nueva = x − 25 e y nueva = y − 800. El objeto pasa de x ≈ 249 a **x ≈ 224**, y la vecina de 289 a **264**.

---

## 7. El bias maestro

**Qué y por qué.** Combinamos los 11 bias en uno (`Zero`) para reducir el ruido, y lo restamos del resto de imágenes. `reject="minmax"` descarta el valor más alto y el más bajo de cada píxel (por ejemplo, un rayo cósmico).

```
imcombine bias* Zero combine="average" reject="minmax" nlow=1 nhigh=1 scale="none"
imstat Zero fields="image,mean,stddev"
ccdproc flat*,arc_*,obj?,std1 ccdtype="" zerocor+ zero="Zero" overscan+ trim+
```

**Qué deberías ver.** `Zero` con media ~6 ADU: es el resto que quedaba tras el overscan. `ccdproc` no repite el overscan ni el recorte: lo anota en la cabecera y sabe que ya está hecho.

---

## 8. El flat: corregir la sensibilidad de cada píxel

**Qué y por qué.** El flat de lámpara contiene tres cosas mezcladas: el espectro de la lámpara (mucha luz en el rojo, poca en el azul), la respuesta del instrumento y las **diferencias de sensibilidad entre píxeles**. Solo queremos la última. `response` ajusta una curva suave a lo largo de la dispersión y divide: lo que queda (el flat normalizado, `nFlat`) vale ~1 con pequeñas variaciones de píxel a píxel.

```
imcombine flat* Flat combine="average" reject="avsigclip" scale="none"
response Flat Flat nFlat interactive+ function="spline3" order=10 \
   low_reject=3. high_reject=3. niterate=3 threshold=INDEF
```

Se abre una gráfica con el flat promediado en x frente a la fila, y la curva ajustada. **Empezamos a propósito con un orden bajo (10)** para que veas su efecto:

1. Pulsa `k`: verás el cociente datos/ajuste. Con order = 10 hay ondas de ~1.5 %: el ajuste no sigue bien la forma de la lámpara.
2. Escribe `:order 30` y pulsa `f` (reajustar). Pulsa `k` otra vez: el cociente queda plano, con variaciones de ~0.3 %.
3. Pulsa `h` para volver a la gráfica de datos y ajuste.
4. Pulsa `q` para aceptar.

Otras teclas útiles aquí: `d` borra el punto más cercano al cursor (`u` lo recupera); `s` y otra vez `s` define una región de ajuste entre dos puntos (`t` las borra).

Comprueba el resultado:

```
imstat nFlat fields="image,mean,stddev,min,max"
display nFlat 1
```

**Qué deberías ver.** Media ~1.00, pero una dispersión grande (~13 %) y unos pocos píxeles con valores cercanos a 0 (píxeles malos). Esa dispersión **no es ruido**: `response` solo corrige a lo largo de la dispersión, así que en `nFlat` queda la **iluminación de la lámpara a lo largo de la rendija**, que baja de ~1.13 a la izquierda a ~0.86 a la derecha. La variación de píxel a píxel se ve en una caja pequeña:

```
imstat nFlat[200:220,400:600] fields="image,mean,stddev"
```

Aquí la dispersión es de ~1.2 %: esa es la diferencia de sensibilidad entre píxeles que queremos corregir. En DS9, `nFlat` se ve como un degradado suave de izquierda a derecha con estructura fina encima. Si ves todavía el espectro de la lámpara (bandas más brillantes hacia el centro de la imagen), el orden era demasiado bajo.

Ahora divide el objeto y la estándar por el flat normalizado:

```
ccdproc obj?,std1 ccdtype="" flatcor+ flat="nFlat"
```

> **Para pensar:** ¿por qué no basta con un orden muy alto, por ejemplo 200?
> <details><summary>Respuesta</summary>Porque el ajuste empezaría a seguir también las variaciones de píxel a píxel, que son justo lo que queremos conservar en nFlat. El orden debe ser el mínimo que siga la forma suave de la lámpara.</details>

> **Nota:** en el azul (filas bajas) la lámpara da solo ~300 ADU por píxel. El flat normalizado es allí más ruidoso, y ese ruido pasa al espectro.

---

## 9. Combinar las tres exposiciones del objeto

**Qué y por qué.** Sumar exposiciones mejora la señal/ruido y permite **eliminar rayos cósmicos**: un rayo cae en un sitio distinto en cada exposición, y `reject="crreject"` lo detecta comparando con las otras. Para que funcione, el objeto tiene que estar en el mismo sitio en las tres.

Comprueba primero la posición:

```
implot obj1
```

Escribe `:l 500` y mira dónde está el pico del objeto (x ≈ 223–224). Repite con `obj2` y `obj3`. Si coinciden (aquí lo hacen, con menos de 0.3 px de diferencia), combina:

```
imcombine obj1,obj2,obj3 obj_comb combine="average" reject="crreject" \
   gain=0.95 rdnoise=4.98 scale="none"
display obj_comb 1
```

**Qué deberías ver.** En DS9, los rayos cósmicos de `obj1` han desaparecido en `obj_comb`. Compáralas con *Frame → New Frame* y `display obj1 2`.

---

## 10. Extraer el espectro del objeto (apall), a mano

**Qué y por qué.** `apall` convierte la imagen 2D en un espectro 1D. Para cada fila (cada λ):

1. Decide qué columnas pertenecen al objeto (la **apertura**).
2. Mide el cielo a ambos lados (las **ventanas de cielo**) y lo resta.
3. Suma el objeto, pesando cada píxel por su señal y su ruido (**extracción óptima**, Horne 1986).

Además, sigue la posición del objeto de fila en fila (la **traza**), porque no es exactamente vertical.

**Dos cosas que debes saber de estos datos:**
- El objeto está en **x ≈ 224** y su perfil tiene una anchura (FWHM) de ~8 px.
- Hay **otra fuente más brillante en x ≈ 264**. Si dejamos que `apall` busque el objeto solo (`find+`), elegirá esa. Por eso crearemos la apertura **a mano**.

Mira primero los parámetros:

```
epar apall
```

Recorre la lista con las flechas sin cambiar nada y sal con `:q`. Lanza la tarea:

```
apall obj_comb output="obj_ex" format="multispec" line=500 nsum=50 \
   interactive+ find- recenter+ resize- edit+ trace+ fittrace+ extract+ extras+ \
   lower=-10 upper=10 b_function="chebyshev" b_order=1 \
   b_sample="-40:-15,15:26" b_naverage=-3 b_niterate=3 b_low=3. b_high=3. \
   t_nsum=20 t_step=10 t_function="legendre" t_order=3 t_niterate=2 \
   background="fit" weights="variance" pfit="fit1d" clean+ \
   readnoise=4.98 gain=0.95 lsigma=4. usigma=4.
```

`apall` te hará varias preguntas en la ventana de texto (por ejemplo `Edit apertures for obj_comb?`). **Responde a todas pulsando Intro** (acepta el `yes` por defecto).

### 10.1. El editor de aperturas

Verás el **perfil espacial**: la suma de 50 filas alrededor de la fila 500 (≈ 6000 Å), frente a la columna. Hay dos picos: el de la izquierda (x ≈ 224) es el nuestro; el de la derecha (x ≈ 264), la vecina.

1. Pon el cursor sobre el pico de x ≈ 224 y pulsa **`n`**: aparece una apertura (un trazo horizontal con un número encima), de −10 a +10 px.
2. Si quieres ver mejor, pulsa `w` y luego `e` en dos esquinas alrededor del pico (zoom); `w` y `a` lo deshacen.
3. Los límites se pueden cambiar con el cursor (`l` el inferior, `u` el superior) o escribiendo `:lower -10` y `:upper 10`. Prueba a moverlos y vuelve a ±10.
4. Pulsa **`b`** para ver las **ventanas de cielo**. Abajo aparecen como segmentos; la línea ajustada es el nivel del cielo bajo el objeto.
   - Comprueba que **ninguna ventana toca la vecina** (x ≈ 264) ni las alas de nuestro objeto.
   - Para cambiarlas: `t` las borra todas; luego `s` y `s` en los dos extremos de cada ventana nueva (una a cada lado del objeto). `z` borra solo la más cercana al cursor. También puedes escribir `:sample -40:-15,15:26`.
   - Pulsa `f` para reajustar el cielo y `q` para volver.
5. Pulsa **`q`** para salir del editor.

> **Si te equivocas:** `d` borra la apertura más cercana al cursor; crea otra con `n`.

### 10.2. El ajuste de la traza

Ahora ves la posición x del objeto frente a la fila, y una curva ajustada (orden 3).

- En el azul (filas bajas) hay poca señal y algunos puntos se desvían: bórralos con `d` (con el cursor encima) y pulsa `f`.
- Prueba `:order 2` y `f`, y luego `:order 3` y `f`. Pulsa `k` para ver los residuos y `h` para volver.
- La traza se mueve unos 3 px de un extremo a otro.
- Pulsa `q` para aceptar.

### 10.3. Revisar el espectro

Al final aparece el espectro extraído. Pulsa `q`.

**Qué deberías ver.** Se ha creado `obj_ex.fits`. Con `extras+`, el fichero tiene cuatro «bandas»:

| Banda | Contenido |
|---|---|
| 1 | Espectro con extracción óptima |
| 2 | Espectro sin pesar (suma simple) |
| 3 | Cielo |
| 4 | Error (sigma) |

Míralas:

```
splot obj_ex[*,1,1]
```

Pulsa `)` para pasar a la banda siguiente y `(` para volver. Sal con `q`.

> **Para pensar:** compara las bandas 1 y 2. ¿Cuál tiene menos ruido? ¿Por qué?
> <details><summary>Respuesta</summary>La banda 1 (óptima): da menos peso a los píxeles de las alas, donde hay poca señal del objeto y casi todo es ruido del cielo.</details>

---

## 11. Extraer la estrella estándar

**Qué y por qué.** Igual que el objeto, pero aquí no hay vecinas: `find+` encuentra la estrella sola. Dos diferencias:
- La estándar se observó con una rendija más ancha (2.52″) y tiene **alas anchas** (luz dispersa) hasta ±45 px. Usamos una apertura amplia (±20 px) y el cielo lejos (de 50 a 70 px).
- Su traza se desplaza ~10 px de azul a rojo por la **refracción diferencial** de la atmósfera.

```
apall std1 output="std_ex" format="multispec" line=500 nsum=50 \
   interactive+ find+ recenter+ resize- edit+ trace+ fittrace+ extract+ extras+ \
   lower=-20 upper=20 b_function="chebyshev" b_order=1 \
   b_sample="-70:-50,50:70" b_naverage=-3 b_niterate=3 \
   t_nsum=20 t_step=10 t_function="legendre" t_order=3 \
   background="fit" weights="variance" clean+ readnoise=4.98 gain=0.95 nfind=1
```

En el editor, pulsa `b` y comprueba que las ventanas de cielo están lejos de las alas. En la traza verás la deriva de ~10 px.

---

## 12. Extraer el arco

**Qué y por qué.** Para calibrar en longitud de onda necesitamos el espectro de las lámparas **extraído exactamente igual que el objeto** (misma apertura y misma traza). Primero sumamos las tres lámparas para tener líneas en todo el rango.

```
imcombine arc_HgAr,arc_Ne,arc_Xe arc_all combine="sum" scale="none"
imstat arc_HgAr[190:260,*],arc_Ne[190:260,*],arc_Xe[190:260,*] fields="image,max"
```

**Qué deberías ver.** Máximos por debajo de ~38000 ADU: ninguna línea saturada cerca del objeto.

```
apall arc_all output="arc_obj" reference="obj_comb" interactive- find- recenter- \
   resize- edit- trace- fittrace- extract+ extras- background="none" weights="none"
```

`reference="obj_comb"` copia la apertura y la traza del objeto; no se resta cielo ni se pesa.

---

## 13. Calibrar en longitud de onda

**Qué y por qué.** Las líneas del arco tienen longitudes de onda conocidas (`lineas_osiris_r300b.dat`). Identificamos unas pocas a mano; IRAF ajusta una función λ(píxel), encuentra el resto y la afina.

```
identify arc_obj coordlist="lineas_osiris_r300b.dat" function="chebyshev" order=5 \
   fwidth=4.3 cradius=5. threshold=0. minsep=2. match=10. niterate=3 \
   low_reject=3. high_reject=3. units="Angstroms"
```

Verás el espectro del arco: picos (líneas) frente al píxel.

1. **Marca cuatro líneas** con `m`: pon el cursor sobre la línea, pulsa `m` y escribe su longitud de onda.

   | Píxel (aprox.) | λ (Å) | Lámpara |
   |---|---|---|
   | 182 | 4358.33 | Hg |
   | 399 | 5460.74 | Hg (la más intensa) |
   | 698 | 7032.41 | Ne |
   | 1031 | 8819.41 | Xe |

2. Pulsa **`f`** para ir al ajuste. Con 4 líneas, usa un orden bajo: `:order 2` y `f`. Pulsa `q` para volver al espectro.
3. Pulsa **`l`**: IRAF localiza el resto de líneas de la lista. Deberían aparecer unas 30 marcas.
4. Pulsa **`f`** de nuevo y prueba órdenes:
   - `:order 4` y `f`: rms ~1.3 Å, y los residuos forman una onda (falta orden).
   - `:order 5` y `f`: **rms ~0.4 Å**, residuos sin estructura. Este es el bueno.
   - `:order 6` y `f`: apenas mejora. No compensa añadir otro coeficiente.
   - `k` y `j` cambian la gráfica de residuos; `d` borra una línea mal identificada (`u` la recupera).
5. Pulsa `q` para volver, y `q` otra vez para salir. Responde `yes` a `Write feature data to the database?`.

> **Para pensar:** en IRAF, `order = 5` quiere decir un polinomio de grado 4. ¿Por qué hace falta tanto, si la dispersión es casi constante (~5 Å/px)?
> <details><summary>Respuesta</summary>Porque «casi» no basta: la dispersión pasa de 4.9 a 5.4 Å/px a lo largo del rango, y una recta se separa de la solución real hasta ~90 Å. Con un rango de longitudes de onda tan amplio, la solución es curva.</details>

Ahora asigna el arco al objeto y a la estándar, y aplica la solución. Lo hacemos **una sola vez** y con la misma rejilla para los dos (cada remuestreo degrada un poco el espectro):

```
refspec obj_ex,std_ex references="arc_obj" sort="" group="" confirm-
dispcor obj_ex,std_ex obj_w,std_w linearize+ w1=3600. w2=9900. dw=5.12 flux+
splot obj_w
```

**Comprobación.** En `splot`, pulsa `)` hasta la banda 3 (el cielo). Las líneas del cielo deben caer en su sitio: **[O I] 5577 Å** y el doblete del **Na D** (5890–5896 Å). Pon el cursor sobre la línea y mira la λ abajo. Si están a más de ~2 Å, algo ha ido mal en `identify`.

---

## 13-B. Opcional: calibración 2D con `fitcoords` y `transform`

**Qué y por qué.** Las líneas del arco no son rectas: la imagen de la rendija sale **curvada** sobre el detector. Mídelo tú mismo:

```
implot arc_HgAr
```

Escribe `:c 20 30` y busca el pico de Hg 5461 Å (fila ~399); anota su fila exacta poniendo el cursor encima. Repite con `:c 900 910`. La línea está ~3.5 filas más abajo en el borde derecho de la rendija que en el izquierdo. Sal con `q`.

En el paso 13 esto no importaba: el arco se extrajo con la misma apertura que el objeto, y en esa zona (columnas ~180–250) la línea solo se desplaza 0.1 px. Pero si quisieras extraer objetos repartidos por toda la rendija, un objeto extenso, o medir el cielo lejos del objeto, tendrías que corregir la curvatura. La vía 2D lo hace así:

1. Se identifican las líneas en una columna del arco 2D (`identify`).
2. Se siguen a lo largo de toda la rendija (`reidentify`).
3. Se ajusta una superficie λ(x, y) a todas esas posiciones (`fitcoords`).
4. Se remuestrean las imágenes a una rejilla en la que λ es constante a lo largo de cada fila (`transform`). Las líneas quedan rectas y horizontales, y la imagen ya está calibrada en λ.

> Haz esta sección **después** del paso 13 completo. Los resultados se llaman `obj_w2` y `std_w2`, así que no se mezclan con los del paso 13.

### 13-B.1. Identificar las líneas en una columna del arco 2D

```
identify arc_all section="column 224" nsum=10 coordlist="lineas_osiris_r300b.dat" \
   function="chebyshev" order=5 fwidth=4.3 cradius=5. threshold=0. minsep=2. \
   match=10. niterate=3 low_reject=3. high_reject=3. units="Angstroms"
```

Es lo mismo que en el paso 13, pero sobre la imagen 2D, promediando 10 columnas alrededor de la del objeto. Haz exactamente lo mismo: marca con `m` las 4 líneas (filas 182, 399, 698 y 1031), `f` con `:order 2`, `q`, `l`, `f` con `:order 5`, `q` y `q`. Responde `yes` a guardar.

### 13-B.2. Seguir las líneas a lo largo de la rendija

```
reidentify arc_all arc_all section="column 224" step=10 nsum=10 trace+ \
   shift=0. search=0. nlost=5 cradius=5. threshold=0. override+ refit+ \
   addfeatures- coordlist="lineas_osiris_r300b.dat" interactive- verbose+
```

`reidentify` parte de la columna 224 y repite la identificación cada 10 columnas hacia los dos lados. Con `trace+`, cada columna usa como punto de partida las posiciones de la anterior, así que sigue la curva aunque se desplace varias filas.

**Qué deberías ver.** Una línea de texto por columna, con el número de líneas encontradas (unas 30) y el rms del ajuste (~0.4 Å). Si en los bordes de la rendija el número de líneas baja mucho, no pasa nada: `nlost=5` deja continuar hasta perder 5 líneas.

### 13-B.3. Ajustar la superficie λ(x, y)

```
fitcoords arc_all fitname="arc_all" interactive+ combine- \
   function="chebyshev" xorder=2 yorder=5
```

`xorder` es el orden a lo largo de la rendija (columnas) y `yorder`, a lo largo de la dispersión (filas). **Empezamos a propósito con `xorder=2`**, una recta a lo largo de la rendija:

1. Se abre una gráfica de residuos. Con `x` y `y` eliges qué se dibuja en cada eje: la tarea te pide una letra (`x` columna, `y` fila, `z` λ, `r` residuo). Pon la **columna en el eje x y el residuo en el eje y**.
2. Con `xorder=2` verás que los residuos forman un arco: la recta no sigue la curvatura de la rendija.
3. Escribe `:xorder 3` y pulsa `f`: los residuos quedan planos, con un rms parecido al de `identify` (~0.4 Å).
4. `d` borra un punto malo (te pregunta si es un punto, una línea o una columna); `u` lo recupera.
5. Pulsa `q` y responde `yes` a guardar el ajuste.

> **Para pensar:** ¿por qué `xorder=3` y no `xorder=2`? Piensa en la forma de la curva que mediste con `implot`.
> <details><summary>Respuesta</summary>Porque la línea se curva como una parábola a lo largo de la rendija. En IRAF, order = 3 quiere decir un polinomio de grado 2: el mínimo que puede seguir una parábola. Con order = 2 (grado 1, una recta) queda un residuo sistemático en forma de arco.</details>

### 13-B.4. Rectificar las imágenes

`transform` remuestrea cada imagen a una rejilla común en λ (la misma que en el paso 13): de 3600 a 9900 Å, cada 5.12 Å. Este remuestreo **sustituye** a `dispcor`: también aquí se remuestrea una sola vez.

```
transform arc_all,obj_comb,std1 arc_t,obj_t,std_t fitnames="arc_all" \
   interptype="spline3" flux+ y1=3600. y2=9900. dy=5.12
display arc_t 1
```

**Qué deberías ver.** En DS9, las líneas de `arc_t` son **rectas y horizontales** de un borde a otro de la rendija. Compáralas con `arc_all` (`display arc_all 2`, en otro *frame*): ahí están ligeramente curvadas.

### 13-B.5. Extraer de las imágenes rectificadas

El objeto sigue en la columna 224 (`transform` no cambia el eje x) y los parámetros de `apall` son los mismos que en los pasos 10 y 11. La diferencia es que las imágenes ya están en longitud de onda, así que el espectro extraído no necesita `refspec` ni `dispcor`.

```
apall obj_t output="obj_w2" format="multispec" line=500 nsum=50 \
   interactive+ find- recenter+ resize- edit+ trace+ fittrace+ extract+ extras+ \
   lower=-10 upper=10 b_function="chebyshev" b_order=1 \
   b_sample="-40:-15,15:26" b_naverage=-3 b_niterate=3 b_low=3. b_high=3. \
   t_nsum=20 t_step=10 t_function="legendre" t_order=3 t_niterate=2 \
   background="fit" weights="variance" pfit="fit1d" clean+ \
   readnoise=4.98 gain=0.95 lsigma=4. usigma=4.
apall std_t output="std_w2" format="multispec" line=500 nsum=50 \
   interactive+ find+ recenter+ resize- edit+ trace+ fittrace+ extract+ extras+ \
   lower=-20 upper=20 b_function="chebyshev" b_order=1 \
   b_sample="-70:-50,50:70" b_naverage=-3 b_niterate=3 \
   t_nsum=20 t_step=10 t_function="legendre" t_order=3 \
   background="fit" weights="variance" clean+ readnoise=4.98 gain=0.95 nfind=1
splot obj_w2
```

En el editor de aperturas del objeto, crea la apertura a mano con `n` en x ≈ 224, como en el paso 10.

**Qué deberías ver.** Un espectro igual que `obj_w` del paso 13: las líneas del cielo (banda 3) en 5577 Å y en el Na D. Para calibrar en flujo estos espectros, en el paso 14 cambia `std_w` por `std_w2` y `obj_w` por `obj_w2` (y usa otros nombres de salida, por ejemplo `std2.dat`, `sens2` y `obj_fc2`).

> **Nota:** la extracción óptima supone que el ruido de cada píxel es independiente. Tras `transform` no lo es del todo (cada píxel nuevo mezcla varios originales), así que los errores de la banda 4 salen algo optimistas. Es el precio de rectificar antes de extraer.

---

## 14. Calibrar en flujo

**Qué y por qué.** Pasamos de «cuentas» a unidades físicas (erg s⁻¹ cm⁻² Å⁻¹). Comparamos la estándar observada con su flujo conocido: el cociente es la **sensibilidad** del instrumento en cada λ, que luego aplicamos al objeto. También se corrige la **extinción atmosférica**, que depende de la masa de aire.

**Dos avisos sobre estos datos:**
- Se observaron **sin filtro de bloqueo de órdenes**. La atmósfera deja pasar luz desde ~3200 Å, así que el segundo orden empieza a sumarse al primero hacia 6400 Å (2 × 3200 Å) y pesa cada vez más hacia el rojo. En una estrella muy caliente como Feige 110, con mucha luz azul, esto es importante: **la calibración solo es fiable por debajo de ~7000 Å**.
- IRAF no trae la curva de extinción del Roque de los Muchachos. Usamos la de Kitt Peak: como las masas de aire de la estándar (1.25) y del objeto (1.14) son parecidas, el error es pequeño.

Comprueba que IRAF tiene los datos de Feige 110:

```
dir onedstds$oke1990/
```

Debe aparecer `feige110.dat`. Si no, cambia `caldir` por `onedstds$spec50cal/` en los comandos siguientes.

```
standard std_w std.dat star_name="feige110" caldir="onedstds$oke1990/" \
   extinction="onedstds$kpnoextinct.dat" interact+ observatory="lapalma"
```

Verás el espectro de la estándar con las **bandas de calibración** (cajas). Si alguna cae sobre una banda de absorción de la atmósfera (O₂ a 6870 o 7600 Å), bórrala con `d`. Pulsa `q`.

```
sensfunc std.dat sens function="spline3" order=6 interactive+ \
   extinction="onedstds$kpnoextinct.dat" observatory="lapalma"
```

Verás la sensibilidad frente a λ. **Borra los puntos por encima de 7000 Å**: pulsa `d` sobre cada uno y elige `p` (punto). Prueba `:order 4` y `:order 8` (con `f` tras cada cambio) y quédate con el que siga la forma sin ondular. Pulsa `q`.

Aplica la calibración al objeto:

```
calibrate obj_w obj_fc sensitivity="sens" extinct+ flux+ \
   extinction="onedstds$kpnoextinct.dat" observatory="lapalma"
splot obj_fc
```

**Qué deberías ver.** El espectro de ASASSN-15cc en erg s⁻¹ cm⁻² Å⁻¹ entre 3600 y 9900 Å. Recuerda que **más allá de ~7000 Å no es fiable**.

> **Para pensar:** la estándar se observó con rendija de 2.52″ y el objeto con 1.23″, con seeing de ~2″. ¿Te fías de la escala absoluta del flujo? ¿Y de la forma del espectro?
> <details><summary>Respuesta</summary>La forma sí (dentro del rango fiable). La escala absoluta no: con la rendija estrecha se pierde una parte de la luz del objeto que no se pierde en la estándar, así que el flujo del objeto sale más bajo de lo real. Para corregirlo haría falta fotometría del objeto.</details>

---

## 15. Qué entregar

1. El espectro final `obj_fc.fits`.
2. Una figura del espectro (en `splot`, `:.snap eps` o una captura de pantalla).
3. Los valores que has medido: ruido de lectura, orden y rms de la calibración en λ, y orden de `sensfunc`.
4. Tus respuestas a las preguntas «Para pensar».

---

## Apéndice A. Resumen de teclas

| Dónde | Tecla | Qué hace |
|---|---|---|
| Cualquier gráfica | `?` | Ayuda |
| | `q` | Salir o aceptar |
| | `w` + `e` (dos esquinas) | Zoom; `w` + `a` lo deshace |
| | `:` | Comando (p. ej. `:order 5`) |
| `implot` | `:l N` / `:c N` | Dibuja la fila / la columna N |
| | `:c N1 N2` | Promedia las columnas N1 a N2 |
| Ajustes (`response`, traza, `identify` en `f`, `sensfunc`) | `f` | Reajustar |
| | `d` / `u` | Borrar / recuperar un punto |
| | `:order N` | Cambiar el orden |
| | `h` / `k` / `j` | Datos + ajuste / cociente o residuos |
| | `s` `s` / `t` | Definir una región / borrar las regiones |
| `apall`, aperturas | `n` / `d` | Nueva apertura / borrarla |
| | `l` / `u` | Límite inferior / superior |
| | `b` | Editor del cielo |
| `apall`, cielo | `s` `s` / `z` / `t` | Nueva ventana / borrar una / borrar todas |
| `identify` | `m` | Marcar una línea |
| | `l` | Localizar el resto |
| `fitcoords` | `x` / `y` | Elegir qué se dibuja en cada eje |
| | `:xorder N` / `:yorder N` | Orden a lo largo de la rendija / de la dispersión |
| `splot` | `)` / `(` | Banda siguiente / anterior |

## Apéndice B. Problemas frecuentes

| Problema | Qué hacer |
|---|---|
| `ERROR: Cannot open image` | Revisa el nombre y que estés en la carpeta `trabajo` (`pwd`, `dir *.fits`). |
| `ERROR: task not found` (p. ej. `apall`) | Carga los paquetes: `noao ; imred ; specred`. |
| La imagen se ve cortada en DS9 | `set stdimage = imt4096` y vuelve a hacer `display`. |
| La ventana gráfica no responde a las teclas | Pon el ratón **encima** de la gráfica antes de pulsar. |
| `apall` no pregunta nada o usa una apertura vieja | Las aperturas se guardan en `database/`. Borra la del objeto (`delete database/apobj_comb`) y repite. |
| Un parámetro tiene un valor raro de un intento anterior | `unlearn` + nombre de la tarea, y repite el comando completo. |
| Me he equivocado con `ccdproc` | Borra la imagen (`imdelete obj1`) y vuelve a copiarla del original (paso 1). |
| `identify` no encuentra líneas con `l` | Comprueba que las 4 líneas marcadas a mano son correctas: `f` y mira los residuos. |
