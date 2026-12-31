from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from prometheus_fastapi_instrumentator import Instrumentator
import os
import socket

app = FastAPI(title="DevOps Deployment Dashboard")
Instrumentator().instrument(app).expose(app)
@app.get("/", response_class=HTMLResponse)
def home():
    return """
    <html>
    <head>
        <title>DevOps Dashboard</title>
        <style>
            body {
                font-family: Arial;
                background: #0f172a;
                color: white;
                text-align: center;
                padding: 60px;
            }
            .card {
                background: #1e293b;
                padding: 30px;
                border-radius: 12px;
                max-width: 600px;
                margin: auto;
            }
            .status { color: #4ade80; }
        </style>
    </head>
    <body>
        <div class="card">
            <h1>DevOps CI/CD Project</h1>
            <h2 class="status">Deployment Successful</h2>
            <p>Jenkins | Docker | AWS | Terraform</p>
            <p id="details">Loading...</p>
        </div>
        <script>
            fetch('/api/info')
                .then(res => res.json())
                .then(data => {
                    document.getElementById('details').textContent =
                        'Version: ' + data.version +
                        ' | Environment: ' + data.environment;
                });
        </script>
    </body>
    </html>
    """

@app.get("/health")
def health():
    return {"status": "healthy"}

@app.get("/api/info")
def info():
    return {
        "application": "DevOps Dashboard",
        "version": os.getenv("APP_VERSION", "1.0.0"),
        "environment": os.getenv("APP_ENV", "development"),
        "hostname": socket.gethostname()
    }
