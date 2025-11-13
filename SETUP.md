# Setup and Execution Guide

This guide provides step-by-step instructions for setting up and running the CI/CD pipeline.

##  Quick Start Options

### Option A: Run Pipeline Locally (Without Jenkins)

This is the fastest way to see the pipeline in action:

```bash
# Make script executable
chmod +x run-pipeline-locally.sh

# Run the pipeline
./run-pipeline-locally.sh
```

This script will execute all pipeline stages sequentially:
1. ✓ Checkout
2. ✓ Build
3. ✓ Test
4. ✓ Package
5. ✓ Deploy
6. ✓ Health Check

### Option B: Run with Jenkins (Docker-in-Docker)

For the full Jenkins experience with Docker-in-Docker:

#### Step 1: Start Jenkins

```bash
# Start Jenkins with Docker support
docker-compose -f docker-compose.jenkins.yml up -d

# Wait for Jenkins to start (about 1-2 minutes)
sleep 60

# Get initial admin password
docker exec jenkins-dind cat /var/jenkins_home/secrets/initialAdminPassword
```

#### Step 2: Configure Jenkins

1. Open browser: http://localhost:8080
2. Enter the admin password from above
3. Click "Install suggested plugins"
4. Create admin user
5. Keep default Jenkins URL
6. Click "Start using Jenkins"

#### Step 3: Install Required Plugins

1. Go to "Manage Jenkins" → "Manage Plugins"
2. Click "Available" tab
3. Search and install:
   - Docker Pipeline
   - Docker plugin
   - Pipeline
   - Git
4. Restart Jenkins if required

#### Step 4: Install Docker Inside Jenkins Container

```bash
# Enter Jenkins container
docker exec -it -u root jenkins-dind bash

# Install Docker CLI
apt-get update
apt-get install -y docker.io

# Verify Docker works
docker --version
docker ps

# Exit container
exit
```

#### Step 5: Create Pipeline Job

1. Click "New Item"
2. Enter name: "Demo-App-Pipeline"
3. Select "Pipeline"
4. Click "OK"
5. Scroll to "Pipeline" section
6. Definition: "Pipeline script from SCM"
7. SCM: "Git"
8. Repository URL: Your git repo URL (or use local path)
9. Script Path: "Jenkinsfile"
10. Click "Save"

#### Step 6: Run Pipeline

1. Click "Build Now"
2. Watch the pipeline execute through all stages
3. Click on build number → "Console Output" to see logs

## 📸 Capturing Screenshots

### For Local Execution

```bash
# Run pipeline and capture output
./run-pipeline-locally.sh | tee pipeline-output.log

# Take screenshots at these points:
# 1. After all stages complete successfully
# 2. Health check results
# 3. Docker container status
```

### For Jenkins Execution

Take screenshots of:
1. **Pipeline Overview** - Shows all stages (blue boxes)
2. **Console Output** - Full log of pipeline execution
3. **Stage View** - Green checkmarks for each stage
4. **Final Success Message** - "Pipeline Status: SUCCESS ✓"

## 🧪 Manual Verification Steps

After pipeline completes, verify manually:

```bash
# Check containers are running
docker-compose ps

# Test main endpoint
curl http://localhost:5000

# Expected output:
# {
#   "message": "Hello World! CI/CD Pipeline Demo",
#   "status": "running",
#   "version": "1.0.0"
# }

# Test health endpoint
curl http://localhost:5000/health

# Expected output:
# {
#   "status": "healthy",
#   "service": "demo-app"
# }

# Check container logs
docker-compose logs demo-app

# Run health check script
./healthcheck.sh
```

## 🐛 Troubleshooting

### Issue: Port 5000 already in use

```bash
# Find process using port 5000
lsof -ti:5000

# Kill the process
lsof -ti:5000 | xargs kill -9

# Or use different port in docker-compose.yml
ports:
  - "5001:5000"
```

### Issue: Jenkins can't access Docker

