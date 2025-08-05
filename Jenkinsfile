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
        
        stage('Cleanup Old Containers') {
            steps {
                script {
                    echo 'Stopping and removing old containers...'
                    // Dừng và xóa container mssql-db nếu nó tồn tại
                    def stopRm = { name ->
                        def stopResult = bat(script: "docker stop ${name}", returnStatus: true)
                        if (stopResult != 0) {
                            echo "Container ${name} not found or already stopped"
                        }
                        def rmResult = bat(script: "docker rm ${name}", returnStatus: true)
                        if (rmResult != 0) {
                            echo "Container ${name} not found or already removed"
                        }
                    }
                    stopRm('mssql-db')
                    stopRm('ecommerce-ci-cd-Ecommerce-1')
                    // Dừng tất cả containers từ docker-compose, không fail nếu không có gì để stop
                    def composeDown = bat(script: 'docker-compose down', returnStatus: true)
                    if (composeDown != 0) {
                        echo "No containers to stop with docker-compose or docker-compose not found"
                    }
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
        
        stage('Docker Build and Deploy') {
            steps {
                script {
                    echo 'Building and deploying Docker containers with docker compose...'
                    bat "docker-compose down"
                    bat "docker-compose up --build -d"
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
        failure {
            echo '❌ Build failed! Check the console output for detailed error information.'
            echo '🔍 Common issues:'
            echo '   - Docker not running'
            echo '   - Port 88 or 1433 already in use'
            echo '   - Database connection issues'
            echo '   - Jenkins not running on http://localhost:2020'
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