# Aceites del Valle

Practice interview project using fictional data from an ERP system. It includes SQL queries
for analyzing accounting entries and a Python script for processing shipment data.

## Contents

- `challenge_interview.sql`: ERP table definitions, sample data, and queries for
  identifying changes, duplicates, deletions, and current totals.
- `embarques.json`: Shipment, destination, and tracking event data.
- `embarques.py`: Reads the JSON and calculates appointment, arrival, and departure times.

## Requirements

- Python 3
- pandas

You can install pandas in a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install pandas
```

## Usage

### SQL queries

Open `challenge_interview.sql` in SQLite, PostgreSQL, or SQL Server and run the table
creation and insertion statements before running the queries.

### Shipment processing

Run the script from the project root:

```bash
python embarques.py
```

The program generates `embarques.csv` with each shipment and destination, the
appointment, arrival, and departure dates, the minutes between appointment and
arrival, and the hours between arrival and departure.
