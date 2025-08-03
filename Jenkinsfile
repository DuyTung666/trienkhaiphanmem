pipeline {
    agent any
    
    environment {
        // Docker configuration
        DOCKER_REGISTRY = "an27122005"
        IMAGE_NAME = "Ecommerce"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        SONAR_PROJECT_KEY = "EcommerceShop"
        SONAR_PROJECT_NAME = "Ecommerce Shop"
    }
    
    stages {
        stage('SCM') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }
        
        stage('Test') {
            steps {
                echo 'Running tests...'
                bat 'dotnet test --no-build --verbosity normal'
            }
        }
        
        stage('SonarQube Analysis') {
            steps {
                echo 'Running SonarQube analysis...'
                script {
                    withSonarQubeEnv('SonarQube') {
                        sh 'dotnet tool install --global dotnet-sonarscanner'
                        withEnv(['PATH+DOTNET=/var/jenkins_home/.dotnet/tools']) {
                            sh "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.javascript.node.maxspace=4096"
                            sh "dotnet build"
                            sh "dotnet sonarscanner end"
                        }
                    }
                }
            }
        }
        
        // Stage mới để build và triển khai bằng Docker Compose
        stage('Docker Build and Deploy') {
            steps {
                echo 'Building and deploying Docker containers with docker-compose...'
                script {
                    // Dừng và xóa các container cũ
                    sh "docker-compose down" 
                    // Build và khởi chạy các container mới dựa trên docker-compose.yml
                    sh "docker-compose up --build -d"
                }
            }
        }
    }
    
    post {
        success {
            echo 'Build succeeded!'
            echo 'SonarQube analysis completed. Check: http://localhost:9000'
        }
        failure {
            echo 'Build failed!'
            echo 'Check the console output for detailed error information'
        }
        unstable {
            echo 'Build unstable - check SonarQube configuration'
        }
    }
}