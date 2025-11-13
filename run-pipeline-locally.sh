#!/bin/bash

# Script to simulate Jenkins pipeline locally without Jenkins
# This mimics the Jenkinsfile stages for testing purposes

set -e  # Exit on error

echo "=========================================="
echo "Local Pipeline Execution"
echo "=========================================="
echo "This script simulates the Jenkins pipeline"
echo "by running all stages locally"
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Stage 1: Checkout
echo "=========================================="
echo "Stage 1: Checkout Code"
echo "=========================================="
echo -e "${GREEN}✓ Code already checked out (local execution)${NC}"
echo ""

# Stage 2: Build
echo "=========================================="
echo "Stage 2: Build Application"
echo "=========================================="
echo "Installing dependencies..."
cd app
pip install -r requirements.txt
cd ..
echo -e "${GREEN}✓ Build completed successfully!${NC}"
echo ""

# Stage 3: Test
echo "=========================================="
echo "Stage 3: Run Unit Tests"
echo "=========================================="
cd app
python -m pytest test_app.py -v --tb=short
cd ..
echo -e "${GREEN}✓ All tests passed!${NC}"
echo ""

# Stage 4: Package
echo "=========================================="
echo "Stage 4: Package as Docker Image"
echo "=========================================="
docker build -t demo-app:latest .
echo -e "${GREEN}✓ Docker image built successfully!${NC}"
docker images | grep demo-app
echo ""

# Stage 5: Deploy
echo "=========================================="
echo "Stage 5: Deploy with Docker Compose"
echo "=========================================="
echo "Stopping existing containers..."
docker-compose down 2>/dev/null || true

echo "Starting application..."
docker-compose up -d

echo "Waiting for container to start..."
sleep 10

docker-compose ps
echo -e "${GREEN}✓ Deployment completed!${NC}"
echo ""

# Stage 6: Health Check
echo "=========================================="
echo "Stage 6: Verify Application Health"
echo "=========================================="
chmod +x healthcheck.sh
./healthcheck.sh

# Success
echo ""
echo "=========================================="
echo -e "${GREEN}Pipeline Status: SUCCESS ✓${NC}"
echo "=========================================="
echo "All stages completed successfully!"
echo "Application is deployed and healthy."
echo ""
echo "Application Details:"
echo "===================="
docker-compose ps
echo ""
echo -e "${YELLOW}Access the application at:${NC}"
echo "  - Main: http://localhost:5000"
echo "  - Health: http://localhost:5000/health"
echo ""
echo -e "${YELLOW}To stop the application, run:${NC}"
echo "  docker-compose down"
echo "=========================================="
