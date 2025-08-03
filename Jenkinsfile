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
                withEnv(['PATH+DOTNET=/var/jenkins_home/.dotnet/tools']) {
                    echo 'Running tests...'
                    sh 'dotnet test --no-build --verbosity normal'
                }
            }
        }
        
        stage('SonarQube Analysis') {
            steps {
                script {
                    withSonarQubeEnv('SonarQube') {
                        echo "Starting SonarQube analysis..."
                        
                        // Sử dụng MSBuild SonarScanner thay vì dotnet tool
                        def scannerHome = tool 'SonarScanner for .NET'
                        withEnv(['PATH+DOTNET=/var/jenkins_home/.dotnet/tools']) {
                            sh "\"${scannerHome}/SonarScanner.MSBuild.exe\" begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\""
                            sh "dotnet build"
                            sh "\"${scannerHome}/SonarScanner.MSBuild.exe\" end"
                        }
                        
                        echo "SonarQube analysis completed!"
                    }
                }
            }
        }
        
        stage('Docker Build and Deploy') {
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