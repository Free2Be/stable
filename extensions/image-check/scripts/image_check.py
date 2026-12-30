"""POST /image-check {"image": "<base64>"} -> {"nsfw": 0..1}. Lets apps hold back unsuitable pictures. Runs on the CPU."""
import base64, io, threading
from fastapi import Body, HTTPException
from PIL import Image
from modules import script_callbacks

MODEL, REV = "Falconsai/nsfw_image_detection", "96cb0d0342c7afb80cab76ecc58b265fa44da256"
_lock, _pipe = threading.Lock(), None

def score(img):
    global _pipe
    with _lock:
        if _pipe is None:
            from transformers import pipeline
            _pipe = pipeline("image-classification", model=MODEL, revision=REV, device="cpu", model_kwargs={"use_safetensors": True})
        return next(r["score"] for r in _pipe(img, top_k=None) if r["label"] == "nsfw")

def register(_, app):
    @app.post("/image-check")
    def image_check(image: str = Body(..., embed=True)):
        try:
            img = Image.open(io.BytesIO(base64.b64decode(image.split(",")[-1]))).convert("RGB").resize((224, 224))
        except Exception:
            raise HTTPException(400, "not a readable image")
        return {"nsfw": round(float(score(img)), 4)}

script_callbacks.on_app_started(register)
