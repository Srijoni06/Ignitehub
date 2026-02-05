from fastapi import APIRouter

router = APIRouter()

@router.post("/chat")
def chat(message: str):
    return {
        "reply": "I'm here with you.",
        "emotion": "overwhelm",
        "activity": "dark_visual"
    }
