from fastapi import FastAPI
import os
import logging
from prometheus_fastapi_instrumentator import Instrumentator

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="Atlas Payment Service")

# Prometheus metrics
Instrumentator().instrument(app).expose(app)

# Environment variables (hazır olsun, ileride kullanılabilir)
COUCHBASE_HOST = os.getenv("COUCHBASE_HOST", "couchbase://atlas-couchbase")
COUCHBASE_USER = os.getenv("COUCHBASE_USERNAME", "admin")
COUCHBASE_PASS = os.getenv("COUCHBASE_PASSWORD", "admin123")
COUCHBASE_BUCKET = os.getenv("COUCHBASE_BUCKET", "atlas_payments")
RABBITMQ_URL = os.getenv("RABBITMQ_URL", "amqp://atlas:atlas123@atlas-rabbitmq:5672/")

@app.get("/health")
async def health_check():
    return {
        "status": "healthy", 
        "service": "payment-service",
        "bucket": COUCHBASE_BUCKET
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8003)
