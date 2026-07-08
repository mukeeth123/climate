from fastapi import APIRouter
from pydantic import BaseModel
from typing import Dict, Any

router = APIRouter()

class RiskRequest(BaseModel):
    asset_id: str
    weather_condition: str

@router.post("/risk")
def calculate_risk(req: RiskRequest):
    # Mock risk calculation
    return {
        "asset_id": req.asset_id,
        "risk_score": 75 if "rain" in req.weather_condition.lower() else 20,
        "priority_level": "High" if "rain" in req.weather_condition.lower() else "Low"
    }
