from fastapi import APIRouter, HTTPException
from typing import List, Dict, Any
from app.config.data import assets_db

router = APIRouter()

@router.get("/assets", response_model=List[Dict[str, Any]])
def get_assets():
    return assets_db

@router.get("/assets/{asset_id}")
def get_asset(asset_id: str):
    for asset in assets_db:
        if asset["id"] == asset_id:
            return asset
    raise HTTPException(status_code=404, detail="Asset not found")
