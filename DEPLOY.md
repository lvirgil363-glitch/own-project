# Recomovie Deployment Guide

## What Is Ready

This project can be deployed as a Python web service.

Runtime files:

- `app.py` - Python backend and static file server
- `web/` - frontend HTML, CSS, JavaScript, and assets
- `backend_recommendation_system_complete.sql` - seed data loaded by the backend
- `requirements.txt` - runtime dependency file
- `Procfile` - generic web service start command
- `render.yaml` - Render blueprint configuration
- `.python-version` - Python runtime version

## Render Deployment

1. Push this folder to a GitHub repository.
2. Open Render and create a new Web Service from the repository.
3. Use these settings:
   - Environment: `Python`
   - Build Command: `pip install -r requirements.txt`
   - Start Command: `python app.py`
4. Deploy.

The app reads the cloud `PORT` environment variable and listens on `0.0.0.0`, so it can receive public traffic.

## Important Note

The current deployed version is suitable for demo and course presentation. User actions such as ratings and favorites are stored in server memory during runtime. If the server restarts, these runtime actions reset to the SQL seed data.

For a production version, connect the backend to a persistent PostgreSQL or MySQL database and write user behavior, ratings, and profile updates directly into database tables.
