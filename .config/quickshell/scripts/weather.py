#!/usr/bin/env python3
"""Weather for the desktop widget (Open-Meteo, no API key).
Location: set CITY below (e.g. "Medellín"), or leave empty to detect it from your IP
(cached for a day). Prints one JSON line."""
import json, os, sys, time, urllib.request, urllib.parse
from datetime import date

CITY = ""          # e.g. "Bogotá" — empty = auto-detect from IP
CACHE = os.path.expanduser("~/.cache/quickshell")
os.makedirs(CACHE, exist_ok=True)

def get(url):
    with urllib.request.urlopen(url, timeout=8) as r:
        return json.load(r)

def location():
    f = os.path.join(CACHE, "location.json")
    if os.path.exists(f) and time.time() - os.path.getmtime(f) < 86400:
        loc = json.load(open(f))
        if loc.get("query") == CITY:
            return loc
    if CITY:
        g = get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + urllib.parse.quote(CITY))["results"][0]
        loc = {"lat": g["latitude"], "lon": g["longitude"], "name": g["name"]}
    else:
        g = get("https://ipinfo.io/json")
        lat, lon = g["loc"].split(",")
        loc = {"lat": float(lat), "lon": float(lon), "name": g.get("city", "")}
    loc["query"] = CITY
    json.dump(loc, open(f, "w"))
    return loc

# WMO weather code -> (text, nerd-font icon)
CODES = {
    0: ("Clear", "󰖙"), 1: ("Mostly clear", "󰖕"), 2: ("Partly cloudy", "󰖕"), 3: ("Overcast", "󰖐"),
    45: ("Fog", "󰖑"), 48: ("Fog", "󰖑"),
    51: ("Drizzle", "󰖗"), 53: ("Drizzle", "󰖗"), 55: ("Drizzle", "󰖗"), 56: ("Freezing drizzle", "󰖗"), 57: ("Freezing drizzle", "󰖗"),
    61: ("Light rain", "󰖗"), 63: ("Rain", "󰖖"), 65: ("Heavy rain", "󰖖"), 66: ("Freezing rain", "󰖖"), 67: ("Freezing rain", "󰖖"),
    71: ("Light snow", "󰖘"), 73: ("Snow", "󰖘"), 75: ("Heavy snow", "󰼶"), 77: ("Snow grains", "󰖘"),
    80: ("Showers", "󰖗"), 81: ("Showers", "󰖖"), 82: ("Heavy showers", "󰖖"),
    85: ("Snow showers", "󰖘"), 86: ("Snow showers", "󰼶"),
    95: ("Thunderstorm", "󰖓"), 96: ("Thunderstorm", "󰖓"), 99: ("Thunderstorm", "󰖓"),
}

try:
    loc = location()
    w = get("https://api.open-meteo.com/v1/forecast?" + urllib.parse.urlencode({
        "latitude": loc["lat"], "longitude": loc["lon"], "timezone": "auto", "forecast_days": 4,
        "current": "temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day",
        "daily": "weather_code,temperature_2m_max,temperature_2m_min",
    }))
    c = w["current"]
    text, icon = CODES.get(c["weather_code"], ("—", "󰖐"))
    if c["weather_code"] in (0, 1) and not c["is_day"]:
        icon = "󰖔"
    days = []
    d = w["daily"]
    for i in range(1, 4):
        days.append({
            "name": date.fromisoformat(d["time"][i]).strftime("%a"),
            "max": round(d["temperature_2m_max"][i]),
            "min": round(d["temperature_2m_min"][i]),
            "icon": CODES.get(d["weather_code"][i], ("", "󰖐"))[1],
        })
    print(json.dumps({
        "ok": True, "city": loc["name"], "temp": round(c["temperature_2m"]),
        "feels": round(c["apparent_temperature"]), "humidity": c["relative_humidity_2m"],
        "text": text, "icon": icon, "days": days,
    }))
except Exception as e:
    print(json.dumps({"ok": False, "error": str(e)}))
