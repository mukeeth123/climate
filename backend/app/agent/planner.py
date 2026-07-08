import os
import json
from typing import Dict, Any, List
from typing_extensions import TypedDict
from langchain_groq import ChatGroq
from langchain_core.messages import HumanMessage, SystemMessage, AIMessage
from langgraph.graph import StateGraph, START, END

from app.config.data import assets_db
from app.tools.functions import (
    get_weather, calculate_risk_score, estimate_loss,
    generate_checklist, generate_business_impact
)
from app.schemas.models import ToolResults

model_name = os.environ.get("GROQ_MODEL", "llama-3.3-70b-versatile")
try:
    llm = ChatGroq(model=model_name, temperature=0, model_kwargs={"response_format": {"type": "json_object"}})
except Exception as e:
    llm = None

class AgentState(TypedDict):
    query: str
    chat_history: List[Dict[str, Any]]
    asset: Dict[str, Any]
    tool_results: Dict[str, Any]
    final_response: Dict[str, Any]
    error: str

def find_asset_node(state: AgentState):
    query = state["query"].lower()
    found_asset = None
    for a in assets_db:
        if a["location"].lower() in query or a["name"].lower() in query:
            found_asset = a
            break
    
    if not found_asset and llm:
        try:
            resp = llm.invoke([
                SystemMessage(content="Extract the city or location name from the user's query. Respond with ONLY a JSON object: {\"location\": \"CityName\"}. If no city is found, return {\"location\": \"Unknown\"}."),
                HumanMessage(content=query)
            ])
            loc_data = json.loads(resp.content)
            loc = loc_data.get("location", "Unknown")
            if loc.lower() != "unknown":
                found_asset = {
                    "id": "custom-location",
                    "name": f"{loc} (Custom Location)",
                    "location": loc,
                    "employees": 0,
                    "inventory_value": 0,
                    "building_type": "General",
                    "current_risk_level": "Unknown"
                }
        except Exception:
            pass

    if not found_asset:
        found_asset = assets_db[0]
        
    return {"asset": found_asset}

def tools_node(state: AgentState):
    asset = state["asset"]
    
    weather = get_weather(asset["location"])
    risk_score = calculate_risk_score(weather, asset)
    estimated_loss = estimate_loss(asset.get("inventory_value", 0), risk_score)
    checklist = generate_checklist(risk_score, asset.get("building_type", ""))
    impact = generate_business_impact(asset, risk_score)
    
    results = ToolResults(
        asset_name=asset["name"],
        location=asset["location"],
        weather=weather,
        risk_score=risk_score,
        estimated_loss=estimated_loss,
        checklist=checklist,
        business_impact=impact
    )
    
    return {"tool_results": results.dict()}

def llm_node(state: AgentState):
    if not llm:
        return {"error": "Groq API Key not found or LLM init failed"}
    
    results_json = json.dumps(state["tool_results"], indent=2)
    
    SYSTEM_PROMPT = f"""You are ClimateGuard Copilot, an intelligent and conversational physical climate risk assistant.

You have access to the following live tool data for the location mentioned:
{results_json}

INSTRUCTIONS:
1. You are conversational. If the user is asking about a location but you do not have enough details (e.g. building type, inventory value, asset name), you SHOULD ask them follow-up questions to gather this information before generating a final report.
2. If you are just asking a clarifying question or responding conversationally, return a JSON object with a single key:
   - "message": "Your conversational response here"
3. If the user has provided enough information OR explicitly asks to generate a report, generate a full JSON risk report containing the following keys:
   - "overall_risk_summary": "A brief summary of the risk"
   - "business_impact": "The business impact string"
   - "key_findings": ["Finding 1", "Finding 2"]
   - "recommended_actions": ["Action 1", "Action 2"]
   - "explanation": "Detailed explanation"
   - "message": "I have generated the report for you."

OUTPUT FORMAT:
You MUST always respond in valid JSON format.
"""
    
    messages = [SystemMessage(content=SYSTEM_PROMPT)]
    
    # Inject chat history
    for msg in state.get("chat_history", []):
        role = msg.get("role")
        text = msg.get("text", "")
        if role == "user":
            messages.append(HumanMessage(content=text))
        elif role == "assistant":
            messages.append(AIMessage(content=text))
            
    # The final query is already in history, but if not we can add it
    if not messages or (messages[-1].content != state["query"]):
        messages.append(HumanMessage(content=state["query"]))
    
    try:
        response = llm.invoke(messages)
        final_output = json.loads(response.content)
        return {"final_response": final_output}
    except Exception as e:
        return {"error": str(e)}

workflow = StateGraph(AgentState)
workflow.add_node("find_asset", find_asset_node)
workflow.add_node("execute_tools", tools_node)
workflow.add_node("call_llm", llm_node)

workflow.add_edge(START, "find_asset")
workflow.add_edge("find_asset", "execute_tools")
workflow.add_edge("execute_tools", "call_llm")
workflow.add_edge("call_llm", END)

app_graph = workflow.compile()

def run_planner(query: str, chat_history: List[Dict[str, Any]] = None):
    initial_state = {"query": query, "chat_history": chat_history or []}
    result = app_graph.invoke(initial_state)
    
    if result.get("error"):
        return {
            "status": "error",
            "message": result["error"],
            "response": {
                "message": "Error calling AI provider.",
            }
        }
    
    return {
        "status": "success",
        "response": result.get("final_response", {})
    }
