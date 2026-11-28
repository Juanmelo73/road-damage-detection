"""API local de detección de daños en vías.

Basada en la documentación oficial de FastAPI (https://fastapi.tiangolo.com):
lifespan (Lifespan Events), File/Form (Request Forms and Files), def para inferencia
bloqueante (Concurrency and async / await), HTTPException (Handling Errors),
modelos de respuesta (Response Model) y CORSMiddleware (CORS).

Ejecutar desde la raíz del repo:  uv run fastapi dev   (o  uv run fastapi run  para la demo)
"""

import base64
import time
from contextlib import asynccontextmanager
from typing import Annotated

from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from . import modelos as m

predictores = {}  # clave -> {"nombre", "predecir", "pesos_entrenados"}


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Carga los modelos una sola vez al arrancar
    for clave, (nombre, _) in m.ARCHIVOS.items():
        predecir, entrenado = m.cargar_modelo(clave)
        predictores[clave] = {"nombre": nombre, "predecir": predecir, "pesos_entrenados": entrenado}
    yield
    predictores.clear()


app = FastAPI(title="Road Damage Detection API", lifespan=lifespan)

# Solo necesario para el respaldo web (Flutter web en :8080 llamando a la API en :8000)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://127.0.0.1:8080", "http://localhost:8080"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class Modelo(BaseModel):
    clave: str
    nombre: str
    pesos_entrenados: bool


class Deteccion(BaseModel):
    clase: str
    confianza: float
    caja: list[float]  # [x1, y1, x2, y2] en la imagen de IMG_SIZE x IMG_SIZE


class Prediccion(BaseModel):
    modelo: str
    pesos_entrenados: bool
    diagnostico: str  # buena | bache_leve | bache_severo
    detecciones: list[Deteccion]
    imagen_anotada: str  # JPEG en base64
    tiempo_ms: float


@app.get("/health")
async def health():
    return {"estado": "ok"}


@app.get("/modelos")
async def listar_modelos() -> list[Modelo]:
    return [Modelo(clave=k, nombre=v["nombre"], pesos_entrenados=v["pesos_entrenados"])
            for k, v in predictores.items()]


@app.post("/predecir")
def predecir(archivo: Annotated[UploadFile, File()], modelo: Annotated[str, Form()]) -> Prediccion:
    if modelo not in predictores:
        raise HTTPException(status_code=404, detail=f"Modelo '{modelo}' no existe")
    try:
        img = m.leer_imagen(archivo.file.read())
    except Exception:
        raise HTTPException(status_code=400, detail="El archivo no es una imagen válida")

    p = predictores[modelo]
    t0 = time.perf_counter()
    pred = p["predecir"](img)
    tiempo_ms = (time.perf_counter() - t0) * 1000

    sel = pred["scores"] >= m.UMBRAL_SCORE
    detecciones = [Deteccion(clase=m.CLASES[int(l)], confianza=round(float(s), 3),
                             caja=[round(float(v), 1) for v in b])
                   for b, s, l in zip(pred["boxes"][sel], pred["scores"][sel], pred["labels"][sel])]
    anotada = m.a_jpeg(m.dibujar_prediccion(img, pred))

    return Prediccion(
        modelo=p["nombre"],
        pesos_entrenados=p["pesos_entrenados"],
        diagnostico=m.NOMBRES_IMAGEN[m.clasificar_imagen(pred)],
        detecciones=detecciones,
        imagen_anotada=base64.b64encode(anotada).decode(),
        tiempo_ms=round(tiempo_ms, 1),
    )
