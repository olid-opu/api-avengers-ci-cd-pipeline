#!/bin/bash

# Health Check Script for Demo Application
# This script verifies that the containerized application is running and healthy

APP_URL="http://localhost:5000"
HEALTH_ENDPOINT="${APP_URL}/health"
MAX_RETRIES=5
RETRY_INTERVAL=5

echo "==========================================="
echo "Starting Health Check"
echo "==========================================="
echo "Target: ${HEALTH_ENDPOINT}"
echo ""

# Function to check if container is running
check_container() {
    if docker-compose ps | grep -q "demo-app.*Up"; then
        echo "✓ Container Status: Running"
        return 0
    else
        echo "✗ Container Status: Not Running"
        return 1
    fi
}

# Function to check health endpoint
check_health_endpoint() {
    local retry_count=0
    
    while [ $retry_count -lt $MAX_RETRIES ]; do
        echo "Attempt $((retry_count + 1))/$MAX_RETRIES: Checking health endpoint..."
        
        # Try to curl the health endpoint
        response=$(curl -s -o /dev/null -w "%{http_code}" ${HEALTH_ENDPOINT} 2>/dev/null)
        
        if [ "$response" = "200" ]; then
            echo "✓ Health Endpoint: Responding (HTTP $response)"
            
            # Get detailed health info
            health_data=$(curl -s ${HEALTH_ENDPOINT} 2>/dev/null)
            echo "✓ Health Data: $health_data"
            return 0
        else
            echo "✗ Health endpoint returned HTTP $response"
            retry_count=$((retry_count + 1))
            
            if [ $retry_count -lt $MAX_RETRIES ]; then
                echo "  Waiting ${RETRY_INTERVAL} seconds before retry..."
                sleep $RETRY_INTERVAL
            fi
        fi
    done
    
    echo "✗ Health Endpoint: Failed after $MAX_RETRIES attempts"
    return 1
}

# Function to test main endpoint
check_main_endpoint() {
    echo "Checking main endpoint..."
    response=$(curl -s ${APP_URL} 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        echo "✓ Main Endpoint: Responding"
        echo "✓ Response: $response"
        return 0
    else
        echo "✗ Main Endpoint: Failed"
        return 1
    fi
}

# Run all checks
echo "Step 1: Checking container status..."
if ! check_container; then
    echo ""
    echo "==========================================="
    echo "Health Check Result: FAILED ✗"
    echo "==========================================="
    echo "Container is not running!"
    exit 1
fi

echo ""
echo "Step 2: Checking health endpoint..."
if ! check_health_endpoint; then
    echo ""
    echo "==========================================="
    echo "Health Check Result: FAILED ✗"
    echo "==========================================="
    echo "Health endpoint is not responding!"
    exit 1
fi

echo ""
echo "Step 3: Checking main endpoint..."
if ! check_main_endpoint; then
    echo ""
    echo "==========================================="
    echo "Health Check Result: FAILED ✗"
    echo "==========================================="
    echo "Main endpoint is not responding!"
    exit 1
fi

echo ""
echo "==========================================="
echo "Health Check Result: SUCCESS ✓"
echo "==========================================="
echo "All health checks passed!"
echo "Application is running and healthy."
echo ""
echo "Container Details:"
docker-compose ps
echo ""
echo "Access URLs:"
echo "  - Main App: ${APP_URL}"
echo "  - Health:   ${HEALTH_ENDPOINT}"
echo "==========================================="

exit 0
