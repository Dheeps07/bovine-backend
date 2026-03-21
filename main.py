from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List
import torch
import torch.nn as nn
import torchvision.models as models
import albumentations as A
from albumentations.pytorch import ToTensorV2
import cv2
import numpy as np
import os
import gdown
from pathlib import Path

app = FastAPI(title="Bovine Analysis API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Config ────────────────────────────────────────────────────
DEVICE     = torch.device('cpu')
IMAGE_SIZE = 224
MODEL_DIR  = Path("models")
MODEL_DIR.mkdir(exist_ok=True)

BREED_MODEL_PATH = MODEL_DIR / "breed_best.pth"
LSD_MODEL_PATH   = MODEL_DIR / "lsd_best.pth"

# ── Google Drive model IDs ────────────────────────────────────
BREED_MODEL_GDRIVE_ID = os.getenv("BREED_MODEL_ID", "1qBDRSr2TRdOMnpgnhm1fIanoXZAlB7m9")
LSD_MODEL_GDRIVE_ID   = os.getenv("LSD_MODEL_ID",   "1OZw6zTm5WjYceoR1phisy-0jpE92W5xr")

BREED_CLASSES = [
    'Brown_Swiss', 'Deoni', 'Gir', 'Holstein_Friesian',
    'Jaffrabadi', 'Kangayam', 'Kankrej', 'Khillari',
    'Murrah', 'Pandharpuri', 'Sahiwal', 'Toda'
]
LSD_CLASSES   = ['Lumpy Skin', 'Normal Skin']
LSD_THRESHOLD = 0.30

BREED_METADATA = {
    'Brown_Swiss'       : {'type': 'Cow',     'origin': 'Foreign'},
    'Deoni'             : {'type': 'Cow',     'origin': 'Native'},
    'Gir'               : {'type': 'Cow',     'origin': 'Native'},
    'Holstein_Friesian' : {'type': 'Cow',     'origin': 'Foreign'},
    'Jaffrabadi'        : {'type': 'Buffalo', 'origin': 'Native'},
    'Kangayam'          : {'type': 'Cow',     'origin': 'Native'},
    'Kankrej'           : {'type': 'Cow',     'origin': 'Native'},
    'Khillari'          : {'type': 'Cow',     'origin': 'Native'},
    'Murrah'            : {'type': 'Buffalo', 'origin': 'Native'},
    'Pandharpuri'       : {'type': 'Buffalo', 'origin': 'Native'},
    'Sahiwal'           : {'type': 'Cow',     'origin': 'Native'},
    'Toda'              : {'type': 'Cow',     'origin': 'Native'},
}

# ── Download models ───────────────────────────────────────────
def download_models():
    if not BREED_MODEL_PATH.exists():
        print("📥 Downloading breed model...")
        gdown.download(
            id     = BREED_MODEL_GDRIVE_ID,
            output = str(BREED_MODEL_PATH),
            quiet  = False,
            fuzzy  = True
        )
    if not LSD_MODEL_PATH.exists():
        print("📥 Downloading LSD model...")
        gdown.download(
            id     = LSD_MODEL_GDRIVE_ID,
            output = str(LSD_MODEL_PATH),
            quiet  = False,
            fuzzy  = True
        )

    # Verify files actually downloaded
    if not BREED_MODEL_PATH.exists():
        raise RuntimeError("Breed model download failed — check Google Drive permissions!")
    if not LSD_MODEL_PATH.exists():
        raise RuntimeError("LSD model download failed — check Google Drive permissions!")

    print("✅ Models ready")

# ── Build model ───────────────────────────────────────────────
def build_model(num_classes, dropout=0.3):
    m = models.efficientnet_b2(weights=None)
    in_f = m.classifier[1].in_features
    m.classifier = nn.Sequential(
        nn.Dropout(dropout),
        nn.Linear(in_f, num_classes)
    )
    return m

# ── Load models ───────────────────────────────────────────────
breed_model = None
lsd_model   = None

def load_models():
    global breed_model, lsd_model
    download_models()

    print("🔧 Loading breed model...")
    breed_model = build_model(len(BREED_CLASSES), dropout=0.3)
    breed_model.load_state_dict(
        torch.load(BREED_MODEL_PATH, map_location=DEVICE)
    )
    breed_model.to(DEVICE)
    breed_model.eval()

    print("🔧 Loading LSD model...")
    lsd_model = build_model(len(LSD_CLASSES), dropout=0.4)
    lsd_model.load_state_dict(
        torch.load(LSD_MODEL_PATH, map_location=DEVICE)
    )
    lsd_model.to(DEVICE)
    lsd_model.eval()

    print("✅ Both models loaded and ready")

# ── Transform ─────────────────────────────────────────────────
transform = A.Compose([
    A.Resize(IMAGE_SIZE, IMAGE_SIZE),
    A.Normalize(mean=[0.485, 0.456, 0.406],
                std=[0.229, 0.224, 0.225]),
    ToTensorV2(),
])

# ── Schemas ───────────────────────────────────────────────────
class BreedPrediction(BaseModel):
    breed:      str
    confidence: float

class PredictionResponse(BaseModel):
    animal_type:  str
    origin:       str
    breed:        str
    breed_conf:   float
    top3_breeds:  List[BreedPrediction]
    lsd_result:   str
    lsd_conf:     float
    lsd_detected: bool

# ── Startup ───────────────────────────────────────────────────
@app.on_event("startup")
async def startup():
    load_models()

# ── Routes ────────────────────────────────────────────────────
@app.get("/health")
def health():
    return {
        "status":        "ok",
        "breed_classes": BREED_CLASSES,
        "lsd_classes":   LSD_CLASSES,
    }

@app.post("/predict", response_model=PredictionResponse)
async def predict(file: UploadFile = File(...)):
    contents = await file.read()
    nparr    = np.frombuffer(contents, np.uint8)
    img      = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

    if img is None:
        raise HTTPException(status_code=400, detail="Invalid image")

    img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
    tensor  = transform(image=img_rgb)['image'].unsqueeze(0).to(DEVICE)

    with torch.no_grad():
        # ── Breed ─────────────────────────────────────────────
        breed_probs = torch.softmax(
            breed_model(tensor), dim=1
        )[0].cpu().numpy()

        breed_idx  = int(breed_probs.argmax())
        breed_name = BREED_CLASSES[breed_idx]
        breed_conf = round(float(breed_probs[breed_idx] * 100), 2)
        meta       = BREED_METADATA.get(
            breed_name, {'type': 'Unknown', 'origin': 'Unknown'}
        )
        top3 = [
            BreedPrediction(
                breed      = BREED_CLASSES[i],
                confidence = round(float(breed_probs[i] * 100), 2)
            )
            for i in breed_probs.argsort()[::-1][:3]
        ]

        # ── LSD ───────────────────────────────────────────────
        lsd_probs  = torch.softmax(
            lsd_model(tensor), dim=1
        )[0].cpu().numpy()

        lumpy_idx  = LSD_CLASSES.index('Lumpy Skin')
        lumpy_prob = float(lsd_probs[lumpy_idx])
        detected   = lumpy_prob >= LSD_THRESHOLD
        lsd_result = 'Lumpy Skin Detected' if detected else 'Normal Skin'
        lsd_conf   = round(
            (lumpy_prob if detected
             else float(lsd_probs[1 - lumpy_idx])) * 100, 2
        )

    return PredictionResponse(
        animal_type  = meta['type'],
        origin       = meta['origin'],
        breed        = breed_name,
        breed_conf   = breed_conf,
        top3_breeds  = top3,
        lsd_result   = lsd_result,
        lsd_conf     = lsd_conf,
        lsd_detected = detected,
    )