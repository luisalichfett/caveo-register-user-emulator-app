import os

from fastapi import FastAPI
from database import Base, engine
from routers.users import router as users_router

from dotenv import load_dotenv

load_dotenv()

ENV_TYPE = os.getenv("ENV_TYPE", "dev")

app = FastAPI(
    title="Register User Emulator API",
)

Base.metadata.create_all(bind=engine)

app.include_router(users_router, prefix="/api", tags=["users"])
