from fastapi import APIRouter
from pydantic import BaseModel

router = APIRouter()

class LossRequest(BaseModel):
    inventory_value: float
    risk_score: int

@router.post("/loss")
def estimate_loss(req: LossRequest):
    # Mock loss estimation: risk_score % of inventory value
    estimated_loss = req.inventory_value * (req.risk_score / 100.0)
    return {
        "estimated_financial_loss": estimated_loss
    }
