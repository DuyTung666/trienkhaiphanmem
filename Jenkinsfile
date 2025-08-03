pipeline {
    agent any
    
    environment {
        // Docker configuration - COMMENTED FOR TESTING
        // DOCKER_REGISTRY = "an27122005"
        // IMAGE_NAME = "Ecommerce"
        // IMAGE_TAG = "${env.BUILD_NUMBER}"
        
        // SonarQube configuration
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
                    def scannerHome = tool 'SonarScanner for .NET'
                    withSonarQubeEnv('SonarQube') {
                        bat "\"${scannerHome}\\SonarScanner.MSBuild.exe\" begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\""
                        bat "dotnet build"
                        bat "\"${scannerHome}\\SonarScanner.MSBuild.exe\" end"
                    }
                }
            }
        }
        
        // COMMENTED: Docker Build Stage - FOR TESTING ONLY
        /*
        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'
                script {
                    try {
                        // Kiểm tra Docker
                        bat 'docker --version'
                        bat 'docker info'
                        
                        // Kiểm tra files
                        bat 'dir'
                        bat 'type Dockerfile'
                        
                        // Build Docker image với tên đầy đủ (lowercase)
                        def imageName = "${env.DOCKER_REGISTRY}/${env.IMAGE_NAME}:${env.IMAGE_TAG}"
                        def latestImageName = "${env.DOCKER_REGISTRY}/${env.IMAGE_NAME}:latest"
                        
                        echo "Building image: ${imageName}"
                        bat "docker build -t ${imageName} ."
                        
                        // Tag as latest
                        echo "Tagging as latest: ${latestImageName}"
                        bat "docker tag ${imageName} ${latestImageName}"
                        
                        // Kiểm tra images đã build
                        bat 'docker images | findstr an27122005'
                        
                        echo 'Docker image built successfully!'
                    } catch (Exception e) {
                        echo 'Docker build failed: ' + e.getMessage()
                        echo 'Please ensure Docker is installed and running on Jenkins server'
                        currentBuild.result = 'FAILURE'
                        error('Docker build failed')
                    }
                }
            }
        }
        */
        
        // COMMENTED: Docker Push Stage - FOR TESTING ONLY
        /*
        stage('Push to Docker Hub') {
            steps {
                echo 'Pushing to Docker Hub...'
                script {
                    try {
                        withCredentials([usernamePassword(credentialsId: 'docker-hub-credentials', usernameVariable: 'DOCKER_USERNAME', passwordVariable: 'DOCKER_PASSWORD')]) {
                            // Login to Docker Hub
                            bat 'echo %DOCKER_PASSWORD% | docker login -u %DOCKER_USERNAME% --password-stdin'
                            
                            // Kiểm tra images trước khi push
                            bat 'docker images | findstr an27122005'
                            
                            def imageName = "${env.DOCKER_REGISTRY}/${env.IMAGE_NAME}:${env.IMAGE_TAG}"
                            def latestImageName = "${env.DOCKER_REGISTRY}/${env.IMAGE_NAME}:latest"
                            
                            // Push images
                            echo "Pushing image: ${imageName}"
                            bat "docker push ${imageName}"
                            
                            echo "Pushing latest image: ${latestImageName}"
                            bat "docker push ${latestImageName}"
                            
                            echo 'Docker images pushed successfully!'
                        }
                    } catch (Exception e) {
                        echo 'Docker push failed: ' + e.getMessage()
                        echo 'Please check Docker Hub credentials and network connection'
                        currentBuild.result = 'FAILURE'
                        error('Docker push failed')
                    }
                }
            }
        }
        */
    }
    
    post {
        success {
            echo 'Build succeeded!'
            echo 'SonarQube analysis completed. Check: http://localhost:9000'
            // COMMENTED: Docker message - FOR TESTING ONLY
            // echo "Docker images pushed to: ${env.DOCKER_REGISTRY}/${env.IMAGE_NAME}:${env.IMAGE_TAG}"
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