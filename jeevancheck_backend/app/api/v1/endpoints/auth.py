from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.config import Settings, get_settings
from app.core.security import AuthenticatedUser, get_current_user, verify_firebase_token
from app.database.session import get_db
from app.models.db_models import UserModel
from app.schemas.contracts import AuthVerifyRequest, AuthVerifyResponse

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/verify", response_model=AuthVerifyResponse)
def verify_auth_token(
    body: AuthVerifyRequest,
    settings: Settings = Depends(get_settings),
    db: Session = Depends(get_db),
):
    auth_user = verify_firebase_token(body.id_token, settings)
    user = db.get(UserModel, auth_user.uid)
    if user is None:
        user = UserModel(
            id=auth_user.uid,
            email=auth_user.email,
            name=auth_user.name,
        )
        db.add(user)
        db.commit()
    return AuthVerifyResponse(
        uid=auth_user.uid,
        email=auth_user.email,
        name=auth_user.name,
        verified=True,
    )


@router.post("/logout")
def logout(_: AuthenticatedUser = Depends(get_current_user)):
    return {"status": "logged_out"}
