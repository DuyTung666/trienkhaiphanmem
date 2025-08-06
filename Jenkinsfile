pipeline {
    agent any
    
    tools {
        dotnetsdk 'dotnet-sdk-8.0'
        nodejs 'nodejs-24.5.0'
    }
    
    environment {
        // Biến môi trường chung
        DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1"
        DOCKER_REGISTRY = "an27122005"
        IMAGE_NAME = "ecommerce"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        SONAR_PROJECT_KEY = "Ecommerce"
        SONAR_PROJECT_NAME = "Ecommerce"
        SONAR_HOST_URL = "http://localhost:9000"
        

    }
    
    stages {
        stage('SCM') {
            steps {
                echo 'Checking out source code from Git...'
                checkout scm
                echo "Build number: ${env.BUILD_NUMBER}"
                echo "Git commit: ${env.GIT_COMMIT}"
                echo "Jenkins URL: ${env.JENKINS_URL}"
            }
        }
        
        stage('Check Docker') {
            steps {
                script {
                    echo 'Checking Docker installation and service...'
                    
                    try {
                        bat 'docker --version'
                        bat 'docker-compose --version'
                        bat 'tasklist | findstr "Docker Desktop"'
                        echo 'Docker is available and running'
                    } catch (Exception e) {
                        echo "Docker check failed: ${e.getMessage()}"
                        echo 'Continuing with build...'
                    }
                }
            }
        }
        
        stage('Cleanup Old Containers') {
            steps {
                script {
                    echo 'Stopping and removing old containers...'
                    
                    // Dừng và xóa tất cả containers có thể với error handling
                    try {
                        bat 'docker stop mssql-db'
                        bat 'docker rm mssql-db'
                        echo 'Container mssql-db cleaned up'
                    } catch (Exception e) {
                        echo 'Container mssql-db not found or already stopped'
                    }
                    
                    try {
                        bat 'docker stop ecommerces-Ecommerce-1'
                        bat 'docker rm ecommerces-Ecommerce-1'
                        echo 'Container ecommerces-Ecommerce-1 cleaned up'
                    } catch (Exception e) {
                        echo 'Container ecommerces-Ecommerce-1 not found or already stopped'
                    }
                    
                    try {
                        bat 'docker stop ecommerce-ci-cd-Ecommerce-1'
                        bat 'docker rm ecommerce-ci-cd-Ecommerce-1'
                        echo 'Container ecommerce-ci-cd-Ecommerce-1 cleaned up'
                    } catch (Exception e) {
                        echo 'Container ecommerce-ci-cd-Ecommerce-1 not found or already stopped'
                    }
                    
                    // Dừng tất cả containers từ docker-compose
                    try {
                        bat 'docker-compose down'
                        echo 'Docker-compose down completed'
                    } catch (Exception e) {
                        echo 'No docker-compose containers to stop'
                    }
                    
                    // Xóa tất cả containers đã dừng
                    try {
                        bat 'docker container prune -f'
                        echo 'Stopped containers cleaned up'
                    } catch (Exception e) {
                        echo 'No stopped containers to remove'
                    }
                    
                    echo 'Cleanup completed successfully!'
                }
            }
        }
        
        stage('Setup Tools') {
            steps {
                echo 'Installing dotnet-sonarscanner...'
                bat 'dotnet tool install --global dotnet-sonarscanner'
                echo 'Checking Docker installation...'
                bat 'docker --version'
                bat 'docker-compose --version'
                echo 'Checking .NET SDK...'
                bat 'dotnet --version'
            }
        }
        
        stage('SonarQube Prepare') {
            steps {
                script {
                    try {
                        withSonarQubeEnv('SonarQube') {
                            withEnv(["PATH+DOTNET_TOOLS=${env.USERPROFILE}/.dotnet/tools"]) {
                                echo "Preparing SonarQube analysis..."
                                bat "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\" /d:sonar.host.url=\"${env.SONAR_HOST_URL}\""
                            }
                        }
                    } catch (Exception e) {
                        echo "Warning: SonarQube preparation failed: ${e.getMessage()}"
                        echo "Continuing with build..."
                    }
                }
            }
        }

        stage('Build & Test') {
            steps {
                echo 'Cleaning NuGet cache, restoring, building and testing...'
                bat 'dotnet nuget locals all --clear'
                bat 'dotnet restore'
                bat 'dotnet build --configuration Release'
                bat 'dotnet test --no-build --verbosity normal --configuration Release'
            }
        }
        
        stage('SonarQube Publish') {
            steps {
                script {
                    try {
                        withSonarQubeEnv('SonarQube') {
                            withEnv(["PATH+DOTNET_TOOLS=${env.USERPROFILE}/.dotnet/tools"]) {
                                echo "Publishing SonarQube analysis results..."
                                bat "dotnet sonarscanner end /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\""
                            }
                        }
                    } catch (Exception e) {
                        echo "Warning: SonarQube publishing failed: ${e.getMessage()}"
                        echo "Continuing with deployment..."
                    }
                }
            }
        }
        
        stage('Test Docker Compose') {
            steps {
                script {
                    echo 'Testing Docker Compose configuration...'
                    
                    try {
                        bat 'docker-compose config'
                        echo 'Docker Compose configuration is valid'
                    } catch (Exception e) {
                        echo "Docker Compose config error: ${e.getMessage()}"
                        throw e
                    }
                }
            }
        }
        
        stage('Docker Build and Deploy') {
            steps {
                script {
                    echo 'Building and deploying Docker containers with docker compose...'
                    
                    // Kiểm tra working directory
                    bat 'cd'
                    bat 'dir'
                    
                    // Kiểm tra Docker service (Docker Desktop)
                    bat 'tasklist | findstr "Docker Desktop" || echo "Docker Desktop not running"'
                    bat 'docker --version'
                    bat 'docker-compose --version'
                    
                    // Kiểm tra port availability
                    echo 'Checking port availability...'
                    bat 'netstat -ano | findstr :88 || echo "Port 88 is available"'
                    bat 'netstat -ano | findstr :1433 || echo "Port 1433 is available"'
                    
                    // Build và deploy với error handling từng bước
                    try {
                        echo 'Step 1: Stopping existing containers...'
                        bat "docker-compose down"
                        echo 'Step 1 completed: Docker-compose down'
                        
                        echo 'Step 2: Building and starting containers...'
                        bat "docker-compose up --build -d"
                        echo 'Step 2 completed: Docker-compose up'
                        
                        echo 'Step 3: Waiting for containers to start...'
                        sleep 30
                        
                        echo 'Step 4: Checking container status...'
                        bat 'docker ps'
                        echo 'Step 4 completed: Container status checked'
                        
                    } catch (Exception e) {
                        echo "Error in Docker deployment: ${e.getMessage()}"
                        echo "Step that failed: ${e.getMessage()}"
                        
                        echo "Attempting to show Docker logs..."
                        try {
                            bat 'docker-compose logs'
                        } catch (Exception logError) {
                            echo "No logs available: ${logError.getMessage()}"
                        }
                        
                        echo "Debug information:"
                        try {
                            bat 'docker-compose ps'
                        } catch (Exception psError) {
                            echo "Cannot get compose ps: ${psError.getMessage()}"
                        }
                        
                        try {
                            bat 'docker-compose config'
                        } catch (Exception configError) {
                            echo "Cannot get compose config: ${configError.getMessage()}"
                        }
                        
                        throw e
                    }
                }
            }
        }
        
        stage('Test Application') {
            steps {
                script {
                    echo 'Testing application health...'
                    
                    // Chờ thêm thời gian cho ứng dụng khởi động
                    sleep 10
                    
                    // Test HTTP response
                    try {
                        def response = bat(script: 'curl -s -o nul -w "%%{http_code}" http://localhost:88', returnStdout: true).trim()
                        echo "Application HTTP Status: ${response}"
                        
                        if (response == "200") {
                            echo "✅ Application is healthy!"
                        } else {
                            echo "⚠️ Application returned status: ${response}"
                        }
                    } catch (Exception e) {
                        echo "⚠️ Health check failed: ${e.getMessage()}"
                    }
                    
                    // Kiểm tra database connection
                    try {
                        bat 'docker exec mssql-db /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P Password123! -C -Q "SELECT 1" -b'
                        echo "✅ Database connection successful!"
                    } catch (Exception e) {
                        echo "⚠️ Database connection failed: ${e.getMessage()}"
                    }
                }
            }
        }
        
    }
    
    post {
        success {
            echo '🎉 Build succeeded!'
            echo '📊 Check SonarQube analysis results at: http://localhost:9000'
            echo '🌐 Application URL: http://localhost:88'
            echo '🐳 Docker containers are running'
            echo '🔧 Jenkins URL: http://localhost:2020'
        }
        unstable {
            echo '⚠️ Build unstable - check SonarQube configuration.'
        }
        always {
            echo '🧹 Cleaning up...'
            echo "Build completed at: ${new Date()}"
        }
    }
}