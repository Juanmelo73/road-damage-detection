"""Carga de los 4 modelos del notebook y su configuración (models/config.json), inferencia, diagnóstico y dibujo.

Arquitecturas, preprocesado, umbrales y dibujo copiados de notebooks/road_damage_detector.ipynb
para que la API se comporte igual que `diagnosticar_calle`.
"""

import json
import math
from pathlib import Path

import cv2
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as Fnn
import torchvision
from torchvision.io import ImageReadMode, decode_image, encode_jpeg
from torchvision.models.detection import (fasterrcnn_resnet50_fpn, fasterrcnn_resnet50_fpn_v2,
                                          maskrcnn_resnet50_fpn, maskrcnn_resnet50_fpn_v2)
from torchvision.transforms import v2
from torchvision.utils import draw_bounding_boxes, draw_segmentation_masks

# ------------------------ Configuración (igual que el notebook) ------------------------
IMG_SIZE = 512
CLASES = ["fondo", "bache_leve", "bache_severo"]  # etiquetas de los modelos (0 = fondo)
NOMBRES_IMAGEN = ["buena", "bache_leve", "bache_severo"]  # diagnóstico de la calle completa
NUM_CLASES = len(CLASES)
COLORES = {1: "yellow", 2: "red"}
UMBRAL_SCORE = 0.5  # umbral por defecto si no hay uno propio del modelo en config.json
MIN_AREA_FRAC = 0.002

DIR_MODELOS = Path(__file__).resolve().parent.parent / "models"
ARCHIVOS = {  # clave -> (nombre para mostrar, archivo de pesos en models/)
    "faster_rcnn": ("Faster R-CNN", "faster_rcnn.pt"),
    "mask_rcnn": ("Mask R-CNN", "mask_rcnn.pt"),
    "unet": ("U-Net", "unet.pt"),
    "yolo": ("YOLO", "yolo.pt"),
}
# Configuración que escribe el notebook junto a los pesos activos:
# {"umbrales": {"faster_rcnn": 0.65, ..., "yolo": 0.4}, "nms_agnostico": true, "iou_nms": 0.5}
RUTA_CONFIG = DIR_MODELOS / "config.json"
POSTPROCESO_DEFECTO = {"nms_agnostico": False, "iou_nms": 0.5}

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")


# ------------------------ U-Net (copiada del notebook) ------------------------
class BloqueDoble(nn.Module):
    def __init__(self, c_in, c_out):
        super().__init__()
        self.net = nn.Sequential(
            nn.Conv2d(c_in, c_out, 3, padding=1, bias=False), nn.BatchNorm2d(c_out), nn.ReLU(inplace=True),
            nn.Conv2d(c_out, c_out, 3, padding=1, bias=False), nn.BatchNorm2d(c_out), nn.ReLU(inplace=True))

    def forward(self, x):
        return self.net(x)


class BloqueUp(nn.Module):
    def __init__(self, c_in, c_skip, c_out):
        super().__init__()
        self.up = nn.Upsample(scale_factor=2, mode="bilinear", align_corners=False)
        self.conv = BloqueDoble(c_in + c_skip, c_out)

    def forward(self, x, skip):
        x = self.up(x)
        if x.shape[-2:] != skip.shape[-2:]:
            x = Fnn.interpolate(x, size=skip.shape[-2:], mode="bilinear", align_corners=False)
        return self.conv(torch.cat([x, skip], dim=1))


