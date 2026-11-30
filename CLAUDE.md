# CLAUDE.md

## Proyecto

- **Nombre:** road-damage-detection (detección de daños en vías).
- **Objetivo:** construir un dataset propio de imágenes de vías con baches/daños etiquetados y entrenar un modelo de visión computacional que los detecte y clasifique.
- **Repo:** github.com/Juanmelo73/road-damage-detection (público, licencia MIT).
- Proyecto de portafolio, sin producto final obligatorio. Debe ser completo pero no complejo: hay poco tiempo.

## Enfoque de desarrollo

- Notebooks como columna vertebral, numerados por fase en `notebooks/`.
- `src/` solo se crea cuando una función se repite entre notebooks.
- Las carpetas se agregan a medida que el proyecto avanza, no por adelantado. No hay carpeta `data/`: el dataset vive en Kaggle (se eliminó el 2026-11-30 porque nunca se usó).
- Datos y pesos de modelos **no** se versionan en git (dataset en Kaggle; pesos en Kaggle Models: `juanjosemelo/road-damage-detection/pyTorch/default`, explicado en `models/README.md`, que es lo único de `models/` que va a git).

### Fases

1. **Dataset:** imágenes propias (pocas, en Google Drive) + posiblemente un dataset público (RDD2022 u otro de baches; revisar licencia). Definir clases, etiquetar, dividir train/val/test y publicar en Kaggle con la cuenta del usuario para accederlo vía código.
2. **EDA.**
3. **Modelo base:** fine-tuning de un detector preentrenado (candidato: YOLO de Ultralytics), entrenando en Kaggle o Colab con GPU.
4. **Evaluación:** mAP, precisión, recall por clase, matriz de confusión y análisis de errores (prioridad: imágenes locales de Cali).
5. **Demo:** app de celular en Flutter (`app/`) corriendo en un emulador Android, que llama a una API local en FastAPI (`api/`) que carga los modelos ya entrenados (`.pt`). Entrega el martes 2026-12-01, presentación solo en local.

## Demo: entorno y decisiones

