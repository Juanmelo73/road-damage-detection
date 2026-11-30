# Pesos de los modelos

Los pesos entrenados **no están en GitHub**, están publicados en Kaggle:

**https://www.kaggle.com/models/juanjosemelo/road-damage-detection**

## Por qué no están en el repositorio

- Pesan unos 435 MB en total y dos de ellos superan los 100 MB, el límite por archivo de GitHub.
- Son resultados del entrenamiento, no código: se generan con el notebook `notebooks/road_damage_detector_v2.ipynb`.
- Kaggle guarda versiones de los pesos y permite descargarlos desde código con `kagglehub`, igual que el dataset.

Por eso `.gitignore` excluye todo el contenido de esta carpeta excepto este README.

## Contenido

Los cuatro modelos se entrenaron con fine-tuning sobre el dataset del proyecto (`juanjosemelo/road-damage-detection-baches`).

| Archivo | Modelo | Umbral de confianza |
|---|---|---|
| `faster_rcnn.pt` | Faster R-CNN v2 (ResNet-50 FPN), `state_dict` | 0,55 |
| `mask_rcnn.pt` | Mask R-CNN v1 (ResNet-50 FPN), `state_dict` | 0,55 |
| `unet.pt` | U-Net con encoder ResNet-34, `state_dict` | 0,80 |
| `yolo.pt` | YOLO11n (Ultralytics) | 0,25 |
| `config.json` | Umbral de confianza y arquitectura (v1/v2) de cada modelo, y configuración del NMS agnóstico | — |

Licencia de los pesos: MIT.

## Cómo descargarlos

Desde la raíz del repositorio:

```python
import pathlib, shutil
import kagglehub

ruta = pathlib.Path(kagglehub.model_download("juanjosemelo/road-damage-detection/pyTorch/default"))
for archivo in ruta.iterdir():
    shutil.copy(archivo, "models/")
```

Luego se arranca la API (`uv run fastapi run`), que carga los cuatro pesos y `config.json` desde esta carpeta. Si falta algún archivo, ese modelo arranca con pesos aleatorios y la API responde `pesos_entrenados: false`.
