from fastapi import APIRouter
from pydantic import BaseModel
from typing import List, Dict, Any
from app.agent.planner import run_planner

router = APIRouter()

class CopilotRequest(BaseModel):
    query: str
    chat_history: List[Dict[str, Any]] = []

@router.post("/copilot")
def run_copilot(req: CopilotRequest):
    result = run_planner(req.query, req.chat_history)
    return result
