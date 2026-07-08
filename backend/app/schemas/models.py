from typing import List, Dict, Any
from pydantic import BaseModel

class ToolResults(BaseModel):
    asset_name: str
    location: str
    weather: Dict[str, Any]
    risk_score: int
    estimated_loss: float
    checklist: List[str]
    business_impact: str

class FinalOutput(BaseModel):
    overall_risk_summary: str
    key_findings: List[str]
    recommended_actions: List[str]
    business_impact: str
    explanation: str
