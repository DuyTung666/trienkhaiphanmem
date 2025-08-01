pipeline {
    agent any
    
    environment {
        // Basic environment variables
        DOTNET_VERSION = '8.0'
        DOCKER_IMAGE_NAME = 'ecommerce-shop'
        DOCKER_TAG = 'latest'
        CONTAINER_NAME = 'ecommerce-shop-container'
        
        // Database connection string (có thể thêm vào Jenkins credentials sau)
        DB_CONNECTION_STRING = 'Server=BachAn\\SQLEXPRESS;Database=BaiTapWeb;User ID=an27122005;Password=An27122005@;Encrypt=False;TrustServerCertificate=True;'
    }
    
    stages {
        stage('Checkout') {
            steps {
                script {
                    // Checkout code từ GitHub private repository
                    checkout scm
                    echo "Checking out code from GitHub repository"
                }
            }
        }
        
        stage('Restore Dependencies') {
            steps {
                script {
                    echo "Restoring .NET dependencies..."
                    sh 'dotnet restore'
                }
            }
        }
        
        stage('Build') {
            steps {
                script {
                    echo "Building application..."
                    sh 'dotnet build --no-restore --configuration Release'
                }
            }
        }
        
        stage('Test') {
            steps {
                script {
                    echo "Running tests..."
                    // Tìm và chạy tất cả test projects nếu có
                    sh '''
                        find . -name "*.Tests.csproj" -o -name "*Test.csproj" | while read testproj; do
                            echo "Running tests in $testproj"
                            dotnet test "$testproj" --no-build --configuration Release --verbosity normal
                        done
                    '''
                }
            }
            post {
                always {
                    // Publish test results nếu có
                    publishTestResults testResultsPattern: '**/TestResults/*.xml'
                }
            }
        }
        
        stage('Database Migration') {
            steps {
                script {
                    echo "Running database migrations..."
                    sh '''
                        # Tạo migration script
                        dotnet ef migrations script --idempotent --output migration.sql
                        
                        # Chạy migrations (chỉ khi có connection string)
                        if [ ! -z "$DB_CONNECTION_STRING" ]; then
                            dotnet ef database update
                        else
                            echo "Skipping database migration - no connection string provided"
                        fi
                    '''
                }
            }
        }
        
        stage('Build Docker Image') {
            steps {
                script {
                    echo "Building Docker image..."
                    
                    // Build Docker image
                    sh "docker build -t ${DOCKER_IMAGE_NAME}:${DOCKER_TAG} ."
                }
            }
        }
        
        stage('Deploy') {
            when {
                branch 'main' // Chỉ deploy khi ở branch main
            }
            steps {
                script {
                    echo "Deploying application..."
                    
                    // Stop existing container
                    sh "docker stop ${CONTAINER_NAME} || true"
                    sh "docker rm ${CONTAINER_NAME} || true"
                    
                    // Run new container
                    sh '''
                        docker run -d \
                            --name ${CONTAINER_NAME} \
                            -p 80:80 \
                            -p 443:443 \
                            -e "ASPNETCORE_ENVIRONMENT=Production" \
                            -e "ConnectionStrings__DefaultConnection=${DB_CONNECTION_STRING}" \
                            ${DOCKER_IMAGE_NAME}:${DOCKER_TAG}
                    '''
                }
            }
        }
    }
    
    post {
        always {
            // Cleanup
            echo "Cleaning up workspace..."
            cleanWs()
        }
        success {
            echo "Pipeline completed successfully!"
        }
        failure {
            echo "Pipeline failed!"
        }
        unstable {
            echo "Pipeline is unstable!"
        }
    }
} 