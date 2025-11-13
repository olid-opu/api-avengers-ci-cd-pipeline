pipeline {
    agent any
    
    environment {
        APP_NAME = 'demo-app'
        DOCKER_IMAGE = 'demo-app:latest'
        COMPOSE_FILE = 'docker-compose.yml'
    }
    
    stages {
        stage('Checkout') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Checkout Code'
                    echo '=========================================='
                }
                checkout scm
            }
        }
        
        stage('Build') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Build Application'
                    echo '=========================================='
                    echo 'Installing dependencies...'
                }
                sh '''
                    cd app
                    pip install -r requirements.txt
                    echo "Build completed successfully!"
                '''
            }
        }
        
        stage('Test') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Run Unit Tests'
                    echo '=========================================='
                }
                sh '''
                    cd app
                    python -m pytest test_app.py -v --tb=short
                    echo "All tests passed!"
                '''
            }
        }
        
        stage('Package') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Package as Docker Image'
                    echo '=========================================='
                }
                sh '''
                    docker build -t ${DOCKER_IMAGE} .
                    echo "Docker image built successfully!"
                    docker images | grep demo-app
                '''
            }
        }
        
        stage('Deploy') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Deploy with Docker Compose'
                    echo '=========================================='
                }
                sh '''
                    # Stop and remove existing containers
                    docker-compose down || true
                    
                    # Start the application
                    docker-compose up -d
                    
                    echo "Waiting for container to start..."
                    sleep 10
                    
                    # Check if container is running
                    docker-compose ps
                '''
            }
        }
        
        stage('Health Check') {
            steps {
                script {
                    echo '=========================================='
                    echo 'Stage: Verify Application Health'
                    echo '=========================================='
                }
                sh '''
                    chmod +x healthcheck.sh
                    ./healthcheck.sh
                '''
            }
        }
    }
    
    post {
        success {
            echo '=========================================='
            echo 'Pipeline Status: SUCCESS ✓'
            echo '=========================================='
            echo 'All stages completed successfully!'
            echo 'Application is deployed and healthy.'
            sh '''
                echo ""
                echo "Application Details:"
                echo "===================="
                docker-compose ps
                echo ""
                echo "Access the application at: http://localhost:5000"
                echo "Health endpoint: http://localhost:5000/health"
            '''
        }
        
        failure {
            echo '=========================================='
            echo 'Pipeline Status: FAILED ✗'
            echo '=========================================='
            echo 'Pipeline failed. Check the logs above for details.'
            sh '''
                echo "Cleaning up..."
                docker-compose down || true
            '''
        }
        
        always {
            echo '=========================================='
            echo 'Pipeline Cleanup'
            echo '=========================================='
            echo 'Performing cleanup tasks...'
        }
    }
}
