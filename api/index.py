from fastapi import FastAPI
import sys
import os

# Add the backend directory to the sys path so imports work correctly
sys.path.append(os.path.join(os.path.dirname(__file__), "..", "backend"))

from app.main import app as original_app

app = FastAPI()

# Mount the original app at /api so it matches Vercel's routing
app.mount("/api", original_app)
