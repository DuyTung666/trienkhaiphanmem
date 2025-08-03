pipeline {
    agent any
    
    tools {
        dotnetsdk 'dotnet-sdk-8.0' 
    }

    environment {
        // Docker configuration - COMMENTED FOR TESTING
        // DOCKER_REGISTRY = "an27122005"
        // IMAGE_NAME = "Ecommerce"
        // IMAGE_TAG = "${env.BUILD_NUMBER}"
        
        DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1"
        // SonarQube configuration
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
                echo 'Running SonarQube analysis...'
                script {
                    def scannerHome = tool 'SonarScanner for .NET'
                    withSonarQubeEnv('SonarQube') {
                        sh "\"${scannerHome}\\SonarScanner.MSBuild.exe\" begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\""
                        sh "dotnet build"
                        sh "\"${scannerHome}\\SonarScanner.MSBuild.exe\" end"
                    }
                }
            }
        }
        
        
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