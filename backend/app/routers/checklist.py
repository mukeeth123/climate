from fastapi import APIRouter
from pydantic import BaseModel
from typing import List

router = APIRouter()

class ChecklistRequest(BaseModel):
    risk_level: str
    building_type: str

@router.post("/checklist")
def generate_checklist(req: ChecklistRequest):
    return {
        "checklist": [
            "Secure loose equipment",
            "Verify backup power supply",
            "Alert emergency response team"
        ]
    }
