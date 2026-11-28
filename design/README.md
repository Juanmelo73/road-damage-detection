# Diseño de la app · Road Damage Detection

Guía visual de la app Flutter (`app/`) de la demo. La app tiene una sola pantalla, en español. Su título es
**Road Damage Detection** (el nombre del proyecto) y lleva el subtítulo «Detección de daños en vías».

Contenido de esta carpeta:

| Archivo | Qué es |
|---|---|
| `README.md` | Este documento: concepto, paleta, tipografía, componentes, accesibilidad y cómo aplicarlo. |
| `theme.dart` | Referencia en Dart (no la compila la app). Incluye `ThemeData`, colores, espaciado y widgets de ejemplo. Pasa `flutter analyze` con Flutter 3.50.1 y `package:material_ui`. |
| `mockups/*.svg` | Mockups de 360×740 dp (Pixel 3a): `a_inicial`, `a2_selector_abierto`, `b_cargando`, `c_resultado_bache_severo`, `d_resultado_buen_estado`, `e_error_sin_api`. |
| `mockups/index.html` | Página autocontenida que muestra todos los mockups, la paleta y el icono (se abre directamente en Chrome). |
| `icon/app_icon.svg` | Icono completo (fondo azul con esquinas redondeadas). |
| `icon/app_icon_foreground.svg`, `icon/app_icon_background.svg`, `icon/app_icon_monochrome.svg` | Capas del icono adaptativo de Android y la variante monocromática (iconos temáticos de Android 13 y posteriores). |

---

## 1. Concepto

**«Señalización vial»**: la interfaz usa el código de color que todo el mundo ya asocia a las vías.

- **Azul informativo** (como las señales de información) para la interfaz: barra superior, botón principal y foco.
  Es neutro respecto al diagnóstico y no compite con los colores de resultado.
- **Verde, ámbar y rojo** se reservan **solo** para el diagnóstico: buen estado, bache leve y bache severo.
  Ningún otro elemento usa estos colores, así el resultado se entiende de un vistazo.
