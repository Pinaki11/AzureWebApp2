from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
import os
import logging
from datetime import datetime

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Azure FastAPI WebApp",
    description="A simple FastAPI application deployed to Azure App Services",
    version="1.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global variable to track startup
app_started = False

@app.on_event("startup")
async def startup_event():
    """Initialize app on startup"""
    global app_started
    app_started = True
    logger.info("Application started successfully")

@app.on_event("shutdown")
async def shutdown_event():
    """Cleanup on shutdown"""
    logger.info("Application shutting down")

# Root endpoint
@app.get("/", tags=["Root"])
async def root():
    """Welcome endpoint"""
    return {
        "message": "Welcome to Azure FastAPI WebApp",
        "status": "running",
        "timestamp": datetime.utcnow().isoformat(),
        "version": "1.0.0"
    }

# Health check endpoint (required by Azure App Services)
@app.get("/health", tags=["Health"])
async def health():
    """Health check endpoint for Azure"""
    return {
        "status": "healthy",
        "app_started": app_started,
        "timestamp": datetime.utcnow().isoformat()
    }

# API endpoint 1: Get info
@app.get("/api/info", tags=["API"])
async def get_info():
    """Get application information"""
    return {
        "application": "Azure FastAPI WebApp",
        "environment": os.getenv("ENVIRONMENT", "development"),
        "python_version": "3.9+",
        "deployed_at": datetime.utcnow().isoformat()
    }

# API endpoint 2: Echo service
@app.post("/api/echo", tags=["API"])
async def echo_message(request: Request):
    """Echo back the received data"""
    try:
        data = await request.json()
        return {
            "received": data,
            "echo": data,
            "timestamp": datetime.utcnow().isoformat()
        }
    except Exception as e:
        logger.error(f"Error in echo endpoint: {str(e)}")
        return JSONResponse(
            status_code=400,
            content={"error": "Invalid JSON format"}
        )

# API endpoint 3: Calculate
@app.get("/api/calculate", tags=["API"])
async def calculate(a: int, b: int, operation: str = "add"):
    """
    Simple calculator endpoint
    Operations: add, subtract, multiply, divide
    """
    try:
        if operation == "add":
            result = a + b
        elif operation == "subtract":
            result = a - b
        elif operation == "multiply":
            result = a * b
        elif operation == "divide":
            if b == 0:
                return JSONResponse(
                    status_code=400,
                    content={"error": "Division by zero not allowed"}
                )
            result = a / b
        else:
            return JSONResponse(
                status_code=400,
                content={"error": f"Unknown operation: {operation}"}
            )
        
        return {
            "operation": operation,
            "a": a,
            "b": b,
            "result": result
        }
    except Exception as e:
        logger.error(f"Error in calculate endpoint: {str(e)}")
        return JSONResponse(
            status_code=500,
            content={"error": str(e)}
        )

# Error handler
@app.exception_handler(Exception)
async def general_exception_handler(request: Request, exc: Exception):
    """Global exception handler"""
    logger.error(f"Unhandled exception: {str(exc)}")
    return JSONResponse(
        status_code=500,
        content={"error": "Internal server error", "details": str(exc)}
    )

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8000))
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=port,
        reload=os.getenv("ENVIRONMENT") == "development"
    )