class UNetResNet34(nn.Module):
    def __init__(self, num_clases=3):
        super().__init__()
        base = torchvision.models.resnet34(weights=None)  # los pesos vienen del .pt
        self.enc0 = nn.Sequential(base.conv1, base.bn1, base.relu)
        self.pool = base.maxpool
        self.enc1, self.enc2, self.enc3, self.enc4 = base.layer1, base.layer2, base.layer3, base.layer4
        self.up4 = BloqueUp(512, 256, 256)
        self.up3 = BloqueUp(256, 128, 128)
        self.up2 = BloqueUp(128, 64, 64)
        self.up1 = BloqueUp(64, 64, 32)
        self.cabeza = nn.Conv2d(32, num_clases, kernel_size=1)
        self.register_buffer("media", torch.tensor([0.485, 0.456, 0.406]).view(1, 3, 1, 1))
        self.register_buffer("desv", torch.tensor([0.229, 0.224, 0.225]).view(1, 3, 1, 1))

    def forward(self, x):
        tamano = x.shape[-2:]
        x = (x - self.media) / self.desv
        x0 = self.enc0(x)
        x1 = self.enc1(self.pool(x0))
        x2 = self.enc2(x1)
        x3 = self.enc3(x2)
        x4 = self.enc4(x3)
        d = self.up4(x4, x3)
        d = self.up3(d, x2)
        d = self.up2(d, x1)
        d = self.up1(d, x0)
        return Fnn.interpolate(self.cabeza(d), size=tamano, mode="bilinear", align_corners=False)


# ------------------------ Construcción y carga ------------------------
def _construir(clave, version="v1"):
    """Misma arquitectura que el notebook (v1 o v2 de torchvision), sin descargar pesos preentrenados."""
    if clave == "faster_rcnn":
        constructor = fasterrcnn_resnet50_fpn_v2 if version == "v2" else fasterrcnn_resnet50_fpn
        return constructor(weights=None, weights_backbone=None, num_classes=NUM_CLASES,
                           min_size=IMG_SIZE, max_size=IMG_SIZE)
    if clave == "mask_rcnn":
        constructor = maskrcnn_resnet50_fpn_v2 if version == "v2" else maskrcnn_resnet50_fpn
        return constructor(weights=None, weights_backbone=None, num_classes=NUM_CLASES,
                           min_size=IMG_SIZE, max_size=IMG_SIZE)
    if clave == "unet":
        return UNetResNet34(NUM_CLASES)
    raise ValueError(clave)


def cargar_modelo(clave, version="v1"):
    """Devuelve (predictor, pesos_entrenados). Sin .pt el modelo queda con pesos aleatorios (modo prueba).

    `version` ('v1' o 'v2') solo aplica a Faster/Mask R-CNN y viene de config.json["arquitecturas"].
    """
    ruta = DIR_MODELOS / ARCHIVOS[clave][1]
    entrenado = ruta.is_file()

    if clave == "yolo":
        from ultralytics import YOLO
        modelo = YOLO(str(ruta) if entrenado else "yolo11n.yaml")  # .yaml = arquitectura sin pesos
        return _predictor_yolo(modelo), entrenado

    modelo = _construir(clave, version)
    if entrenado:
        modelo.load_state_dict(torch.load(ruta, map_location="cpu", weights_only=True))
    modelo.to(device).eval()
    predictor = _predictor_unet(modelo) if clave == "unet" else _predictor_rcnn(modelo, con_mascaras=clave == "mask_rcnn")
    return predictor, entrenado


def _leer_config(ruta):
    datos = json.loads(Path(ruta).read_text(encoding="utf-8"))
    if not isinstance(datos, dict):
        raise ValueError("se esperaba un objeto JSON")
    return datos


def cargar_umbrales(ruta=None):
    """Umbral de confianza de cada modelo (clave -> float en [0, 1]) desde config.json["umbrales"].

    Sin archivo, o con JSON o valores inválidos, se usa UMBRAL_SCORE (y se avisa por consola).
    """
    ruta = Path(ruta or RUTA_CONFIG)
    umbrales = {clave: UMBRAL_SCORE for clave in ARCHIVOS}
    if not ruta.is_file():
        print(f"[umbrales] No existe {ruta}: se usa {UMBRAL_SCORE} para todos los modelos")
        return umbrales
    try:
        datos = _leer_config(ruta).get("umbrales")
        if not isinstance(datos, dict):
            raise ValueError("falta el objeto 'umbrales' {modelo: umbral}")
    except (OSError, ValueError) as e:
        print(f"[umbrales] AVISO: {ruta} no es válido ({e}): se usa {UMBRAL_SCORE} para todos los modelos")
        return umbrales
    for clave, valor in datos.items():
        if clave not in umbrales:
            print(f"[umbrales] AVISO: modelo desconocido '{clave}' en {ruta.name}: se ignora")
        elif (isinstance(valor, bool) or not isinstance(valor, (int, float)) or not math.isfinite(valor)
              or not 0 <= valor <= 1):
            print(f"[umbrales] AVISO: umbral inválido para '{clave}' ({valor!r}): se usa {UMBRAL_SCORE}")
        else:
            umbrales[clave] = float(valor)
    return umbrales