- **Naranja** (como las señales de obra) para el aviso «Modo prueba»: es temporal y no es real.
- **Asfalto** (gris casi negro) como marco de la imagen anotada. La API dibuja las cajas y máscaras en amarillo puro
  (`yellow`, #FFFF00) para leve y en rojo puro (`red`, #FF0000) para severo. Sobre fondo oscuro estos colores
  resaltan, y las bandas a los lados de la foto (`BoxFit.contain`) parecen intencionales.
- Flujo en dos pasos rotulados («PASO 1 · ELIGE EL MODELO», «PASO 2 · ANALIZA UNA FOTO»). Los resultados quedan
  debajo, en una sola columna que se desplaza.

La interfaz es sobria y profesional, con Material 3, y se construye solo con widgets estándar de Flutter, sin
paquetes nuevos.

---

## 2. Paleta (tema claro)

### Interfaz (ColorScheme)

| Token (`AppColors` / `ColorScheme`) | Hex | Uso |
|---|---|---|
| `azulVial` / `primary` | `#1F4E79` | AppBar, botón «Cámara», foco del campo, spinner |
| `onPrimary` | `#FFFFFF` | Texto e iconos sobre el azul |
| `azulVialClaro` / `primaryContainer` | `#D3E3F3` | Ítem seleccionado del menú, círculo del estado vacío, subtítulo del AppBar |
| `azulVialOscuro` / `onPrimaryContainer` | `#0B2540` | Texto sobre `primaryContainer` |
| `grisSenal` / `secondary` | `#4A6072` | Secundario (casi no se usa) |
| `grisSenalClaro` / `secondaryContainer` | `#DCE3EA` | Botón «Galería» (tonal) |
| `grisSenalOscuro` / `onSecondaryContainer` | `#1C2A36` | Texto del botón «Galería» |
| `fondo` / `surface` | `#F5F6F8` | Fondo de la pantalla |
| `tarjeta` / `surfaceContainerLowest` | `#FFFFFF` | Tarjetas, campo de modelo y menú |
| `surfaceContainer` | `#EEF1F4` | Fondo del estado vacío |
| `texto` / `onSurface` | `#1A1F25` | Texto principal |
| `textoSecundario` / `onSurfaceVariant` | `#4A5560` | Rótulos, metadatos y ayudas |
| `borde` / `outline` | `#76818C` | Borde del campo de modelo |
| `bordeSuave` / `outlineVariant` | `#D5DBE1` | Borde de tarjetas y divisores |
| `error` | `#B3261E` | Borde e icono de error, botón «Reintentar» |
| `errorClaro` / `errorContainer` | `#F9DEDC` | Fondo de la tarjeta de error |
| `errorOscuro` / `onErrorContainer` | `#410E0B` | Texto de error |
| `asfalto` | `#1E252C` | Marco de la imagen anotada |
| `textoSobreAsfalto` | `#C9D1D9` | Leyenda del marco |
| `pruebaFondo` / `tertiaryContainer` | `#FFE6CC` | Fondo del aviso «Modo prueba» |
| `pruebaTexto` / `onTertiaryContainer` | `#5A2800` | Texto del aviso |
| `pruebaAcento` / `tertiary` | `#C25400` | Borde e icono del aviso |

`surfaceTint` es transparente para que las superficies elevadas no se tiñan de azul.

### Diagnóstico (`estilosDiagnostico`)

| Clave de la API | Texto | Icono | Fondo de la tarjeta | Texto | Acento (círculo, barra) | Icono sobre el acento |
|---|---|---|---|---|---|---|
| `buena` | Calle en buen estado | `Icons.check_circle_rounded` | `#E2F3E7` | `#0D4A22` | `#1E7D3A` | `#FFFFFF` |
| `bache_leve` | Bache leve | `Icons.warning_amber_rounded` | `#FFF2C6` | `#4D3800` | `#F2B400` | `#4D3800` |
| `bache_severo` | Bache severo | `Icons.dangerous_rounded` | `#FDE2DF` | `#6A110C` | `#C62828` | `#FFFFFF` |
| (otra) | Sin diagnóstico | `Icons.help_outline_rounded` | `#EEF1F4` | `#1A1F25` | `#76818C` | `#FFFFFF` |

El mismo estilo sirve para cada detección de la lista: `bache_leve` y `bache_severo`.

### Colores fijos de la API (no se cambian)

| Uso | Hex |
|---|---|
| Caja y máscara de bache leve (`"yellow"` de torchvision/PIL) | `#FFFF00` |
| Caja y máscara de bache severo (`"red"`) | `#FF0000` |

En la app estos dos colores solo aparecen en la leyenda del marco de imagen (`AppColors.overlayLeve` y
`AppColors.overlaySevero`).

**Tema oscuro:** no se incluye para mantener la demo simple (se presenta en tema claro). Si se quisiera,
bastaría un segundo `ColorScheme` con `brightness: Brightness.dark`. Los colores de diagnóstico y el marco de
asfalto ya funcionan sobre fondos oscuros.

---

## 3. Tipografía

Fuente por defecto de Material 3: **Roboto** en Android. No se agregan paquetes como `google_fonts`. Escala usada,
que es la M3 por defecto con pesos ajustados en `textTheme`:

| Estilo | Tamaño / peso | Uso |
|---|---|---|
| `titleLarge` (20 en el AppBar) | 20 / w600 | «Road Damage Detection» |
| `bodySmall` | 12 / w400, color `#D3E3F3` | Subtítulo «Detección de daños en vías» |
| `headlineSmall` | 24 / w700, espaciado −0.2 | Nombre del diagnóstico («Bache severo») |
| `titleMedium` | 16 / w600 | Títulos de tarjeta («Analizando con YOLO…», «Sin conexión con la API»), porcentaje de confianza |
| `titleSmall` | 14 / w500–w700 | Nombre de la clase en la lista, «Modo prueba» |
| `bodyMedium` | 14 / w400 | Textos de ayuda y mensajes |
| `bodySmall` | 12 / w400 | Metadatos («YOLO · 3 detecciones · 412 ms»), leyenda |
| `labelLarge` (botones) | 16 / w600 | «Cámara», «Galería», «Reintentar» |
| `labelSmall` | 11 / w600, espaciado 1.0, MAYÚSCULAS | Rótulos «PASO 1 · …», «DIAGNÓSTICO», «DETECCIONES · 3» |

Las cifras (ms, %) usan `FontFeature.tabularFigures()` para que no «bailen».

*Opcional, más adelante:* si se quiere una fuente propia (por ejemplo Inter o Roboto Flex, ambas con licencia OFL),
se pueden empaquetar los `.ttf` en `app/assets/fonts/` y declararlos en `pubspec.yaml` (`flutter: fonts:`).
No hace falta para la demo.

---

## 4. Espaciado, radios y elevación

- **Rejilla de 4 dp** (`Espacio`): `xs 4 · s 8 · m 12 · l 16 · xl 24 · xxl 32`.
  - Margen lateral de la pantalla: 16. Separación entre secciones: 24. Dentro de las tarjetas: 16.
  - Rótulo de sección a control: 8. Entre los dos botones: 12. Entre tarjetas de resultado: 12.
- **Radios** (`Redondeo`; no se llama `Radio` porque chocaría con el widget de Material):
  `s 8` (cuadrito del icono de detección) · `m 12` (botones y campo de modelo) · `l 16` (tarjetas y marco de imagen).
- **Elevación:** diseño plano. Las tarjetas tienen elevación 0 con borde de 1 dp. Solo el menú desplegable tiene
  sombra (la que trae Material por defecto). El AppBar tiene `scrolledUnderElevation: 2` para separarse del
  contenido al desplazarse.

---

## 5. Componentes

Todas las medidas están en dp. Los widgets de referencia están en `theme.dart`, sección 4.

### AppBar
- Fondo `#1F4E79`, sin elevación. Título de dos líneas (`TituloApp`): «Road Damage Detection» (20/w600, blanco)
  y debajo «Detección de daños en vías» (12, `#D3E3F3`). Alineado a la izquierda, alto estándar de 64.

### Selector de modelo (PASO 1)
- `DropdownButtonFormField`, relleno blanco, `OutlineInputBorder` con radio 12 y borde `#76818C` (2 dp `#1F4E79`
  con foco). `labelText: 'Modelo'` y `prefixIcon: Icon(Icons.memory_rounded)`. Alto de unos 56.
- Ítems: nombre del modelo en 16. Si no tiene pesos, se agrega « (sin entrenar)» en 14 y `#4A5560`
  (`Text.rich`), para que se note sin parecer error. Ver `a2_selector_abierto.svg`.
- **Sin modelos** (API caída): en vez de ocultarse, se muestra deshabilitado con el texto
  «Sin modelos disponibles», para que la pantalla no salte. Ver `e_error_sin_api.svg`.

### Botones Cámara / Galería (PASO 2)
- Fila de dos `Expanded` con 12 entre ellos. Alto 52 y radio 12, texto 16/w600.
- «Cámara»: `FilledButton.icon` (azul `#1F4E79`, texto blanco) con `Icons.photo_camera_rounded`.
- «Galería»: `FilledButton.tonalIcon` (`#DCE3EA`, texto `#1C2A36`) con `Icons.photo_library_rounded`.
- Deshabilitados (cargando o sin modelos): estilo M3 por defecto, gris.

### Estado vacío (inicial)
- Contenedor `#EEF1F4` con borde `#D5DBE1` y radio 16. Círculo de 64 `#D3E3F3` con `Icons.add_road` azul, título
  «Analiza una vía» y el texto «Toma una foto o elige una de la galería. El modelo marcará los baches en amarillo
  (leve) o rojo (severo).». Debajo, en 12 y `#4A5560`, una nota: los modelos sin pesos aparecen como
  «(sin entrenar)». Widget: `EstadoVacio`.

### Cargando
- Reemplaza el área de resultados: tarjeta blanca con `CircularProgressIndicator` de 48 (trazo 4, azul), el título
  «Analizando con {modelo}…» y el texto «Esto puede tardar unos segundos.». El selector y los botones quedan
  deshabilitados. Widget: `TarjetaCargando`.

### Aviso «Modo prueba»
- Se muestra encima del diagnóstico cuando `pesos_entrenados == false`. Fondo `#FFE6CC`, borde 1 dp `#C25400` y
  radio 16. Icono `Icons.construction_rounded` en `#C25400`, título «Modo prueba» en negrita y el texto «Este
  modelo no tiene pesos entrenados. El resultado no es real.» en `#5A2800`. Widget: `TarjetaModoPrueba`.

### Tarjeta de diagnóstico
- Fondo y borde del color del diagnóstico. Radio 16 y padding 16.
- A la izquierda, un círculo de 56 en el color de acento con el icono del diagnóstico (32).
- A la derecha: el rótulo «DIAGNÓSTICO» (labelSmall), el nombre en `headlineSmall` 24/w700 y los metadatos
  «{modelo} · {N} detecciones · {X} ms» en `bodySmall` («1 detección» en singular). Widget: `TarjetaDiagnostico`.

### Imagen anotada
- Marco `#1E252C` con radio 16. Imagen con `BoxFit.contain`, alto entre 160 y 420.
- Pie de 34 con la leyenda: un cuadrito con borde `#FFFF00` y «Leve», otro con borde `#FF0000` y «Severo», y a la
  derecha «Imagen anotada». Texto `#C9D1D9` de 12. Widget: `MarcoImagen`.

### Lista de detecciones
- Rótulo «DETECCIONES · N». Una tarjeta blanca con radio 16 y filas separadas por `Divider`.
- Cada fila (`ListTile`, unos 72 de alto): cuadrito de 40 con radio 8 en el color de acento de la clase y su icono;
  el nombre de la clase (titleSmall); debajo, una barra `LinearProgressIndicator` (alto 6) con el valor de
  confianza; a la derecha, «87 %» en titleMedium con cifras tabulares. Widget: `FilaDeteccion`.
- **Sin detecciones:** una fila con un check verde y «No se detectaron baches.».

### Error
- Tarjeta `#F9DEDC` con borde `#B3261E` y radio 16. Icono `Icons.cloud_off_rounded` y un título en titleMedium:
  - API caída: «Sin conexión con la API».
  - Falla al analizar: «No se pudo analizar la foto».
- Mensaje en `#410E0B`. El detalle técnico de la excepción puede ir en una línea aparte, más pequeña.
- Botón «Reintentar» (`FilledButton.icon` rojo `#B3261E`, texto blanco, `Icons.refresh_rounded`) cuando aplique.
  Widget: `TarjetaError`.

### Orden en la columna (ListView, padding 16)
1. Rótulo del PASO 1 y selector.
2. 24 de espacio; rótulo del PASO 2 y botones.
3. 24 de espacio; uno de estos estados:
   - Cargando.
   - Error.
   - Resultado: aviso de modo prueba (si aplica), 12, diagnóstico, 12, imagen, 24, rótulo y lista.
   - Estado vacío.

---

## 6. Accesibilidad

Contraste WCAG 2.x calculado con la fórmula de luminancia relativa. El mínimo para texto normal es 4.5:1
(AA) y para iconos y bordes de controles es 3:1.

| Par (texto / fondo) | Ratio | Resultado |
|---|---|---|
| Blanco / `#1F4E79` (AppBar, botón Cámara) | **8.66** | AAA |
| `#D3E3F3` / `#1F4E79` (subtítulo del AppBar) | **6.62** | AA |
| `#1A1F25` / `#F5F6F8` (texto sobre fondo) | **15.33** | AAA |
| `#1A1F25` / `#FFFFFF` (texto en tarjeta) | **16.58** | AAA |
| `#4A5560` / `#F5F6F8` (texto secundario) | **7.04** | AAA |
| `#4A5560` / `#FFFFFF` | **7.61** | AAA |
| `#1C2A36` / `#DCE3EA` (botón Galería) | **11.31** | AAA |
| `#0B2540` / `#D3E3F3` (ítem seleccionado) | **11.86** | AAA |
| `#76818C` / `#FFFFFF` (borde del campo, no texto) | **3.97** | ≥ 3:1 ✔ |
| `#0D4A22` / `#E2F3E7` (buena) | **9.02** | AAA |
| Blanco / `#1E7D3A` (icono buena) | **5.19** | ✔ |
| `#4D3800` / `#FFF2C6` (leve) | **9.98** | AAA |
| `#4D3800` / `#F2B400` (icono leve) | **6.01** | ✔ |
| `#6A110C` / `#FDE2DF` (severo) | **10.08** | AAA |
| Blanco / `#C62828` (icono severo) | **5.62** | ✔ |
| `#5A2800` / `#FFE6CC` (modo prueba) | **10.03** | AAA |
| `#C25400` / `#FFE6CC` (icono modo prueba) | **3.82** | ≥ 3:1 ✔ |
| `#410E0B` / `#F9DEDC` (error) | **12.77** | AAA |
| `#B3261E` / `#F9DEDC` (icono de error) | **5.14** | ✔ |
| Blanco / `#B3261E` (botón Reintentar) | **6.54** | AA |
| `#C9D1D9` / `#1E252C` (leyenda del marco) | **10.03** | AAA |
| `#FFFF00` / `#1E252C` (caja leve sobre marco) | **14.42** | ✔ |
| `#FF0000` / `#1E252C` (caja severa sobre marco) | **3.87** | ≥ 3:1 ✔ |

Otras consideraciones:

- **El color nunca va solo.** Cada diagnóstico tiene texto («Bache severo») e icono propio (check, triángulo,
  octágono), así que se distingue aunque la persona no vea bien los colores.
- El acento ámbar `#F2B400` contra blanco da 1.86:1. Es decorativo: el significado lo dan el texto y el icono
  oscuro que lleva encima (6.01:1). Lo mismo pasa con las barras de confianza, cuyo valor también aparece como
  texto («87 %»).
- **Áreas táctiles ≥ 48 dp:** los botones miden 52 de alto, el selector unos 56, «Reintentar» 52 y los ítems del
  menú 48.
- **Texto escalable:** no hay alturas fijas en tarjetas con texto. Si el tamaño de letra del sistema sube, los
  textos largos se ajustan dentro de `Expanded` y el pie del marco recorta con `ellipsis`.
- **Lectores de pantalla:** los widgets estándar ya exponen su semántica. Se sugiere `Image.memory(...,
  semanticLabel: 'Imagen anotada con N detecciones')` y `Semantics(liveRegion: true)` en la tarjeta de
  diagnóstico, para que TalkBack anuncie el resultado.

---

## 7. Icono de la app

Concepto: **una vía en perspectiva** (asfalto con bordes blancos y línea central amarilla) con **un bache dentro de
un recuadro de detección rojo** (esquinas tipo visor). Resume el proyecto: vía + daño + visión por computador.
Se lee bien a 48 px. A 16–24 px queda la silueta de la vía.

- `app_icon.svg`: icono completo de 512 px (lienzo de 108), fondo `#1F4E79` y esquinas redondeadas. Sirve para el
  launcher en Android 7 y anteriores, la web y el README.
- `app_icon_foreground.svg` y `app_icon_background.svg`: capas del icono adaptativo (lienzo de 108 dp). El bache y
  el recuadro quedan dentro de la zona segura (círculo de 66 dp en el centro). La vía sale por abajo a propósito.
- `app_icon_monochrome.svg`: una sola tinta, para los iconos temáticos de Android 13 y posteriores.

### Cómo generar los iconos del launcher (más adelante; no instala nada ahora)

**Opción A, manual (sin dependencias nuevas):**
1. Exportar los SVG a PNG. Por ejemplo con Chrome (`--headless --screenshot`), Inkscape o cualquier editor
   vectorial:
   - Legado `ic_launcher.png` desde `app_icon.svg`: mdpi 48, hdpi 72, xhdpi 96, xxhdpi 144, xxxhdpi 192 px.
   - Capas adaptativas desde `*_foreground.svg`, `*_background.svg` y `*_monochrome.svg`: mdpi 108, hdpi 162,
     xhdpi 216, xxhdpi 324, xxxhdpi 432 px.
2. Copiarlos a `app/android/app/src/main/res/mipmap-*/` y crear `mipmap-anydpi-v26/ic_launcher.xml`:
   ```xml
   <adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
       <background android:drawable="@mipmap/ic_launcher_background"/>
       <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
       <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
   </adaptive-icon>
   ```
3. Web (respaldo): reemplazar `app/web/favicon.png` (32 px) y `app/web/icons/Icon-192.png`, `Icon-512.png` y las
   `Icon-maskable-*` (estas desde fondo + primer plano).
4. Opcional: cambiar `android:label` en `AndroidManifest.xml` por «Road Damage Detection».

**Opción B, Android Studio, Image Asset Studio** (*New → Image Asset*): acepta SVG como capa de primer plano y
genera todo. Según `CLAUDE.md`, no abrir Android Studio mientras se usa el `adb` de WSL con el emulador.

**Opción C, paquete `flutter_launcher_icons`:** es una dependencia nueva. Solo si el usuario lo pide.

---

## 8. Cómo aplicarlo

1. Copiar de `design/theme.dart` a la app (en `main.dart` o en un `app/lib/tema.dart` nuevo, si el usuario lo
   aprueba) lo que se necesite: `AppColors`, `estilosDiagnostico` y `estiloDe`, `Espacio`, `Redondeo`,
   `appTitulo`, `appSubtitulo`, `TituloApp`, `temaClaro()` y los widgets de la sección 4.
2. En `MaterialApp`: `title: appTitulo` y `theme: temaClaro()`.
3. Reemplazar el AppBar, el selector, los botones y los bloques de resultado por los componentes de la sección 5.
4. Revisar en el emulador (Pixel 3a) comparando con `mockups/index.html`.

Cambios concretos en `app/lib/main.dart`:

| Ahora | Cambia a |
|---|---|
| `coloresDiagnostico` (`Colors.green/amber/red`) y `nombresDiagnostico` | `estilosDiagnostico` y `estiloDe(clave)` (nombre, icono, fondo, texto y acento) |
| `theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo))` | `theme: temaClaro()` |
| `AppBar(backgroundColor: ...inversePrimary, title: Text(...))` | `AppBar(title: const TituloApp())` (los colores los pone el tema) |
| `ListView(padding: EdgeInsets.all(16))` | Igual, más los `RotuloSeccion('Paso 1 · Elige el modelo')` y `RotuloSeccion('Paso 2 · Analiza una foto')`, con `SizedBox(height: Espacio.xl)` entre bloques |
| `_selectorModelo()` devuelve `SizedBox.shrink()` sin modelos | Dropdown deshabilitado con `hint: Text('Sin modelos disponibles')`, `prefixIcon: Icon(Icons.memory_rounded)`; ítems sin pesos con « (sin entrenar)» en gris (`Text.rich`) |
| Iconos `photo_camera` / `photo_library` | `photo_camera_rounded` / `photo_library_rounded` (el alto de 52 y el radio 12 vienen del tema) |
| Spinner suelto `Center(CircularProgressIndicator)` | `TarjetaCargando(modelo: nombreDelModeloElegido)` |
| Nada cuando no hay resultado | `EstadoVacio()` si `!_cargando && _error == null && _resultado == null` |
| `_mensajeError()` (Card errorContainer + TextButton) | `TarjetaError(titulo: _modelos.isEmpty ? 'Sin conexión con la API' : 'No se pudo analizar la foto', mensaje: _error!, alReintentar: _modelos.isEmpty ? _cargarModelos : null)` |
| Card `Colors.orange.shade100` (modo prueba) | `TarjetaModoPrueba()` |
| Card + `ListTile` con `Icons.circle` (diagnóstico) | `TarjetaDiagnostico(diagnostico:, modelo:, detecciones:, tiempoMs:)` |
| `ClipRRect(... Image.memory(...))` | `MarcoImagen(imagen: Image.memory(r.imagen, fit: BoxFit.contain))` |
| `ListTile` sueltos con `Icons.crop_square` | `RotuloSeccion('Detecciones · N')` + `Card(child: Column(children: [FilaDeteccion(...), Divider(), ...]))`; si está vacía, la fila «No se detectaron baches.» |
