from fastapi import FastAPI
import os
import json
import pika
import logging
import time
from datetime import timedelta
from couchbase.cluster import Cluster
from couchbase.auth import PasswordAuthenticator
from couchbase.options import ClusterOptions
from couchbase.exceptions import DocumentNotFoundException
from prometheus_fastapi_instrumentator import Instrumentator
from prometheus_client import Counter, Gauge

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="Atlas User Service")

# Prometheus metrics
Instrumentator().instrument(app).expose(app)
cart_add_counter = Counter('cart_items_added_total', 'Total items added to cart', ['product_id'])
cart_remove_counter = Counter('cart_items_removed_total', 'Total items removed from cart', ['product_id'])
cart_size_gauge = Gauge('cart_size', 'Current cart size', ['user_id'])

RABBITMQ_URL = os.getenv("RABBITMQ_URL", "amqp://atlas:atlas123@atlas-rabbitmq:5672/")
COUCHBASE_HOST = os.getenv("COUCHBASE_HOST", "couchbase://atlas-couchbase")
COUCHBASE_USER = os.getenv("COUCHBASE_USERNAME", "admin")
COUCHBASE_PASS = os.getenv("COUCHBASE_PASSWORD", "admin123")
COUCHBASE_BUCKET = os.getenv("COUCHBASE_BUCKET", "atlas_users")

# Couchbase bağlantısı
cluster = None
bucket = None
collection = None

def init_couchbase():
    """Couchbase'e bağlan (retry ile)"""
    global cluster, bucket, collection
    max_retries = 10
    retry_delay = 5
    
    for attempt in range(max_retries):
        try:
            auth = PasswordAuthenticator(COUCHBASE_USER, COUCHBASE_PASS)
            cluster = Cluster(COUCHBASE_HOST, ClusterOptions(auth))
            
            # Cluster'ın hazır olmasını bekle
            cluster.wait_until_ready(timedelta(seconds=10))
            
            bucket = cluster.bucket(COUCHBASE_BUCKET)
            collection = bucket.default_collection()
            logger.info(f"Couchbase connected to bucket: {COUCHBASE_BUCKET}")
            return  # Başarılı
        except Exception as e:
            logger.warning(f"Couchbase connection attempt {attempt + 1}/{max_retries} failed: {e}")
            if attempt < max_retries - 1:
                logger.info(f"Retrying in {retry_delay} seconds...")
                time.sleep(retry_delay)
            else:
                logger.error(f"Couchbase connection failed after {max_retries} attempts")

def publish_to_rabbitmq(product_id: str, quantity: int):
    """RabbitMQ'ya cart event gönder (retry ile)"""
    max_retries = 3
    retry_delay = 2
    
    for attempt in range(max_retries):
        try:
            connection = pika.BlockingConnection(pika.URLParameters(RABBITMQ_URL))
            channel = connection.channel()
            
            event = {
                "product_id": product_id,
                "quantity": quantity,
                "action": "add_to_cart"
            }
            
            channel.basic_publish(
                exchange='',
                routing_key='cart_events',
                body=json.dumps(event),
                properties=pika.BasicProperties(delivery_mode=2)
            )
            
            connection.close()
            logger.info(f"Published cart event: {event}")
            return  # Başarılı
        except Exception as e:
            logger.warning(f"RabbitMQ publish attempt {attempt + 1}/{max_retries} failed: {e}")
            if attempt < max_retries - 1:
                time.sleep(retry_delay)
            else:
                logger.error(f"RabbitMQ publish failed after {max_retries} attempts")

@app.on_event("startup")
async def startup_event():
    init_couchbase()

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "user-service"}

