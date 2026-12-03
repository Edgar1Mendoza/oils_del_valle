import json
from datetime import UTC, datetime
from pathlib import Path

import pandas as pd

current_dir = Path(__file__).resolve().parent
json_path = current_dir / "embarques.json"


def parse_datetime(text):
    d = datetime.fromisoformat(text)
    if d.tzinfo is None:
        d = d.replace(tzinfo=UTC)
    return d


def search_event(events, key):
    for event in events:
        if event["event_key"] == key:
            return parse_datetime(event["date"])
    return None


with open(json_path, "r", encoding="utf-8") as file:
    data = json.load(file)

rows = []

for shipment in data["embarques"]:
    for destination in shipment["destino"]:
        appointment = search_event(destination["plan"], "ENTRANCE")
        arrival = search_event(destination["track"], "ENTRANCE")
        departure = search_event(destination["track"], "EXIT")

        minutes = (
            (arrival - appointment).total_seconds() / 60 if arrival and appointment else None
        )
        hours = (departure - arrival).total_seconds() / 3600 if departure and arrival else None

        rows.append(
            {
                "shipment": shipment["embarque"],
                "customer": shipment["cliente"],
                "order": destination["orden"],
                "appointment": appointment,
                "arrival": arrival,
                "departure": departure,
                "minutes": minutes,
                "hours": hours,
            }
        )

df = pd.DataFrame(rows)
print(df)

df.to_csv("embarques.csv")