- **Todo corre en WSL** (Ubuntu), porque el repo está ahí: Flutter SDK en `~/development/flutter`, Android SDK en `~/Android/Sdk`, JDK 17 de apt.
- **El emulador corre en Windows** (AVD `Pixel_3a_API_34_extension_level_7_x86_64`, aceleración WHPX; no desactivar Hyper-V). WSL usa `networkingMode=mirrored` (en `C:\Users\juanm\.wslconfig`) para que el `adb` de WSL lo vea. No abrir Android Studio a la vez: su `adb` es de otra versión y choca en el puerto 5037.
- **App:** creada con `flutter create --platforms=android,web --project-name road_damage_app --org io.github.juanmelo73 app`. Título: "Road Damage Detection". Una pantalla (`lib/main.dart`): selector de modelo (de `/modelos`), botones Cámara/Galería, resultado por bache (tarjeta "N baches detectados" con chips de leves/severos, imagen anotada, lista de baches con confianza y umbral del modelo). Guarda la última foto y la reanaliza al cambiar de modelo. Paquetes: `http`, `image_picker`. `AndroidManifest.xml` con INTERNET y `usesCleartextTraffic`. En Flutter 3.50 Material se importa de `package:material_ui/material_ui.dart`.
- **Diseño:** en `design/` (README con paleta y componentes, `theme.dart`, mockups SVG, ícono). Aplicado en `app/lib/tema.dart`, copiado de `design/theme.dart`. Íconos del launcher aún no generados.
- **API:** basarse siempre en la documentación oficial de FastAPI (fastapi.tiangolo.com). Instalada con `uv add "fastapi[standard]"`. Se ejecuta con `uv run fastapi dev` (desarrollo) o `uv run fastapi run` (escucha en `0.0.0.0`).
- **Direcciones:** desde el emulador la API es `http://10.0.2.2:8000`. En el Chrome de Windows usar `127.0.0.1`, no `localhost` (en modo mirrored `localhost` se cuelga por IPv6).
- **Plan de respaldo:** `flutter run -d web-server --web-port 8080` y abrir `http://127.0.0.1:8080` en Chrome con la vista de celular de DevTools.
- **Carpeta `models/`** (ignorada en git): los 4 pesos activos (`faster_rcnn.pt`, `mask_rcnn.pt`, `unet.pt`, `yolo.pt`) + `config.json` en la raíz, que es lo que carga la API; `corridas/<fecha_hora>_<config>/` guarda un respaldo (4 pesos + config.json) de cada entrenamiento, lo crea la última celda del notebook. Los archivos de trabajo del entrenamiento (corrida de YOLO, dataset YOLO) van en `runs/` (ignorada en git).
- **Pesos de los modelos** para la API en `models/`, con estos nombres: `faster_rcnn.pt`, `mask_rcnn.pt`, `unet.pt` (state_dict, como los guarda el notebook) y `yolo.pt` (el `best.pt` de Ultralytics renombrado). Si falta uno, ese modelo arranca con pesos aleatorios (modo prueba) y la API responde `pesos_entrenados: false`.
- **API (`api/`):** `main.py` (endpoints) y `modelos.py` (arquitecturas, preprocesado, umbrales y dibujo copiados del notebook). Endpoints: `GET /health`, `GET /modelos`, `POST /predecir` (form-data: `archivo` + `modelo` = `faster_rcnn|mask_rcnn|unet|yolo`), que devuelve resultados por bache: `detecciones` (una por bache, de mayor a menor confianza), `conteo` (`bache_leve`, `bache_severo`), `total_baches`, `umbral`, imagen anotada en JPEG base64 y tiempo; `diagnostico` (clase más grave) se mantiene solo por compatibilidad. Configuración en `models/config.json` (`{"umbrales": {"faster_rcnn": 0.65, ...}, "nms_agnostico": true, "iou_nms": 0.5}`, lo escribe el notebook; se lee al arrancar, reiniciar la API si cambia; sin archivo o con valores inválidos: umbral 0.5 y sin NMS). NMS agnóstico a la clase aplicado antes de filtrar, contar y dibujar, igual que en el notebook. Si cambian umbrales, clases o arquitecturas en el notebook, actualizar `modelos.py`. Usa la GPU si está disponible (driver actualizado el 2026-11-29).
- **Red de la UAO:** el firewall bloquea `release-assets.githubusercontent.com`, de donde Gradle descarga su distribución. Gradle 9.5.0 ya está en la caché `~/.gradle`. Si Flutter pide otra versión de Gradle en esa red, descargarla de un mirror y verificarla con el SHA-256 oficial de `services.gradle.org`.

## Estado actual

