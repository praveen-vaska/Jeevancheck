from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import AppError
from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import NotificationModel
from app.schemas.contracts import NotificationOut

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.get("", response_model=list[NotificationOut])
def list_notifications(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    rows = db.scalars(
        select(NotificationModel)
        .where(NotificationModel.user_id == auth_user.uid)
        .order_by(NotificationModel.created_at.desc())
    ).all()
    return [
        NotificationOut(
            id=r.id,
            title=r.title,
            message=r.message,
            notice_type=r.notice_type,
            is_read=r.is_read,
            created_at=r.created_at,
        )
        for r in rows
    ]


@router.put("/{notification_id}/read", response_model=NotificationOut)
def mark_notification_read(
    notification_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    row = db.get(NotificationModel, notification_id)
    if row is None or row.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="notification_not_found",
            message="Notification not found.",
        )
    row.is_read = True
    db.commit()
    db.refresh(row)
    return NotificationOut(
        id=row.id,
        title=row.title,
        message=row.message,
        notice_type=row.notice_type,
        is_read=row.is_read,
        created_at=row.created_at,
    )
