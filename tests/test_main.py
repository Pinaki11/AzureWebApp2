"""
Test suite for FastAPI application
Run with: pytest
"""
import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

class TestRootEndpoints:
    """Test root and basic endpoints"""
    
    def test_root(self):
        """Test root endpoint"""
        response = client.get("/")
        assert response.status_code == 200
        assert response.json()["status"] == "running"
    
    def test_health(self):
        """Test health check endpoint"""
        response = client.get("/health")
        assert response.status_code == 200
        assert response.json()["status"] == "healthy"

class TestAPIEndpoints:
    """Test API endpoints"""
    
    def test_info(self):
        """Test info endpoint"""
        response = client.get("/api/info")
        assert response.status_code == 200
        assert "application" in response.json()
    
    def test_echo(self):
        """Test echo endpoint"""
        test_data = {"message": "Hello World"}
        response = client.post("/api/echo", json=test_data)
        assert response.status_code == 200
        assert response.json()["received"] == test_data
    
    def test_echo_invalid_json(self):
        """Test echo with invalid JSON"""
        response = client.post("/api/echo", data="invalid")
        assert response.status_code == 400

class TestCalculator:
    """Test calculator endpoint"""
    
    def test_add(self):
        """Test addition"""
        response = client.get("/api/calculate?a=10&b=5&operation=add")
        assert response.status_code == 200
        assert response.json()["result"] == 15
    
    def test_subtract(self):
        """Test subtraction"""
        response = client.get("/api/calculate?a=10&b=5&operation=subtract")
        assert response.status_code == 200
        assert response.json()["result"] == 5
    
    def test_multiply(self):
        """Test multiplication"""
        response = client.get("/api/calculate?a=10&b=5&operation=multiply")
        assert response.status_code == 200
        assert response.json()["result"] == 50
    
    def test_divide(self):
        """Test division"""
        response = client.get("/api/calculate?a=10&b=5&operation=divide")
        assert response.status_code == 200
        assert response.json()["result"] == 2.0
    
    def test_divide_by_zero(self):
        """Test division by zero"""
        response = client.get("/api/calculate?a=10&b=0&operation=divide")
        assert response.status_code == 400
        assert "error" in response.json()
    
    def test_invalid_operation(self):
        """Test invalid operation"""
        response = client.get("/api/calculate?a=10&b=5&operation=invalid")
        assert response.status_code == 400
        assert "error" in response.json()

class TestDocumentation:
    """Test documentation endpoints"""
    
    def test_swagger_ui(self):
        """Test Swagger UI is accessible"""
        response = client.get("/docs")
        assert response.status_code == 200
    
    def test_redoc(self):
        """Test ReDoc is accessible"""
        response = client.get("/redoc")
        assert response.status_code == 200

if __name__ == "__main__":
    pytest.main([__file__, "-v"])
