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
                        // Khối này thêm thư mục công cụ .NET vào PATH
                        withEnv(["PATH+DOTNET_TOOLS=${HOME}/.dotnet/tools"]) {
                            echo "Starting SonarQube analysis..."

                            // Cần phải định nghĩa các biến này một lần nữa để Jenkins sandbox chấp nhận
                            // Các biến này được inject bởi withSonarQubeEnv
                            def sonarHostUrl = env.SONAR_HOST_URL
                            def sonarAuthToken = env.SONAR_AUTH_TOKEN

                            // Bước 1: Cài đặt công cụ dotnet-sonarscanner
                            sh 'dotnet tool install --global dotnet-sonarscanner'
    
                            // Bước 2: Bắt đầu phân tích
                            // Truyền các tham số host.url và login token một cách tường minh
                            sh "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.login=\"${sonarAuthToken}\" /d:sonar.host.url=\"${sonarHostUrl}\""
    
                            // Bước 3: Build dự án.
                            sh 'dotnet build'
    
                            // Bước 4: Chạy Unit tests để thu thập dữ liệu coverage và test results
                            sh 'dotnet test'
    
                            // Bước 5: Kết thúc phân tích và gửi dữ liệu lên SonarQube
                            // Cần truyền lại login token ở lệnh end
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
                sh 'sudo apt-get update'
                sh 'sudo apt-get install -y docker-compose'
                sh "docker-compose down"
                sh "docker-compose up --build -d"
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