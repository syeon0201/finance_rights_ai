from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .api import router
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(
    title="Finance Rights AI",
    description="금융 소비자 권익 보호를 위한 AI 챗봇 API",
    version="1.0.0"
)

from fastapi.middleware.cors import CORSMiddleware

origins = [
    "http://localhost:8080",
    "http://127.0.0.1:8080",
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def root():
    return {
        "message": "Finance Rights AI API is running!",
        "version": "1.0.0",
        "description": "금융 소비자 권익 보호 챗봇 API"
    }

app.include_router(router, prefix="/api/v1")