def cargar_arquitecturas(ruta=None):
    """Versión ('v1'/'v2') de Faster/Mask R-CNN desde config.json["arquitecturas"]; por defecto 'v1'."""
    ruta = Path(ruta or RUTA_CONFIG)
    arquitecturas = {"faster_rcnn": "v1", "mask_rcnn": "v1"}
    try:
        datos = _leer_config(ruta).get("arquitecturas", {}) if ruta.is_file() else {}
        for clave, version in datos.items():
            if clave in arquitecturas and version in ("v1", "v2"):
                arquitecturas[clave] = version
            else:
                print(f"[arquitecturas] AVISO: valor inválido {clave}={version!r}: se ignora")
    except (OSError, ValueError, AttributeError) as e:
        print(f"[arquitecturas] AVISO: {ruta} no es válido ({e}): se usa v1")
    return arquitecturas


def cargar_postproceso(ruta=None):
    """Posprocesado (nms_agnostico, iou_nms) desde config.json; sin archivo o si es inválido, POSTPROCESO_DEFECTO."""
    ruta = Path(ruta or RUTA_CONFIG)
    config = dict(POSTPROCESO_DEFECTO)
    if not ruta.is_file():
        print(f"[postproceso] No existe {ruta}: NMS agnóstico desactivado")
        return config
    try:
        datos = _leer_config(ruta)
        nms_ok = isinstance(datos.get("nms_agnostico"), bool)
        iou = datos.get("iou_nms", config["iou_nms"])
        iou_ok = not isinstance(iou, bool) and isinstance(iou, (int, float)) and 0 < iou <= 1
        if not (nms_ok and iou_ok):
            raise ValueError(f"valores inválidos: {datos}")
        config.update(nms_agnostico=datos["nms_agnostico"], iou_nms=float(iou))
    except (OSError, ValueError, AttributeError) as e:
        print(f"[postproceso] AVISO: {ruta} no es válido ({e}): NMS agnóstico desactivado")
    return config


def nms_agnostico(pred, iou):
    """NMS sin distinguir clase (igual que el notebook): entre cajas con IoU >= iou se queda la de mayor score."""
    n = len(pred["scores"])
    if n == 0:
        return pred
    keep = torchvision.ops.nms(pred["boxes"].float(), pred["scores"].float(), iou)
    return {k: (v[keep] if torch.is_tensor(v) and v.ndim >= 1 and v.shape[0] == n and k != "semantica" else v)
            for k, v in pred.items()}


def postprocesar(pred, config):
    return nms_agnostico(pred, config["iou_nms"]) if config["nms_agnostico"] else pred


# ------------------------ Predictores (adaptados del notebook) ------------------------
def _predictor_rcnn(modelo, con_mascaras=False):
    @torch.no_grad()
    def predecir(img):
        o = modelo([img.to(device)])[0]
        d = {"boxes": o["boxes"].cpu(), "scores": o["scores"].cpu(), "labels": o["labels"].cpu()}
        if con_mascaras:
            d["masks"] = o["masks"].cpu()
        return d
    return predecir


def _componentes(sem, prob):
    """Máscara semántica de U-Net -> cajas (una por región conexa de cada clase)."""
    h, w = sem.shape
    min_area = MIN_AREA_FRAC * h * w
    cajas, scores, labels = [], [], []
    for c in (1, 2):
        m = (sem == c).numpy().astype(np.uint8)
        n, lab, stats, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
        for k in range(1, n):
            x, y, ancho, alto, area = stats[k]
            if area < min_area:
                continue
            cajas.append([x, y, x + ancho, y + alto])
            scores.append(float(prob[c][torch.from_numpy(lab == k)].mean()))
            labels.append(c)
    return (torch.tensor(cajas, dtype=torch.float32).reshape(-1, 4),
            torch.tensor(scores, dtype=torch.float32), torch.tensor(labels, dtype=torch.int64))


