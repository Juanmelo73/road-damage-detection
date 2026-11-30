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

predictores = {}  # clave -> {"nombre", "predecir", "pesos_entrenados", "umbral"}
postproceso = dict(m.POSTPROCESO_DEFECTO)  # {"nms_agnostico", "iou_nms"} desde models/config.json


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Carga los modelos y models/config.json (umbrales por modelo + posprocesado) una sola vez al arrancar
    postproceso.update(m.cargar_postproceso())
    umbrales = m.cargar_umbrales()
    arquitecturas = m.cargar_arquitecturas()
    for clave, (nombre, _) in m.ARCHIVOS.items():
        predecir, entrenado = m.cargar_modelo(clave, arquitecturas.get(clave, "v1"))
        predictores[clave] = {"nombre": nombre, "predecir": predecir, "pesos_entrenados": entrenado,
                              "umbral": umbrales[clave]}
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
    umbral: float  # confianza mínima para contar un bache


class Deteccion(BaseModel):
    clase: str
    confianza: float
    caja: list[float]  # [x1, y1, x2, y2] en la imagen de IMG_SIZE x IMG_SIZE


class Conteo(BaseModel):
    bache_leve: int
    bache_severo: int


class Prediccion(BaseModel):
    modelo: str
    pesos_entrenados: bool
    umbral: float
    conteo: Conteo  # baches por clase (uno por detección)
    total_baches: int
    diagnostico: str  # buena | bache_leve | bache_severo (clase más grave; se mantiene por compatibilidad)
    detecciones: list[Deteccion]  # una por bache, de mayor a menor confianza
    imagen_anotada: str  # JPEG en base64
    tiempo_ms: float


@app.get("/health")
async def health():
    return {"estado": "ok"}


@app.get("/modelos")
async def listar_modelos() -> list[Modelo]:
    return [Modelo(clave=k, nombre=v["nombre"], pesos_entrenados=v["pesos_entrenados"], umbral=v["umbral"])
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
    umbral = p["umbral"]
    t0 = time.perf_counter()
    pred = m.postprocesar(p["predecir"](img), postproceso)  # NMS agnóstico si está activado (igual que el notebook)
    tiempo_ms = (time.perf_counter() - t0) * 1000

    # El mismo umbral decide qué baches se devuelven, se cuentan y se dibujan
    detecciones = [Deteccion(clase=clase, confianza=round(score, 3), caja=[round(v, 1) for v in caja])
                   for clase, score, caja in m.filtrar_detecciones(pred, umbral)]
    conteo = Conteo(bache_leve=sum(d.clase == "bache_leve" for d in detecciones),
                    bache_severo=sum(d.clase == "bache_severo" for d in detecciones))
    anotada = m.a_jpeg(m.dibujar_prediccion(img, pred, umbral))

    return Prediccion(
        modelo=p["nombre"],
        pesos_entrenados=p["pesos_entrenados"],
        umbral=umbral,
        conteo=conteo,
        total_baches=len(detecciones),
        diagnostico=m.NOMBRES_IMAGEN[m.clasificar_imagen(pred, umbral)],
        detecciones=detecciones,
        imagen_anotada=base64.b64encode(anotada).decode(),
        tiempo_ms=round(tiempo_ms, 1),
    )