```bash
# Check Docker socket permissions
docker exec -u root jenkins-dind ls -la /var/run/docker.sock

# Fix permissions
docker exec -u root jenkins-dind chmod 666 /var/run/docker.sock

# Or add jenkins user to docker group
docker exec -u root jenkins-dind usermod -aG docker jenkins
docker restart jenkins-dind
```

### Issue: Tests fail

```bash
# Run tests manually to debug
cd app
pip install -r requirements.txt
python -m pytest test_app.py -v -s

# Check Python version
python --version  # Should be 3.11+
```

### Issue: Docker build fails

```bash
# Clean Docker cache
docker system prune -a -f

# Rebuild image
docker build -t demo-app:latest . --no-cache

# Check Dockerfile syntax
docker build -t demo-app:latest . --progress=plain
```

### Issue: Health check fails

```bash
# Check if container is running
docker ps | grep demo-app

# Check container logs
docker logs demo-app

# Test endpoint manually
curl -v http://localhost:5000/health

# Check if app is listening on port
docker exec demo-app netstat -tlnp | grep 5000
```

## 📊 Expected Results

### Successful Pipeline Output

```
==========================================
Stage: Checkout Code ✓
==========================================
Stage: Build Application ✓
==========================================
Stage: Run Unit Tests ✓
==========================================
test_hello_endpoint PASSED
test_health_endpoint PASSED
test_app_returns_json PASSED
==========================================
Stage: Package as Docker Image ✓
==========================================
REPOSITORY   TAG       IMAGE ID       CREATED         SIZE
demo-app     latest    abc123def456   10 seconds ago  200MB
==========================================
Stage: Deploy with Docker Compose ✓
==========================================
Name       Command         State          Ports
demo-app   python app.py   Up (healthy)   0.0.0.0:5000->5000/tcp
==========================================
Stage: Verify Application Health ✓
==========================================
✓ Container Status: Running
✓ Health Endpoint: Responding (HTTP 200)
✓ Health Data: {"status":"healthy","service":"demo-app"}
✓ Main Endpoint: Responding
✓ Response: {"message":"Hello World! CI/CD Pipeline Demo","status":"running","version":"1.0.0"}

Health Check Result: SUCCESS ✓
==========================================
Pipeline Status: SUCCESS ✓
==========================================
```

## 🎬 Demo Flow

1. **Start Fresh**
   ```bash
   docker-compose down -v
   docker system prune -f
   ```

2. **Run Pipeline**
   ```bash
   ./run-pipeline-locally.sh
   ```

3. **Show Results**
   ```bash
   # Show running containers
   docker-compose ps
   
   # Show application response
   curl http://localhost:5000
   
   # Show health status
   curl http://localhost:5000/health
   ```

4. **Cleanup**
   ```bash
   docker-compose down
   ```

## 📝 Deliverables Checklist

- [x] Jenkinsfile - Declarative pipeline
- [x] Dockerfile - Container image definition
- [x] docker-compose.yml - Orchestration config
- [x] app/ - Source code directory
  - [x] app.py - Flask application
  - [x] test_app.py - Unit tests
  - [x] requirements.txt - Dependencies
- [x] healthcheck.sh - Health verification script
- [x] README.md - Documentation
- [ ] Screenshots of successful pipeline run
- [ ] Console output logs

## 🚀 Next Steps

1. Run the pipeline using either Option A or B
2. Capture screenshots of successful execution
3. Save console output to a file
4. Verify all stages show green/success status
5. Test the deployed application manually
6. Document any issues encountered

## 💡 Tips

- Use `run-pipeline-locally.sh` for quick testing
- Jenkins gives you the full CI/CD experience
- Check logs if any stage fails
- Health check has retries, so give it time
- Docker-in-Docker requires privileged mode
- Keep Jenkins running for multiple builds

---

**Ready to run?** Start with Option A (local execution) to verify everything works, then move to Option B (Jenkins) for the full experience!
