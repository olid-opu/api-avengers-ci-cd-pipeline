import pytest
from app import app

@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def test_hello_endpoint(client):
    """Test the root endpoint returns correct response"""
    response = client.get('/')
    assert response.status_code == 200
    data = response.get_json()
    assert data['message'] == 'Hello World! CI/CD Pipeline Demo'
    assert data['status'] == 'running'

def test_health_endpoint(client):
    """Test the health endpoint returns healthy status"""
    response = client.get('/health')
    assert response.status_code == 200
    data = response.get_json()
    assert data['status'] == 'healthy'
    assert data['service'] == 'demo-app'

def test_app_returns_json(client):
    """Test that responses are in JSON format"""
    response = client.get('/')
    assert response.content_type == 'application/json'
