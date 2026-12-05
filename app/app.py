"""App simple para el laboratorio de CI/CD (Programacion V - Modulo 8)."""
import os
from datetime import datetime, timezone

from flask import Flask, jsonify

app = Flask(__name__)
VERSION = os.getenv("APP_VERSION", "local")


@app.route("/")
def inicio():
    return jsonify(
        mensaje="Hola desde ECS Fargate, desplegado con GitHub Actions",
        version=VERSION,
        hora=datetime.now(timezone.utc).isoformat(),
    )


@app.route("/health")
def health():
    return jsonify(status="ok")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
