# CI/CD Deployment Pipeline Demo

A complete CI/CD pipeline demonstration using Jenkins, Docker, and Docker Compose.

## 📋 Project Structure

```
.
├── app/
│   ├── app.py              # Flask web application
│   ├── requirements.txt    # Python dependencies
│   └── test_app.py         # Unit tests
├── Jenkinsfile             # Declarative pipeline definition
├── Dockerfile              # Container image definition
├── docker-compose.yml      # Container orchestration
├── healthcheck.sh          # Health verification script
└── README.md               # This file
```

## 🚀 Features

- **Simple Flask Web Application** with REST API endpoints
- **Automated Testing** with pytest
- **Containerization** using Docker
- **CI/CD Pipeline** with Jenkins (Declarative)
- **Health Monitoring** with automated health checks
- **Docker Compose** deployment

## 📦 Application Endpoints

- `GET /` - Main endpoint returning application info
- `GET /health` - Health check endpoint

## 🔧 Prerequisites

- Docker and Docker Compose installed
- Jenkins (can run in Docker)
- Git
- Python 3.11+ (for local development)

## 🏃 Quick Start

### Option 1: Run Locally Without Jenkins

1. **Build and run with Docker Compose:**
   ```bash
   docker-compose up -d
   ```

2. **Verify the application:**
   ```bash
   ./healthcheck.sh
   ```

3. **Access the application:**
   - Main App: http://localhost:5000
   - Health Check: http://localhost:5000/health

4. **Stop the application:**
   ```bash
   docker-compose down
   ```

### Option 2: Run with Jenkins Pipeline

1. **Setup Jenkins with Docker (Docker-in-Docker)**

   Create a `docker-compose.jenkins.yml`:
   ```yaml
   version: '3.8'
   
   services:
     jenkins:
       image: jenkins/jenkins:lts
       privileged: true
       user: root
       ports:
         - "8080:8080"
         - "50000:50000"
       volumes:
         - jenkins_home:/var/jenkins_home
         - /var/run/docker.sock:/var/run/docker.sock
       environment:
         - DOCKER_HOST=unix:///var/run/docker.sock
   
   volumes:
     jenkins_home:
   ```

2. **Start Jenkins:**
   ```bash
   docker-compose -f docker-compose.jenkins.yml up -d
   ```

3. **Access Jenkins:**
   - Open http://localhost:8080
   - Get initial admin password: `docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword`
   - Install suggested plugins

4. **Configure Jenkins:**
   - Install "Docker Pipeline" plugin
   - Install "Docker" plugin
   - Create a new Pipeline job
   - Point to this repository
   - Set Jenkinsfile as the pipeline script

5. **Run the Pipeline:**
   - Click "Build Now"
   - Watch the stages execute: Checkout → Build → Test → Package → Deploy → Health Check

## 🧪 Pipeline Stages

1. **Checkout** - Clone the repository
2. **Build** - Install dependencies
3. **Test** - Run unit tests with pytest
4. **Package** - Build Docker image
5. **Deploy** - Deploy with Docker Compose
6. **Health Check** - Verify application is healthy

## 🧪 Manual Testing

### Run Tests Locally
```bash
cd app
pip install -r requirements.txt
python -m pytest test_app.py -v
```

### Build Docker Image
```bash
docker build -t demo-app:latest .
```

### Run Container
```bash
docker run -d -p 5000:5000 --name demo-app demo-app:latest
```

### Test Endpoints
```bash
# Test main endpoint
curl http://localhost:5000

# Test health endpoint
curl http://localhost:5000/health
```

## 📊 Health Check Script

The `healthcheck.sh` script verifies:
- ✓ Container is running
- ✓ Health endpoint responds with HTTP 200
- ✓ Main endpoint is accessible
- ✓ Application returns expected JSON responses

## 🐳 Docker-in-Docker Setup (Bonus)

To run Jenkins inside Docker with Docker support:

1. **Use privileged mode** - Allows Docker commands inside container
2. **Mount Docker socket** - Share host Docker daemon
3. **Install Docker client** - Inside Jenkins container if needed

```bash
docker exec -it jenkins bash
apt-get update && apt-get install -y docker.io
```

## 📸 Pipeline Output Example

```
Stage: Checkout Code ✓
Stage: Build Application ✓
Stage: Run Unit Tests ✓
  - test_hello_endpoint PASSED
  - test_health_endpoint PASSED
  - test_app_returns_json PASSED
Stage: Package as Docker Image ✓
Stage: Deploy with Docker Compose ✓
Stage: Verify Application Health ✓
  - Container Status: Running
  - Health Endpoint: Responding (HTTP 200)
  - Main Endpoint: Responding

Pipeline Status: SUCCESS ✓
```

## 🛠️ Troubleshooting

### Port Already in Use
```bash
# Find and stop process using port 5000
lsof -ti:5000 | xargs kill -9
```

### Docker Compose Issues
```bash
# Clean up containers and networks
docker-compose down -v
docker system prune -f
```

### Jenkins Docker Permission Issues
```bash
# Add jenkins user to docker group (inside container)
docker exec -u root jenkins usermod -aG docker jenkins
docker restart jenkins
```

## 📝 Notes

- The application uses Flask framework (Python)
- Unit tests use pytest framework
- Health checks have 5 retry attempts with 5-second intervals
- Container has built-in health check (30s interval)
- Pipeline includes automatic cleanup on failure

## 🎯 Success Criteria

✅ Application builds successfully  
✅ All unit tests pass  
✅ Docker image created  
✅ Container deployed and running  
✅ Health endpoint returns 200 OK  
✅ Pipeline completes without errors  

## 📄 License

This is a demo project for CI/CD pipeline demonstration purposes.
