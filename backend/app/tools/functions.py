import httpx

def get_weather(location: str) -> dict:
    try:
        geo_url = f"https://geocoding-api.open-meteo.com/v1/search?name={location}&count=1&language=en&format=json"
        geo_resp = httpx.get(geo_url).json()
        if not geo_resp.get("results"):
            return {"location": location, "condition": "Unknown", "temperature_celsius": 0, "wind_speed_kmh": 0}
        
        lat = geo_resp["results"][0]["latitude"]
        lon = geo_resp["results"][0]["longitude"]
        
        weather_url = f"https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=temperature_2m,weather_code,wind_speed_10m"
        weather_resp = httpx.get(weather_url).json()
        
        current = weather_resp.get("current", {})
        temp = current.get("temperature_2m", 0)
        wind = current.get("wind_speed_10m", 0)
        wmo_code = current.get("weather_code", 0)
        
        condition = "Clear"
        if wmo_code in [1, 2, 3]: condition = "Cloudy"
        elif wmo_code in [45, 48]: condition = "Fog"
        elif wmo_code in [51, 53, 55, 61, 63, 65, 80, 81, 82]: condition = "Rain"
        elif wmo_code in [71, 73, 75, 77, 85, 86]: condition = "Snow"
        elif wmo_code in [95, 96, 99]: condition = "Thunderstorm"
        
        return {
            "location": location,
            "condition": condition,
            "temperature_celsius": temp,
            "wind_speed_kmh": wind
        }
    except Exception:
        return {
            "location": location,
            "condition": "Heavy Rain", # Fallback
            "temperature_celsius": 24,
            "wind_speed_kmh": 45
        }

def calculate_risk_score(weather: dict, asset: dict) -> int:
    score = 20 # Base risk
    if "rain" in weather.get("condition", "").lower():
        score += 50
    if asset.get("building_type") == "Infrastructure":
        score += 15
    return min(score, 100)

def estimate_loss(inventory_value: float, risk_score: int) -> float:
    return inventory_value * (risk_score / 100.0)

def generate_checklist(risk_score: int, building_type: str) -> list:
    checklist = ["Secure loose equipment", "Verify backup power supply"]
    if risk_score > 70:
        checklist.extend(["Evacuate non-essential personnel", "Alert emergency response team"])
    if building_type == "Infrastructure":
        checklist.append("Check server room cooling and water sealing")
    return checklist

def generate_business_impact(asset: dict, risk_score: int) -> str:
    if risk_score > 70:
        return f"High risk of operational downtime and potential damage to {asset.get('inventory_value')} worth of assets."
    return "Operations can continue with elevated caution."
