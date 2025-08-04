pipeline {
    agent any
    
    tools {
        dotnetsdk 'dotnet-sdk-8.0'
        nodejs 'nodejs-24.5.0'
    }
    
    environment {
        DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1"
        DOCKER_REGISTRY = "an27122005"
        IMAGE_NAME = "ecommerce"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        SONAR_PROJECT_KEY = "Ecommerce"
        SONAR_PROJECT_NAME = "Ecommerce"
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
                sh 'dotnet test --no-build --verbosity normal'
            }
        }
        
        stage('SonarQube Analysis') {
            steps {
                script {
                    withSonarQubeEnv('SonarQube') {
                        // Thêm thư mục công cụ .NET vào PATH để có thể gọi dotnet-sonarscanner
                        withEnv(["PATH+DOTNET_TOOLS=${HOME}/.dotnet/tools"]) {
                            echo "Starting SonarQube analysis..."

                            def sonarHostUrl = env.SONAR_HOST_URL
                            def sonarAuthToken = env.SONAR_AUTH_TOKEN

                            // Bắt đầu phân tích
                            sh "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.login=\"${sonarAuthToken}\" /d:sonar.host.url=\"${sonarHostUrl}\""

                            // Build dự án
                            sh 'dotnet build'

                            // Chạy test (nếu bạn muốn phân tích kết quả test)
                            sh 'dotnet test'

                            // Kết thúc phân tích
                            sh "dotnet sonarscanner end /d:sonar.login=\"${sonarAuthToken}\""
                            
                            echo "SonarQube analysis completed!"
                        }
                    }
                }
            }
        }
        
        stage('Docker Build and Deploy') {
            steps {
                echo 'Building and deploying Docker containers with docker-compose...'
                sh 'apt-get update'
                sh 'apt-get install -y docker-compose'
                sh "docker-compose down"
                sh "docker-compose up --build -d"
            }
        }
    }
    
    post {
        success {
            echo 'Build succeeded!'
            echo 'SonarQube analysis completed. Check: http://sonarqube:9000'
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