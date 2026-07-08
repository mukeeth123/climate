from dotenv import load_dotenv
load_dotenv()

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routers import copilot, assets, health, risk, checklist, loss

app = FastAPI(
    title="Resilience Copilot API",
    description="Backend API for AI-powered Climate Risk Decision Assistant",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router)
app.include_router(assets.router)
app.include_router(copilot.router)
app.include_router(risk.router)
app.include_router(checklist.router)
app.include_router(loss.router)

@app.get("/")
def read_root():
    return {"message": "Welcome to Resilience Copilot API"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
