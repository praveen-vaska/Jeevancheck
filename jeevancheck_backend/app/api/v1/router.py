from fastapi import APIRouter

from app.api.v1.endpoints import (
    analysis,
    auth,
    complaints,
    health_profiles,
    ingredients,
    notifications,
    products,
    saved_products,
    scans,
    users,
)

api_router = APIRouter()
api_router.include_router(auth.router)
api_router.include_router(users.router)
api_router.include_router(health_profiles.router)
api_router.include_router(products.router)
api_router.include_router(scans.router)
api_router.include_router(analysis.router)
api_router.include_router(ingredients.router)
api_router.include_router(saved_products.router)
api_router.include_router(complaints.router)
api_router.include_router(notifications.router)
