import os
from dataclasses import dataclass
from fastapi import Depends, Header, status
import firebase_admin
from firebase_admin import auth as firebase_auth, credentials

from app.core.config import Settings, get_settings
from app.core.exceptions import AppError

_firebase_initialized = False


@dataclass
class AuthenticatedUser:
    uid: str
    email: str = ""
    name: str = "JeevanCheck User"


def _ensure_firebase(settings: Settings) -> bool:
    global _firebase_initialized
    if _firebase_initialized:
        return True
    cred_path = settings.firebase_credentials_path
    if cred_path and os.path.exists(cred_path):
        if not firebase_admin._apps:
            firebase_admin.initialize_app(credentials.Certificate(cred_path))
        _firebase_initialized = True
        return True
    return False


def verify_firebase_token(
    token: str, settings: Settings
) -> AuthenticatedUser:
    if _ensure_firebase(settings):
        try:
            decoded = firebase_auth.verify_id_token(token)
            return AuthenticatedUser(
                uid=decoded["uid"],
                email=decoded.get("email", ""),
                name=decoded.get("name", "JeevanCheck User"),
            )
        except Exception as exc:
            raise AppError(
                status_code=status.HTTP_401_UNAUTHORIZED,
                code="invalid_token",
                message="Invalid or expired Firebase authentication token.",
            ) from exc

    if settings.allow_dev_bearer_bypass and settings.app_env == "development":
        if token.startswith("local_session_"):
            uid = token.removeprefix("local_session_") or "dev_user"
            return AuthenticatedUser(uid=uid, email="dev@jeevancheck.local")
        return AuthenticatedUser(uid=f"dev_{abs(hash(token)) % 100000}")

    raise AppError(
        status_code=status.HTTP_401_UNAUTHORIZED,
        code="auth_unavailable",
        message="Authentication verification is not configured.",
    )


async def get_current_user(
    authorization: str | None = Header(default=None),
    settings: Settings = Depends(get_settings),
) -> AuthenticatedUser:
    if not authorization or not authorization.startswith("Bearer "):
        raise AppError(
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="missing_authorization",
            message="Missing Bearer authentication token.",
        )
    token = authorization.removeprefix("Bearer ").strip()
    if not token:
        raise AppError(
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="empty_token",
            message="Empty authentication token.",
        )
    return verify_firebase_token(token, settings)
