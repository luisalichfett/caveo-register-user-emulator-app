import os
from dotenv import load_dotenv
from pathlib import Path

from fastapi import FastAPI
from database import Base, engine
from routers.users import router as users_router

ROOT_DIR = Path(__file__).resolve().parents[2]

ENV_PATH = ROOT_DIR / ".env"

load_dotenv(dotenv_path=ENV_PATH)

ENV_TYPE = os.getenv("ENV_TYPE", "dev")

app = FastAPI(
    title="Register User Emulator API",
)

Base.metadata.create_all(bind=engine)

app.include_router(users_router, prefix="/api", tags=["users"])
