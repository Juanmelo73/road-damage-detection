# CLAUDE.md

## Proyecto

- **Nombre:** road-damage-detection (detección de daños en vías).
- **Objetivo:** construir un dataset propio de imágenes de vías con baches/daños etiquetados y entrenar un modelo de visión computacional que los detecte y clasifique.
- **Repo:** github.com/Juanmelo73/road-damage-detection (público, licencia MIT).
- Proyecto de portafolio, sin producto final obligatorio. Debe ser completo pero no complejo: hay poco tiempo.

## Enfoque de desarrollo

- Notebooks como columna vertebral, numerados por fase en `notebooks/`.
- `src/` solo se crea cuando una función se repite entre notebooks.
- Las carpetas se agregan a medida que el proyecto avanza, no por adelantado.
- Datos y pesos de modelos **no** se versionan en git (dataset en Kaggle; modelos en Kaggle/Hugging Face).

### Fases

1. **Dataset:** imágenes propias (pocas, en Google Drive) + posiblemente un dataset público (RDD2022 u otro de baches; revisar licencia). Definir clases, etiquetar, dividir train/val/test y publicar en Kaggle con la cuenta del usuario para accederlo vía código.
2. **EDA.**
3. **Modelo base:** fine-tuning de un detector preentrenado (candidato: YOLO de Ultralytics), entrenando en Kaggle o Colab con GPU.
4. **Evaluación:** mAP, precisión, recall por clase, matriz de confusión y análisis de errores (prioridad: imágenes locales de Cali).
5. **Demo:** app de celular en Flutter (`app/`) corriendo en un emulador Android, que llama a una API local en FastAPI (`api/`) que carga los modelos ya entrenados (`.pt`). Entrega el martes 2026-12-01, presentación solo en local.

## Demo: entorno y decisiones

- **Todo corre en WSL** (Ubuntu), porque el repo está ahí: Flutter SDK en `~/development/flutter`, Android SDK en `~/Android/Sdk`, JDK 17 de apt.
- **El emulador corre en Windows** (AVD `Pixel_3a_API_34_extension_level_7_x86_64`, aceleración WHPX; no desactivar Hyper-V). WSL usa `networkingMode=mirrored` (en `C:\Users\juanm\.wslconfig`) para que el `adb` de WSL lo vea. No abrir Android Studio a la vez: su `adb` es de otra versión y choca en el puerto 5037.
- **App:** creada con `flutter create --platforms=android,web --project-name road_damage_app --org io.github.juanmelo73 app`. Título: "Road Damage Detection". Una pantalla (`lib/main.dart`): selector de modelo (de `/modelos`), botones Cámara/Galería, resultado (diagnóstico, imagen anotada, detecciones). Guarda la última foto y la reanaliza al cambiar de modelo. Paquetes: `http`, `image_picker`. `AndroidManifest.xml` con INTERNET y `usesCleartextTraffic`. En Flutter 3.50 Material se importa de `package:material_ui/material_ui.dart`.
- **Diseño:** en `design/` (README con paleta y componentes, `theme.dart`, mockups SVG, ícono). Aplicado en `app/lib/tema.dart`, copiado de `design/theme.dart`. Íconos del launcher aún no generados.
- **API:** basarse siempre en la documentación oficial de FastAPI (fastapi.tiangolo.com). Instalada con `uv add "fastapi[standard]"`. Se ejecuta con `uv run fastapi dev` (desarrollo) o `uv run fastapi run` (escucha en `0.0.0.0`).
- **Direcciones:** desde el emulador la API es `http://10.0.2.2:8000`. En el Chrome de Windows usar `127.0.0.1`, no `localhost` (en modo mirrored `localhost` se cuelga por IPv6).
- **Plan de respaldo:** `flutter run -d web-server --web-port 8080` y abrir `http://127.0.0.1:8080` en Chrome con la vista de celular de DevTools.
- **Pesos de los modelos** para la API en `models/` (ignorada en git), con estos nombres: `faster_rcnn.pt`, `mask_rcnn.pt`, `unet.pt` (state_dict, como los guarda el notebook) y `yolo.pt` (el `best.pt` de Ultralytics renombrado). Si falta uno, ese modelo arranca con pesos aleatorios (modo prueba) y la API responde `pesos_entrenados: false`.
- **API (`api/`):** `main.py` (endpoints) y `modelos.py` (arquitecturas, preprocesado, umbrales y dibujo copiados del notebook). Endpoints: `GET /health`, `GET /modelos`, `POST /predecir` (form-data: `archivo` + `modelo` = `faster_rcnn|mask_rcnn|unet|yolo`), que devuelve diagnóstico (`buena|bache_leve|bache_severo`), detecciones, imagen anotada en JPEG base64 y tiempo. Si cambian umbrales, clases o arquitecturas en el notebook, actualizar `modelos.py`. Corre en CPU: el driver NVIDIA de Windows es muy viejo para el torch instalado.
- **Red de la UAO:** el firewall bloquea `release-assets.githubusercontent.com`, de donde Gradle descarga su distribución. Gradle 9.5.0 ya está en la caché `~/.gradle`. Si Flutter pide otra versión de Gradle en esa red, descargarla de un mirror y verificarla con el SHA-256 oficial de `services.gradle.org`.

## Estado actual

- Estructura: `data/raw`, `data/processed` (con `.gitkeep`), `notebooks/road_damage_detector.ipynb`, `app/` (app Flutter funcional con el diseño aplicado), `api/` (API lista en modo prueba), `design/`, `models/` (local, ignorada, aún sin pesos), `README.md`, `LICENSE`, `.gitignore`, `pyproject.toml`, `uv.lock`, `requirements.txt`, `.python-version`.
- Python 3.13.
- Entorno de la demo listo y probado (2026-11-27): la plantilla de Flutter compila y corre en el emulador, y el respaldo web funciona.
- API probada (2026-11-28) con los 4 modelos en modo prueba; el emulador la alcanza en `10.0.2.2:8000`.
- App probada de punta a punta en el emulador (2026-11-28), con el diseño y el reanálisis al cambiar de modelo.
- **Siguiente paso:** al final, copiar los `.pt` entrenados a `models/` (se entrenan en paralelo) y probar con fotos reales. Pendiente opcional: íconos del launcher.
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
- Mantener este CLAUDE.md actualizado cuando cambie el estado del proyecto o se tome una decisión importante.
