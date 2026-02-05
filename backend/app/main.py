from fastapi import FastAPI
from app.api.chat_routes import router


app = FastAPI()

@app.get("/")
def root():
    return {"status": "backend running"}
