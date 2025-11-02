from fastapi import FastAPI, Response
from fastapi.middleware.cors import CORSMiddleware
import strawberry
from strawberry.fastapi import GraphQLRouter
from typing import List
import os
import httpx
import logging
from datetime import datetime
from prometheus_fastapi_instrumentator import Instrumentator
from prometheus_client import generate_latest

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="Atlas API Gateway")

# Prometheus metrics
Instrumentator().instrument(app).expose(app)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

USER_SERVICE_URL = os.getenv("USER_SERVICE_URL", "http://atlas-user-service:8001")
CATALOG_SERVICE_URL = os.getenv("CATALOG_SERVICE_URL", "http://atlas-catalog-service:8002")
PAYMENT_SERVICE_URL = os.getenv("PAYMENT_SERVICE_URL", "http://atlas-payment-service:8003")

MOCK_PRODUCTS = [
    {"id": "1", "name": "iPhone 15 Pro", "price": 999.99, "description": "En yeni iPhone modeli"},
    {"id": "2", "name": "MacBook Pro 14", "price": 1999.99, "description": "Güçlü M3 işlemci"},
    {"id": "3", "name": "Samsung Galaxy S24", "price": 799.99, "description": "Android'in en iyisi"},
]

@strawberry.type
class Product:
    id: str
    name: str
    price: float
    stock: int = 0
    description: str = ""

@strawberry.type
class CartItem:
    product_id: str
    product_name: str
    price: float
    quantity: int

@strawberry.type
class Cart:
    user_id: str
    items: List[CartItem]

@strawberry.type
class AddToCartResult:
    success: bool
    message: str

@strawberry.type
class RemoveFromCartResult:
    success: bool
    message: str

@strawberry.type
class Query:
    @strawberry.field
    async def products(self) -> List[Product]:
        """List products (with stock information)"""
        products = []
        async with httpx.AsyncClient() as client:
            for p in MOCK_PRODUCTS:
                try:
                    response = await client.get(f"{CATALOG_SERVICE_URL}/api/catalog/stock/{p['id']}", timeout=2.0)
                    if response.status_code == 200:
                        stock_data = response.json()
                        products.append(Product(
                            id=p["id"], 
                            name=p["name"], 
                            price=p["price"], 
                            stock=stock_data.get("stock", 0),
                            description=p.get("description", "")
                        ))
                    else:
                        products.append(Product(
                            id=p["id"], 
                            name=p["name"], 
                            price=p["price"], 
                            stock=0,
                            description=p.get("description", "")
                        ))
                except:
                    products.append(Product(
                        id=p["id"], 
                        name=p["name"], 
                        price=p["price"], 
                        stock=0,
                        description=p.get("description", "")
                    ))
        return products
    
    @strawberry.field
    async def cart(self, user_id: str = "user_1") -> Cart:
        """Get user's cart"""
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(
                    f"{USER_SERVICE_URL}/api/user/cart/{user_id}",
                    timeout=5.0
                )
                
                if response.status_code == 200:
                    data = response.json()
                    cart_data = data.get("cart", {})
                    items = []
                    
                    for item in cart_data.get("items", []):
                        product_id = item["product_id"]
                        product = next((p for p in MOCK_PRODUCTS if p["id"] == product_id), None)
                        
                        if product:
                            items.append(CartItem(
                                product_id=product_id,
                                product_name=product["name"],
                                price=product["price"],
                                quantity=item["quantity"]
                            ))
                    
                    return Cart(user_id=user_id, items=items)
                
                return Cart(user_id=user_id, items=[])
        except Exception as e:
            logger.error(f"Get cart error: {e}")
            return Cart(user_id=user_id, items=[])

@strawberry.type
class Mutation:
    @strawberry.field
    async def add_to_cart(self, product_id: str, user_id: str = "user_1") -> AddToCartResult:
        """Add product to cart"""
        product = next((p for p in MOCK_PRODUCTS if p["id"] == product_id), None)
        if not product:
            return AddToCartResult(success=False, message="Product not found")
        
        try:
            async with httpx.AsyncClient() as client:
                response = await client.post(
                    f"{USER_SERVICE_URL}/api/user/cart/add",
                    params={"product_id": product_id, "user_id": user_id, "quantity": 1},
                    timeout=5.0
                )
                
                if response.status_code == 200:
                    data = response.json()
                    if data.get("success"):
                        return AddToCartResult(success=True, message=f"{product['name']} added to cart")
                
                return AddToCartResult(success=False, message="Failed to add to cart")
        except Exception as e:
            logger.error(f"Add to cart error: {e}")
            return AddToCartResult(success=False, message=str(e))
    
    @strawberry.field
    async def remove_from_cart(self, product_id: str, user_id: str = "user_1") -> RemoveFromCartResult:
        """Remove product from cart"""
        try:
            async with httpx.AsyncClient() as client:
                response = await client.delete(
                    f"{USER_SERVICE_URL}/api/user/cart/remove",
                    params={"product_id": product_id, "user_id": user_id},
                    timeout=5.0
                )
                
                if response.status_code == 200:
                    data = response.json()
                    if data.get("success"):
                        return RemoveFromCartResult(success=True, message="Product removed from cart")
                
                return RemoveFromCartResult(success=False, message="Failed to remove from cart")
        except Exception as e:
            logger.error(f"Remove from cart error: {e}")
            return RemoveFromCartResult(success=False, message=str(e))

schema = strawberry.Schema(query=Query, mutation=Mutation)
graphql_app = GraphQLRouter(schema)
app.include_router(graphql_app, prefix="/graphql")

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "api-gateway", "timestamp": datetime.utcnow().isoformat()}

@app.get("/metrics")
async def metrics():
    return Response(generate_latest(), media_type="text/plain")

@app.get("/health/services")
async def check_services_health():
    """Check health of all microservices"""
    services = {
        "user-service": f"{USER_SERVICE_URL}/health",
        "catalog-service": f"{CATALOG_SERVICE_URL}/health",
        "payment-service": f"{PAYMENT_SERVICE_URL}/health"
    }
    
    health_status = {}
    for service_name, health_url in services.items():
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(health_url, timeout=5.0)
                if response.status_code == 200:
                    health_status[service_name] = "healthy"
                else:
                    health_status[service_name] = "unhealthy"
        except:
            health_status[service_name] = "unreachable"
    
    overall_status = "healthy" if all(status == "healthy" for status in health_status.values()) else "degraded"
    
    return {
        "status": overall_status,
        "services": health_status,
        "timestamp": datetime.utcnow().isoformat()
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