@app.post("/api/user/cart/add")
async def add_to_cart(product_id: str, user_id: str = "user_1", quantity: int = 1):
    """Kullanıcının sepetine ürün ekle"""
    try:
        # Mock sepet (Couchbase olmadan)
        cart = {"user_id": user_id, "items": [{"product_id": product_id, "quantity": quantity}]}
        
        # Couchbase'e kaydetmeyi dene (varsa)
        if collection:
            try:
                cart_key = f"cart:{user_id}"
                try:
                    result = collection.get(cart_key)
                    cart = result.content_as[dict]
                    cart["items"].append({"product_id": product_id, "quantity": quantity})
                except DocumentNotFoundException:
                    pass
                collection.upsert(cart_key, cart)
                logger.info(f"Cart saved to Couchbase: {cart_key}")
            except Exception as e:
                logger.warning(f"Couchbase save failed, using mock: {e}")
        
        # RabbitMQ'ya event gönder (catalog stok düşürsün)
        publish_to_rabbitmq(product_id, quantity)
        
        # Metrics
        cart_add_counter.labels(product_id=product_id).inc(quantity)
        cart_size_gauge.labels(user_id=user_id).set(len(cart.get("items", [])))
        
        return {"success": True, "cart": cart}
    except Exception as e:
        logger.error(f"Add to cart failed: {e}")
        return {"success": False, "error": str(e)}

@app.get("/api/user/cart/{user_id}")
async def get_cart(user_id: str):
    """Kullanıcının sepetini getir"""
    try:
        if collection:
            cart_key = f"cart:{user_id}"
            result = collection.get(cart_key)
            cart = result.content_as[dict]
            return {"success": True, "cart": cart}
        return {"success": True, "cart": {"user_id": user_id, "items": []}}
    except DocumentNotFoundException:
        return {"success": True, "cart": {"user_id": user_id, "items": []}}
    except Exception as e:
        logger.error(f"Get cart failed: {e}")
        return {"success": False, "error": str(e)}

@app.delete("/api/user/cart/remove")
async def remove_from_cart(product_id: str, user_id: str = "user_1"):
    """Sepetten ürün sil ve stok geri ekle"""
    try:
        cart = {"user_id": user_id, "items": []}
        removed_quantity = 0
        
        if collection:
            try:
                cart_key = f"cart:{user_id}"
                result = collection.get(cart_key)
                cart = result.content_as[dict]
                
                # Ürünü sepetten çıkar ve quantity'yi al
                for item in cart["items"]:
                    if item["product_id"] == product_id:
                        removed_quantity = item.get("quantity", 1)
                        break
                
                cart["items"] = [item for item in cart["items"] if item["product_id"] != product_id]
                collection.replace(cart_key, cart)
                logger.info(f"Product {product_id} removed from cart with quantity {removed_quantity}")
            except DocumentNotFoundException:
                removed_quantity = 1
        else:
            removed_quantity = 1
        
        # RabbitMQ'ya stok geri ekleme event'i gönder
        publish_to_rabbitmq_remove(product_id, removed_quantity)
        
        # Metrics
        cart_remove_counter.labels(product_id=product_id).inc(removed_quantity)
        cart_size_gauge.labels(user_id=user_id).set(len(cart.get("items", [])))
        
        return {"success": True, "cart": cart}
    except Exception as e:
        logger.error(f"Remove from cart failed: {e}")
        return {"success": False, "error": str(e)}

def publish_to_rabbitmq_remove(product_id: str, quantity: int):
    """RabbitMQ'ya stok geri ekleme event'i gönder (retry ile)"""
    max_retries = 3
    retry_delay = 2
    
    for attempt in range(max_retries):
        try:
            connection = pika.BlockingConnection(pika.URLParameters(RABBITMQ_URL))
            channel = connection.channel()
            
            event = {
                "product_id": product_id,
                "quantity": quantity,
                "action": "remove_from_cart"
            }
            
            channel.basic_publish(
                exchange='',
                routing_key='cart_events',
                body=json.dumps(event),
                properties=pika.BasicProperties(delivery_mode=2)
            )
            
            connection.close()
            logger.info(f"Published remove cart event: {event}")
            return  # Başarılı
        except Exception as e:
            logger.warning(f"RabbitMQ publish attempt {attempt + 1}/{max_retries} failed: {e}")
            if attempt < max_retries - 1:
                time.sleep(retry_delay)
            else:
                logger.error(f"RabbitMQ publish failed after {max_retries} attempts")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)
