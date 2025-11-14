import re
from typing import Annotated
from sqlalchemy.orm import Session
from fastapi import APIRouter, Depends, HTTPException, Path, Query
from starlette import status
from pydantic import BaseModel, Field, field_validator
from models.users import Users
from database import SessionLocal
from passlib.context import CryptContext


router = APIRouter()

bcrypt_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

EMAIL_REGEX = re.compile(r"^[^@]+@[^@]+\.[^@]+$")


class CreateUserRequest(BaseModel):
    email: str = Field(min_length=5, max_length=50)
    first_name: str = Field(min_length=1, max_length=50)
    last_name: str = Field(min_length=1, max_length=50)
    password: str = Field(min_length=6, max_length=10)

    @field_validator("email")
    def validate_email(cls, v):
        if not EMAIL_REGEX.match(v):
            raise ValueError("Invalid email format")
        return v


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


db_dependency = Annotated[Session, Depends(get_db)]


def authenticate_user(email: str, password: str, db: Session):
    user = db.query(Users).filter(Users.email == email).first()
    if not user:
        return False
    if not bcrypt_context.verify(password, user.hashed_password):
        return False
    return user


@router.get("/users", status_code=status.HTTP_200_OK)
async def read_users(
    db: db_dependency,
    email: str | None = Query(default=None, min_length=5),
):
    if email:
        user = db.query(Users).filter(Users.email == email).first()
        if user is None:
            raise HTTPException(status_code=404, detail="User not found.")
        return user

    return db.query(Users).all()


@router.get("/users/{id}", status_code=status.HTTP_200_OK)
async def get_user_by_id(db: db_dependency, id: int = Path(gt=0)):
    users_model = db.query(Users).filter(Users.id == id).first()
    if users_model is not None:
        return users_model
    raise HTTPException(status_code=404, detail="User not found.")


@router.post("/users/register", status_code=status.HTTP_201_CREATED)
async def create_user(db: db_dependency, create_user_request: CreateUserRequest):
    user_model = (
        db.query(Users).filter(Users.email == create_user_request.email).first()
    )

    if user_model is not None:
        raise HTTPException(status_code=400, detail="User already exists.")

    create_user_model = Users(
        email=create_user_request.email,
        first_name=create_user_request.first_name,
        last_name=create_user_request.last_name,
        hashed_password=bcrypt_context.hash(create_user_request.password),
        is_active=True,
    )

    db.add(create_user_model)
    db.commit()
    db.refresh(create_user_model)

    return create_user_model
