pipeline {
    agent any
    
    tools {
        dotnetsdk 'dotnet-sdk-8.0' 
        nodejs 'nodejs-24.5.0'
        msbuildsqrunner 'sonar-scanner-msbuild'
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
                withEnv(['PATH+DOTNET=/var/jenkins_home/.dotnet/tools']) {
                    script {
                        withSonarQubeEnv('SonarQube') {
                            sh 'dotnet tool install --global dotnet-sonarscanner'
                            sh "dotnet sonarscanner begin /k:\"${env.SONAR_PROJECT_KEY}\" /n:\"${env.SONAR_PROJECT_NAME}\" /v:\"${env.BUILD_NUMBER}\" /d:sonar.javascript.node.maxspace=4096"
                            sh "dotnet build"
                            sh "dotnet sonarscanner end"
                        }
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