def _predictor_unet(modelo):
    @torch.no_grad()
    def predecir(img):
        p = modelo(img.unsqueeze(0).to(device)).softmax(1).cpu()[0]
        sem = p.argmax(0)
        boxes, scores, labels = _componentes(sem, p)
        return {"boxes": boxes, "scores": scores, "labels": labels, "semantica": sem}
    return predecir


def _predictor_yolo(modelo):
    @torch.no_grad()
    def predecir(img):
        r = modelo.predict(img.unsqueeze(0).to(device), conf=0.001, iou=0.6, verbose=False)[0]
        d = {"boxes": r.boxes.xyxy.cpu(), "scores": r.boxes.conf.cpu(), "labels": r.boxes.cls.cpu().long() + 1}
        validas = d["labels"] < NUM_CLASES  # en modo prueba la arquitectura .yaml trae 80 clases
        return {k: v[validas] for k, v in d.items()}
    return predecir


# ------------------------ Preprocesado, diagnóstico y dibujo ------------------------
_transformar = v2.Compose([v2.Resize((IMG_SIZE, IMG_SIZE), antialias=True), v2.ToDtype(torch.float32, scale=True)])


def leer_imagen(datos: bytes):
    """Bytes de la foto -> tensor float CxHxW en [0,1] de IMG_SIZE x IMG_SIZE (como diagnosticar_calle)."""
    img = decode_image(torch.frombuffer(bytearray(datos), dtype=torch.uint8), mode=ImageReadMode.RGB,
                       apply_exif_orientation=True)
    return _transformar(img)


def clasificar_imagen(pred, umbral=UMBRAL_SCORE):
    """Diagnóstico de la calle: 0 = buena, 1 = leve, 2 = severo."""
    validas = pred["labels"][pred["scores"] >= umbral]
    return int(validas.max()) if len(validas) else 0


def obtener_semantica(pred, umbral=UMBRAL_SCORE):
    if "semantica" in pred:
        return pred["semantica"]
    if "masks" in pred:
        masks = pred["masks"][:, 0] if pred["masks"].ndim == 4 else pred["masks"]
        h, w = masks.shape[-2:]
        sem = torch.zeros((h, w), dtype=torch.long)
        for c in (1, 2):
            sel = (pred["labels"] == c) & (pred["scores"] >= umbral)
            if sel.any():
                sem[(masks[sel] > 0.5).any(0)] = c
        return sem
    return None


def dibujar_prediccion(img, pred, umbral=UMBRAL_SCORE):
    """Imagen uint8 con cajas y (si existen) máscaras, igual que en el notebook.

    Cajas y máscaras de Mask R-CNN usan `umbral`; la máscara de U-Net es la semántica completa (como el notebook).
    """
    out = (img * 255).clamp(0, 255).byte()
    sem = obtener_semantica(pred, umbral)
    if sem is not None:
        capas = torch.stack([sem == 1, sem == 2])
        if capas.any():
            out = draw_segmentation_masks(out, capas, alpha=0.45, colors=["yellow", "red"])
    sel = pred["scores"] >= umbral
    if sel.any():
        etiquetas = [f"{CLASES[int(l)]} {s:.2f}" for l, s in zip(pred["labels"][sel], pred["scores"][sel])]
        out = draw_bounding_boxes(out, pred["boxes"][sel], labels=etiquetas,
                                  colors=[COLORES[int(l)] for l in pred["labels"][sel]], width=3)
    return out


def filtrar_detecciones(pred, umbral=UMBRAL_SCORE):
    """Un bache por detección con score >= umbral, ordenados por confianza (mayor primero)."""
    sel = pred["scores"] >= umbral
    boxes, scores, labels = pred["boxes"][sel], pred["scores"][sel], pred["labels"][sel]
    orden = scores.argsort(descending=True)
    return [(CLASES[int(labels[i])], float(scores[i]), [float(v) for v in boxes[i]]) for i in orden]


def a_jpeg(img_uint8) -> bytes:
    return encode_jpeg(img_uint8, quality=90).numpy().tobytes()
