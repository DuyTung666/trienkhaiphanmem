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
        SONAR_HOST_URL = "http://sonarqube-server:9000"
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
                sh 'dotnet tool install --global dotnet-sonarscanner'
            }
        }
        
        stage('SonarQube Prepare') {
            steps {
                script {
                    // Stage này chỉ dùng để chuẩn bị phân tích SonarQube và build
                    withSonarQubeEnv('SonarQube') {
                        withEnv(["PATH+DOTNET_TOOLS=${HOME}/.dotnet/tools"]) {
                            echo "Preparing SonarQube analysis..."
                            sh "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\" /d:sonar.host.url=\"${env.SONAR_HOST_URL}\""
                        }
                    }
                }
            }
        }

        stage('Build & Test') {
            steps {
                echo 'Cleaning NuGet cache, restoring, building and testing...'
                sh 'dotnet nuget locals all --clear'
                sh 'dotnet restore'
                sh 'dotnet build'
                sh 'dotnet test --no-build --verbosity normal'
            }
        }
        
        stage('SonarQube Publish') {
            steps {
                script {
                    // Stage này chỉ dùng để kết thúc và đẩy kết quả lên SonarQube
                    withSonarQubeEnv('SonarQube') {
                        withEnv(["PATH+DOTNET_TOOLS=${HOME}/.dotnet/tools"]) {
                            echo "Publishing SonarQube analysis results..."
                            sh "dotnet sonarscanner end /d:sonar.login=\"${env.SONAR_AUTH_TOKEN}\""
                        }
                    }
                }
            }
        }
        
        stage('Docker Build and Deploy') {
            agent {
                docker {
                    image 'docker/compose:latest'
                    args '-v /var/run/docker.sock:/var/run/docker.sock'
                }
            }
            steps {
                echo 'Building and deploying Docker containers with docker-compose...'
                sh "docker-compose down"
                sh "docker-compose up --build -d"
            }
        }
    }
    
    post {
        success {
            echo 'Build succeeded!'
            echo 'Check SonarQube analysis results at: http://sonarqube-server:9000'
        }
        failure {
            echo 'Build failed! Check the console output for detailed error information.'
        }
        unstable {
            echo 'Build unstable - check SonarQube configuration.'
        }
    }
}