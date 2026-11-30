# Road Damage Detection

Detección y clasificación de baches en fotos de vías con visión computacional. El sistema localiza **cada bache** de una
foto, lo clasifica como **leve** o **severo** y usa ese conteo para **priorizar reparaciones**. Funciona dentro de una
app de celular (Flutter) conectada a una API (FastAPI) que ejecuta los modelos entrenados.

Proyecto final del curso Visión Computacional con Deep Learning, Universidad Autónoma de Occidente (UAO).

**Integrantes:** Juana Gabriela López Trejos, Juan José Melo Montenegro y Jeison Stiven Navarro Murilo.

<p align="center">
  <img src="capturas/04_resultado_unet.png" width="230" alt="Resultado con U-Net: 5 baches detectados">
  <img src="capturas/05_imagen_anotada.png" width="230" alt="Imagen anotada con los baches leves y severos">
  <img src="capturas/08_calle_sin_baches.png" width="230" alt="Calle en buen estado sin baches detectados">
</p>

## Enlaces

| Recurso | Enlace |
|---|---|
| Dataset (437 fotos etiquetadas) | [Kaggle · road-damage-detection-baches](https://www.kaggle.com/datasets/juanjosemelo/road-damage-detection-baches) |
| Pesos de los modelos entrenados | [Kaggle Models · road-damage-detection](https://www.kaggle.com/models/juanjosemelo/road-damage-detection) |
| Notebook final | [`notebooks/road_damage_detector_final.ipynb`](notebooks/road_damage_detector_final.ipynb) |
| Notebook de entrenamiento y experimentos | [`notebooks/road_damage_detector_v2.ipynb`](notebooks/road_damage_detector_v2.ipynb) |

## Problema y solución

Una foto de una vía puede tener varios baches de distinta severidad, así que el problema se plantea **por bache**
(detección de objetos), no como una etiqueta para toda la imagen.

1. **Datos:** dataset propio de 437 fotos (307 con 694 baches etiquetados a mano con polígonos y 130 de calles en buen estado). Una parte de las fotos la tomó el equipo en calles de Cali y el resto se descargó de internet.
2. **Modelos:** cuatro arquitecturas con *transfer learning*, que parten de pesos preentrenados en COCO o ImageNet y se ajustan (*fine-tuning*) con el dataset: Faster R-CNN, Mask R-CNN, U-Net (encoder ResNet-34) y YOLO11.
3. **Evaluación por bache:** emparejamiento por IoU ≥ 0,5; precisión, recall y F1 por clase; mAP; intervalos de confianza del 95 % por *bootstrap*.
4. **Aplicación:** la app envía la foto a la API, que devuelve cada bache con su clase y confianza, el conteo leve/severo y la imagen anotada. Con ese conteo se asigna la prioridad: **urgente** si hay algún bache severo, **mantenimiento programado** si solo hay leves.

## Pipeline

```
Construcción del modelo:  dataset (Kaggle) → preparación (512 px, partición 70/15/15) → entrenamiento de 4 modelos
                          → selección del mejor peso y del umbral en validación → pesos en Kaggle Models

Uso en la app:            foto (app Flutter) → API FastAPI: preprocesamiento (RGB, EXIF, 512 px) → modelo
                          → posprocesamiento (NMS agnóstico + umbral por modelo) → baches, conteo e imagen anotada
                          → prioridad de reparación
```

## Resultados

Conjunto de prueba: 66 fotos y 90 baches (23 leves y 67 severos), que nunca se usaron para entrenar ni para elegir pesos.

| Modelo | mAP@50 | F1 leve | F1 severo | F1 por bache (IC 95 %) | ms por foto |
|---|---|---|---|---|---|
| **Mask R-CNN** (mejor según el criterio: mAP@50 en validación) | 0,44 | 0,20 | 0,63 | 0,41 (0,34–0,48) | 99 |
| Faster R-CNN | 0,42 | 0,21 | 0,59 | 0,40 (0,32–0,48) | 81 |
| U-Net | 0,39 | 0,23 | 0,70 | **0,47** (0,36–0,57) | 55 |
| YOLO | 0,39 | 0,06 | 0,66 | 0,36 (0,29–0,44) | 14 |

*Tiempos medidos en una GPU NVIDIA RTX 3050 Ti de 4 GB.*

* **Severos frente a leves:** los baches severos se detectan mucho mejor que los leves. La clase leve tiene pocos ejemplos, los baches son pequeños y la frontera entre leve y severo es subjetiva.
* **Tipo de error:** de los baches que se encuentran, la severidad es correcta entre el 81 % y el 91 % de las veces, así que el error principal es de detección.
* **Priorización con Mask R-CNN:** prioridad correcta en el 89 % de las fotos de prueba. Marca como urgentes 39 de las 40 calles que lo necesitan.

El análisis completo (experimentos, matrices de confusión, ejemplos de aciertos y errores, limitaciones y conclusiones)
está en el [notebook final](notebooks/road_damage_detector_final.ipynb).

## Estructura

```
road-damage-detection/
├── notebooks/
│   ├── road_damage_detector_final.ipynb   # las 6 fases, evaluación y aplicación (no reentrena)
│   ├── road_damage_detector_v2.ipynb      # entrenamiento, experimentos y selección de pesos
│   └── road_damage_detector.ipynb         # primera versión, como referencia
├── api/                # API FastAPI que carga los modelos (main.py, modelos.py)
├── app/                # app Flutter (Android y web)
├── design/             # sistema de diseño de la app: paleta, componentes, mockups e ícono
├── capturas/           # capturas de la app en el emulador
├── models/             # pesos locales (no se versionan; ver models/README.md)
├── pyproject.toml      # dependencias (gestionadas con uv)
└── README.md
```

## Cómo ejecutarlo

### Notebook final

Es independiente: descarga de Kaggle el dataset y los pesos (no hace falta cuenta) y no necesita la API ni la app.

```bash
git clone https://github.com/Juanmelo73/road-damage-detection.git
cd road-damage-detection
uv sync
```

Abrir `notebooks/road_damage_detector_final.ipynb` con el kernel de `.venv` y ejecutar **Run All**. Las instrucciones
para instalarlo sin el repositorio están al inicio del notebook.

### Demo (API + app)

Requisitos: [uv](https://docs.astral.sh/uv/) (Python 3.13), el [SDK de Flutter](https://docs.flutter.dev/get-started/install)
y un emulador Android, un celular Android o un navegador.

Las versiones de Python están en `pyproject.toml`. Las demás herramientas se usaron con estas versiones:

| Herramienta | Versión | Nota |
|---|---|---|
| uv | 0.13.0 | gestiona Python y sus dependencias |
| Flutter | 3.50.1 (canal stable) | **se requiere 3.50 o superior**: la app importa Material desde el paquete `material_ui` |
| Dart | 3.14.0 | viene con Flutter (`sdk: ^3.14.0` en `app/pubspec.yaml`) |
| Paquetes de la app | `http` 1.6.0, `image_picker` 1.2.4, `material_ui` 1.11.1 | se instalan solos con `flutter pub get` (fijados en `app/pubspec.lock`) |
| JDK | 17 | lo exige la compilación Android de la app |
| Gradle | 9.5.0 | lo descarga solo el *wrapper* de la app |
| Android Gradle Plugin / Kotlin | 9.3.1 / 2.4.20 | definidos en `app/android/settings.gradle.kts` |
| Android SDK | plataforma android-36, build-tools 36.1.0, NDK 28.2.13676358 | se instalan con el SDK Manager o los descarga Gradle |
| Emulador | Pixel 3a, Android 14 (API 34) | cualquier emulador o celular Android reciente debería servir |

1. Descargar los pesos en `models/` (ver [`models/README.md`](models/README.md)).
2. Arrancar la API desde la raíz del repositorio. Queda escuchando en el puerto 8000:

   ```bash
   uv run fastapi run
   ```

3. Ejecutar la app en otra terminal:

   ```bash
   cd app
   flutter run
   ```

La dirección de la API que usa la app está en la constante `apiBase` de
[`app/lib/main.dart`](app/lib/main.dart). Por defecto es `http://10.0.2.2:8000`, la dirección con la que un emulador
Android llega al computador, y `http://127.0.0.1:8000` cuando la app corre en el navegador. Para un celular físico hay
que cambiarla por la IP del computador en la red local (el celular y el computador deben estar en la misma red).

Endpoints de la API: `GET /health`, `GET /modelos` y `POST /predecir` (form-data con `archivo` y `modelo`, que es
`faster_rcnn`, `mask_rcnn`, `unet` o `yolo`). Con la API corriendo, la documentación interactiva queda en `/docs`.

## Licencia

Código bajo licencia [MIT](LICENSE). Los pesos publicados en Kaggle también usan la licencia MIT.