- Estructura: `notebooks/` (`road_damage_detector.ipynb` de referencia, `road_damage_detector_v2.ipynb` de entrenamiento, `road_damage_detector_final.ipynb` final), `app/` (app Flutter funcional con el diseño aplicado), `api/` (API con los pesos entrenados), `design/`, `capturas/` (capturas de la app en el emulador para la presentación y el video), `models/` (local, ignorada, con los pesos), `README.md`, `LICENSE`, `.gitignore`, `pyproject.toml`, `uv.lock`, `requirements.txt`, `.python-version`.
- Python 3.13.
- Entorno de la demo listo y probado (2026-11-27): la plantilla de Flutter compila y corre en el emulador, y el respaldo web funciona.
- API probada (2026-11-28) con los 4 modelos en modo prueba; el emulador la alcanza en `10.0.2.2:8000`.
- App probada de punta a punta en el emulador (2026-11-28), con el diseño y el reanálisis al cambiar de modelo.
- GPU local lista (2026-11-29): RTX 3050 Ti Laptop 4 GB, driver actualizado, `torch.cuda.is_available()` = True.
- Dataset Kaggle `juanjosemelo/road-damage-detection-baches`: `baches/` (308, COCO), `fondo/` (129 calles buenas, sin anotaciones), `validacion_externa/` (10, COCO). El notebook original ignoraba `fondo/` y mezclaba `validacion_externa/` en el entrenamiento. `notebooks/road_damage_detector_v2.ipynb` lo corrige (437 imágenes: 130 buenas; split 305/66/66), quita las celdas de Colab, guarda los archivos de trabajo en `runs/` y deja los pesos activos en `models/`. El original queda como referencia.
- Primer entrenamiento local con v2 (2026-11-29, 17 min): F1 macro calle en test = Faster 0,597, Mask 0,685, U-Net 0,598, YOLO 0,455; mAP de la clase leve muy bajo (~0,04–0,06). Pesos en `models/` (~445 MB en total: 166 / 176 / 98 / 5,5 MB); se publicarán más adelante en Kaggle o Hugging Face, no en el repo. En v2 el mejor modelo se elige con validación (antes con la validación externa).
- Evaluación **por bache** en v2 (2026-11-29): emparejamiento por IoU ≥ 0,5, precisión/recall/F1 de leve y severo, "F1 por bache" (promedio), matriz de confusión por bache (con "ninguno" = falsa alarma / no detectado), IC 95 % con bootstrap (1000 remuestreos de imágenes de test). Umbral de confianza por modelo elegido en validación (centro de la zona plana de la curva F1, redondeado a 0,05) y guardado en `models/config.json`. Mejor modelo: mAP@50 en validación y, de desempate, F1 por bache. El diagnóstico por imagen queda como dato complementario.
- Línea base por bache (test, 2026-11-29): F1 por bache Faster 0,37, Mask 0,41, U-Net 0,49, YOLO 0,35; recall leve 0,04–0,30, severo 0,60–0,75. Mejor por mAP@50 en validación: Mask R-CNN. Umbrales: faster 0,55, mask 0,55, unet 0,80, yolo 0,25. Respaldada en `models/corridas/2026-11-29_1551_linea_base/`.
- Sobremuestreo de la clase leve en v2 (`FACTOR_LEVE = 3`): las 101 imágenes de train con baches leves se repiten 3 veces por época (305 → 507); val y test sin cambios. Resultado (test, 2026-11-29): F1 por bache Faster 0,41, Mask 0,45, U-Net 0,49, YOLO 0,38; recall leve Faster 0,09→0,48, Mask 0,22→0,39, U-Net 0,30→0,26, YOLO 0,04→0,09; precisión leve sigue baja (~0,17–0,22). Mejor modelo: Mask R-CNN. Umbrales: faster 0,60, mask 0,60, unet 0,85, yolo 0,40. Estos son los pesos actuales en `models/`.
- Tanda 1 de mejoras en v2 (corrida D, 2026-11-29 21:20; épocas Faster 10, Mask 10, U-Net 40, YOLO 50): Faster/Mask R-CNN v2 (`VERSION_RCNN`), YOLO11s (`MODELO_YOLO`), U-Net con peso 2 para leve (`PESO_LEVE_UNET`), zoom aleatorio (`ESCALA_AUMENTO`), mejor época por mAP@50 en validación, modo `ENTRENAR = False` (`CARGAR_DE`), elección del mejor peso de cada modelo entre corridas en validación (`COMBINAR_MEJORES_CORRIDAS`, escribe `models/config.json` con `umbrales`, `arquitecturas` y `corridas`) y análisis de la ambigüedad leve/severo. La API lee `arquitecturas` para construir v1/v2. Prueba de 1 época: los 4 modelos entrenan sin falta de memoria en la GPU de 4 GB. Resultado en test (F1 por bache): Faster v2 0,40, Mask v2 0,43, U-Net 0,47, YOLO11s 0,31 (sin leves). La celda de combinar dejó en `models/`: Faster (D, v2, umbral 0,55), Mask (línea base, v1, 0,55), U-Net (D, 0,80), YOLO (línea base, YOLO11n, 0,25). Mejor por mAP@50 en validación: Mask R-CNN línea base (0,418); U-Net tiene el mejor F1 por bache en test en 3 de 4 corridas. La variación entre corridas (0,05–0,10 de F1) es del tamaño del efecto de los cambios. Resumen de corridas en un documento de Claude Docs ("Resumen de corridas de entrenamiento").
- NMS agnóstico a la clase en v2 (`NMS_AGNOSTICO`, `IOU_NMS_AGNOSTICO = 0.5`): se aplica tras predecir (evaluación por bache, umbrales, figuras y API); el notebook incluye una tabla comparativa sin/con NMS en test. Motivo: ~60 % de los baches predichos como leves eran falsas alarmas y 15–25 % eran severos.
- App probada con los pesos combinados (2026-11-30): APK debug recompilado (el instalado era anterior a los resultados por bache); 8 capturas en `capturas/` (fotos de test y validación externa copiadas a la galería del emulador). La primera predicción de cada modelo tarda varios segundos (GPU en frío). Si la app muestra "sin entrenar", es estado viejo del emulador: reiniciar la app con la API ya corriendo.
- Pesos en Kaggle Models (2026-11-30): la subida con `kagglehub.model_upload` quedó privada y la API no permitió hacerla pública (403), así que se eliminó. Juan la sube a mano desde la web con los archivos de `C:\Users\juanm\Downloads\road-damage-detection-pesos` (4 `.pt` + `config.json`), slug `road-damage-detection`, framework PyTorch, variación `default`, licencia CC BY 4.0, para que coincida con `models/README.md`.
- Notebook final `notebooks/road_damage_detector_final.ipynb` (2026-11-30): las 6 fases de la rúbrica + resumen, introducción, pipeline, resultados, discusión y conclusiones; **independiente** (no usa el repo: código de modelos copiado de `api/modelos.py`, dataset y pesos de Kaggle con `kagglehub`, sin token); no reentrena (remite a v2). mAP sobre predicciones crudas (R-CNN score_thresh 0,01, sin NMS) y F1 por bache con NMS + umbral de `config.json`, igual que v2. Probado fuera del repo y con caché limpia (63 s en GPU): mejor por mAP@50 val Mask R-CNN (0,418); prueba F1 por bache Mask 0,41, Faster 0,40, U-Net 0,47, YOLO 0,36; prioridad correcta 89 %, urgentes detectadas 39/40. Juan ejecuta Run All para dejar salidas.
- **Siguiente paso:** presentación y video; corrida 2 opcional (`SEMILLA = 7`, `IMG_SIZE_YOLO = 640`, reentrenar solo YOLO y otro modelo). Pendiente opcional: íconos del launcher.
- Dependencias: las importadas por el notebook (torch, torchvision, torchmetrics, pycocotools, ultralytics, opencv-python, scikit-learn, pyyaml, kagglehub, numpy, pandas, matplotlib, pillow) y `fastapi[standard]`; ipykernel en el grupo dev. Todas instaladas con `uv add`.

## Herramientas y convenciones

- Editor: VS Code. Gestión de entorno y paquetes: uv.
- Dependencias **siempre** con `uv add` / `uv remove` (`uv add --dev` para desarrollo). Nunca escribir versiones a mano en `pyproject.toml`.
- Para cambiar de rama en git usar `git switch`, nunca `git checkout`.
- Mensajes de commit en inglés.

## Forma de trabajo

- El proyecto lo llevan el usuario (Juan), Claude Code y Claude (chat).
- No agregar archivos, carpetas, dependencias ni configuraciones que el usuario no haya pedido explícitamente. Ante la duda, preguntar primero.
- No inventar datos, versiones ni resultados; verificar antes de afirmar.
- **Notebooks:** Claude Code hace los ajustes en el código y Juan ejecuta "Run All" en VS Code, para que las salidas queden en el notebook. Claude no ejecuta los notebooks salvo que se le pida.
- Mantener este CLAUDE.md actualizado cuando cambie el estado del proyecto o se tome una decisión importante.
