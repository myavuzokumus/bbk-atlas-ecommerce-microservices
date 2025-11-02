from fastapi import FastAPI
import os
import json
import pika
import logging
from datetime import datetime, timedelta
import threading
import time
from couchbase.cluster import Cluster
from couchbase.auth import PasswordAuthenticator
from couchbase.options import ClusterOptions
from couchbase.exceptions import DocumentNotFoundException
from prometheus_fastapi_instrumentator import Instrumentator
from prometheus_client import Counter, Gauge

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="Atlas Catalog Service")

# Prometheus metrics
Instrumentator().instrument(app).expose(app)
stock_decreased_counter = Counter('stock_decreased_total', 'Total stock decreased', ['product_id'])
stock_increased_counter = Counter('stock_increased_total', 'Total stock increased', ['product_id'])
product_stock_gauge = Gauge('product_stock_current', 'Current product stock', ['product_id', 'product_name'])

RABBITMQ_URL = os.getenv("RABBITMQ_URL", "amqp://admin:admin123@atlas-rabbitmq:5672/")
COUCHBASE_HOST = os.getenv("COUCHBASE_HOST", "couchbase://atlas-couchbase")
COUCHBASE_USER = os.getenv("COUCHBASE_USERNAME", "admin")
COUCHBASE_PASS = os.getenv("COUCHBASE_PASSWORD", "admin123")
COUCHBASE_BUCKET = os.getenv("COUCHBASE_BUCKET", "atlas_catalog")

# Couchbase connection
cluster = None
bucket = None
collection = None

# Mock product stock data (initial data)
INITIAL_PRODUCTS = {
    "1": {"name": "iPhone 15 Pro", "stock": 50, "price": 999.99},
    "2": {"name": "MacBook Pro 14", "stock": 25, "price": 1999.99},
    "3": {"name": "Samsung Galaxy S24", "stock": 75, "price": 799.99},
}

def init_couchbase():
    """Couchbase'e bağlan ve initial data'yı yükle (retry ile)"""
    global cluster, bucket, collection
    max_retries = 10
    retry_delay = 5
    
    for attempt in range(max_retries):
        try:
            auth = PasswordAuthenticator(COUCHBASE_USER, COUCHBASE_PASS)
            cluster = Cluster(COUCHBASE_HOST, ClusterOptions(auth))
            
            # Wait for cluster to be ready
            cluster.wait_until_ready(timeout=timedelta(seconds=10))
            
            bucket = cluster.bucket(COUCHBASE_BUCKET)
            collection = bucket.default_collection()
            logger.info(f"Couchbase connected to bucket: {COUCHBASE_BUCKET}")
            
            # Load initial data
            for product_id, product_data in INITIAL_PRODUCTS.items():
                try:
                    collection.get(f"product:{product_id}")
                    logger.info(f"Product {product_id} already exists")
                except DocumentNotFoundException:
                    collection.insert(f"product:{product_id}", product_data)
                    logger.info(f"Inserted product {product_id}")
            return  # Başarılı, fonksiyondan çık
        except Exception as e:
            logger.warning(f"Couchbase connection attempt {attempt + 1}/{max_retries} failed: {e}")
            if attempt < max_retries - 1:
                logger.info(f"Retrying in {retry_delay} seconds...")
                time.sleep(retry_delay)
            else:
                logger.error(f"Couchbase connection failed after {max_retries} attempts")

def consume_cart_events():
    """RabbitMQ'dan cart_events kuyruğunu dinle (retry ile)"""
    max_retries = 10
    retry_delay = 5
    
    for attempt in range(max_retries):
        try:
            connection = pika.BlockingConnection(pika.URLParameters(RABBITMQ_URL))
            channel = connection.channel()
            logger.info("RabbitMQ connection established")
            
            def callback(ch, method, properties, body):
                try:
                    event = json.loads(body)
                    product_id = event.get("product_id")
                    quantity = event.get("quantity", 1)
                    action = event.get("action", "add_to_cart")
                    
                    logger.info(f"Received event: {event}")
                    
                    # Get product from Couchbase and update stock
                    if collection:
                        try:
                            product_key = f"product:{product_id}"
                            result = collection.get(product_key)
                            product = result.content_as[dict]
                            
                            old_stock = product["stock"]
                            
                            if action == "remove_from_cart":
                                # Add stock back
                                product["stock"] = old_stock + quantity
                                logger.info(f"Stock INCREASED: {product_id} from {old_stock} to {product['stock']} (added {quantity})")
                                stock_increased_counter.labels(product_id=product_id).inc(quantity)
                            else:
                                # Decrease stock (add_to_cart)
                                product["stock"] = max(0, old_stock - quantity)
                                logger.info(f"Stock DECREASED: {product_id} from {old_stock} to {product['stock']} (removed {quantity})")
                                stock_decreased_counter.labels(product_id=product_id).inc(quantity)
                            
                            collection.replace(product_key, product)
                            product_stock_gauge.labels(product_id=product_id, product_name=product.get("name", "Unknown")).set(product["stock"])
                        except DocumentNotFoundException:
                            logger.warning(f"Product {product_id} not found in Couchbase")
                        except Exception as e:
                            logger.error(f"Couchbase update failed: {e}")
                    
                    ch.basic_ack(delivery_tag=method.delivery_tag)
                except Exception as e:
                    logger.error(f"Error processing event: {e}")
        
            channel.basic_consume(queue='cart_events', on_message_callback=callback)
            logger.info("Catalog service listening for cart events...")
            channel.start_consuming()
            return  # Başarılı, fonksiyondan çık
        except Exception as e:
            logger.warning(f"RabbitMQ connection attempt {attempt + 1}/{max_retries} failed: {e}")
            if attempt < max_retries - 1:
                logger.info(f"Retrying in {retry_delay} seconds...")
                time.sleep(retry_delay)
            else:
                logger.error(f"RabbitMQ connection failed after {max_retries} attempts")

# Start RabbitMQ consumer in background
def start_consumer():
    consumer_thread = threading.Thread(target=consume_cart_events, daemon=True)
    consumer_thread.start()

@app.on_event("startup")
async def startup_event():
    init_couchbase()
    start_consumer()

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "catalog-service"}

@app.get("/api/catalog/stock/{product_id}")
async def get_stock(product_id: str):
    """Get product stock information"""
    if collection:
        try:
            product_key = f"product:{product_id}"
            result = collection.get(product_key)
            product = result.content_as[dict]
            return {"name": product["name"], "stock": product["stock"]}
        except DocumentNotFoundException:
            return {"error": "Product not found"}
        except Exception as e:
            logger.error(f"Error getting stock: {e}")
    
    # Fallback to mock data
    if product_id in INITIAL_PRODUCTS:
        return {"name": INITIAL_PRODUCTS[product_id]["name"], "stock": INITIAL_PRODUCTS[product_id]["stock"]}
    return {"error": "Product not found"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8002)
