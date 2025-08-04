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

        // Cập nhật lại URL SonarQube dựa trên tên container
        SONAR_HOST_URL = "http://localhost:9000"
    }
    
    stages {
        stage('SCM') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }
        
        stage('Setup Tools') {
            steps {
                echo 'Installing dotnet-sonarscanner...'
                bat 'dotnet tool install --global dotnet-sonarscanner'
            }
        }
        
        stage('SonarQube Prepare') {
            steps {
                script {
                    // Stage này chỉ dùng để chuẩn bị phân tích SonarQube và build
                    withSonarQubeEnv('SonarQube') {
                        withEnv(["PATH+DOTNET_TOOLS=${env.USERPROFILE}/.dotnet/tools"]) {
                            echo "Preparing SonarQube analysis..."
                            bat "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\" /d:sonar.host.url=\"${env.SONAR_HOST_URL}\""
                        }
                    }
                }
            }
        }

        stage('Build & Test') {
            steps {
                echo 'Cleaning NuGet cache, restoring, building and testing...'
                bat 'dotnet nuget locals all --clear'
                bat 'dotnet restore'
                bat 'dotnet build'
                bat 'dotnet test --no-build --verbosity normal'
            }
        }
        
        stage('SonarQube Publish') {
            steps {
                script {
                    // Stage này chỉ dùng để kết thúc và đẩy kết quả lên SonarQube
                    withSonarQubeEnv('SonarQube') {
                        withEnv(["PATH+DOTNET_TOOLS=${env.USERPROFILE}/.dotnet/tools"]) {
                            echo "Publishing SonarQube analysis results..."
                            bat "dotnet sonarscanner end /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\""
                        }
                    }
                }
            }
        }
        
        stage('Docker Build and Deploy') {
            
            steps {
                echo 'Building and deploying Docker containers with docker compose...'
                bat "docker-compose down"
                bat "docker-compose up --build -d"
            }
        
        stage('Restore Database') {
            steps {
                echo 'Restoring database from .bak file to SQL Server on Windows...'
                bat 'sqlcmd -S localhost -U sa -P Password123! -Q "RESTORE DATABASE [BaiTapWeb] FROM DISK=\'D:\\EcommerceS\\backups\\BaiTapWeb.bak\' WITH REPLACE"'
            }
        }
        }
    }
    
    post {
        success {
            echo 'Build succeeded!'
            echo 'Check SonarQube analysis results at: http://localhost:9000'
        }
        failure {
            echo 'Build failed! Check the console output for detailed error information.'
        }
        unstable {
            echo 'Build unstable - check SonarQube configuration.'
        }
    }
}