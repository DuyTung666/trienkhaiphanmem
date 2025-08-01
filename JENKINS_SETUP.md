# Hướng Dẫn Thiết Lập Jenkins CI/CD

## Yêu Cầu Hệ Thống

### 1. Yêu Cầu Máy Chủ Jenkins
- Jenkins 2.387+ với các plugins sau:
  - Git Plugin
  - Pipeline Plugin
  - Blue Ocean Plugin
  - DotNet CLI Plugin
  - Docker Plugin
  - Credentials Plugin

### 2. Yêu Cầu Hệ Thống
- .NET 8.0 SDK
- Docker
- Git

## Thiết Lập Thông Tin Xác Thực Jenkins

### 1. Chuỗi Kết Nối Cơ Sở Dữ Liệu
- **ID**: `db-connection-string`
- **Loại**: Secret text
- **Giá trị**: `Server=your-server;Database=BaiTapWeb;User ID=your-user;Password=your-password;Encrypt=False;TrustServerCertificate=True;`

### 2. Cấu Hình RazorPay
- **ID**: `razorpay-key-id`
- **Loại**: Secret text
- **Giá trị**: `rzp_test_Rd71rbAt3bnNgF`

- **ID**: `razorpay-key-secret`
- **Loại**: Secret text
- **Giá trị**: `tqcQ4WdrCKZ1GvfvA4euG5I3`

### 3. Thông Tin Xác Thực Docker Registry
- **ID**: `docker-registry-credentials`
- **Loại**: Username with password
- **Tên đăng nhập**: `your-docker-username`
- **Mật khẩu**: `your-docker-password`

### 4. Token Truy Cập Cá Nhân Git
- **ID**: `git-pat`
- **Loại**: Secret text
- **Giá trị**: `your-git-personal-access-token`

## Cấu Hình Pipeline

### 1. Tạo Pipeline Mới
1. Vào Jenkins Dashboard
2. Nhấp "New Item"
3. Chọn "Pipeline"
4. Đặt tên: `EcommerceShop-CI-CD`

### 2. Cấu Hình Pipeline
1. **Chung**:
   - Chọn "GitHub project" nếu sử dụng GitHub
   - URL Dự án: `https://github.com/your-username/your-repo`

2. **Kích Hoạt Build**:
   - Chọn "Poll SCM" với lịch trình: `H/5 * * * *` (kiểm tra mỗi 5 phút)
   - Hoặc thiết lập webhook từ Git repository

3. **Pipeline**:
   - Định nghĩa: "Pipeline script from SCM"
   - SCM: Git
   - URL Repository: `https://github.com/your-username/your-repo`
   - Thông tin xác thực: Chọn Git PAT credential
   - Chỉ định nhánh: `*/main`
   - Đường dẫn script: `Jenkinsfile`

## Biến Môi Trường

Cập nhật các biến môi trường trong Jenkinsfile:

```groovy
environment {
    DOCKER_REGISTRY = 'your-registry.com' // Thay đổi theo registry của bạn
    DOCKER_IMAGE_NAME = 'ecommerce-shop'
    DOCKER_TAG = 'latest'
    CONTAINER_NAME = 'ecommerce-shop-container'
}
```

## Chiến Lược Nhánh

### Nhánh Chính (Sản Xuất)
- Tự động triển khai lên môi trường sản xuất khi push vào main
- Chạy đầy đủ pipeline: build, test, quét bảo mật, build docker, triển khai

### Nhánh Phát Triển (Staging)
- Triển khai lên môi trường staging
- Chạy build và test, nhưng không push lên sản xuất

### Nhánh Tính Năng
- Chỉ chạy build và test
- Không triển khai

## Cân Nhắc Bảo Mật

### 1. Quản Lý Bí Mật
- Tất cả dữ liệu nhạy cảm được lưu trong Jenkins Credentials
- Không hardcode mật khẩu trong code
- Sử dụng biến môi trường cho cấu hình

### 2. Bảo Mật Cơ Sở Dữ Liệu
- Sử dụng chuỗi kết nối từ Jenkins credentials
- Bật SSL cho kết nối cơ sở dữ liệu
- Sao lưu cơ sở dữ liệu thường xuyên

### 3. Bảo Mật Docker
- Quét Docker images để tìm lỗ hổng bảo mật
- Sử dụng thẻ image cụ thể thay vì 'latest'
- Triển khai ký image

## Giám Sát Và Ghi Log

### 1. Log Ứng Dụng
```bash
# Xem log ứng dụng
docker logs ecommerce-shop-container-prod

# Theo dõi log
docker logs -f ecommerce-shop-container-prod
```

### 2. Log Jenkins
- Log pipeline có sẵn trong Jenkins Blue Ocean
- Lịch sử build và đầu ra console
- Kết quả test và báo cáo độ phủ

## Khắc Phục Sự Cố

### Các Vấn Đề Thường Gặp

1. **Lỗi Build**
   - Kiểm tra phiên bản .NET SDK
   - Xác minh tất cả dependencies đã được restore
   - Kiểm tra lỗi biên dịch

2. **Lỗi Build Docker**
   - Đảm bảo Docker daemon đang chạy
   - Kiểm tra cú pháp Dockerfile
   - Xác minh file .dockerignore

3. **Lỗi Migration Cơ Sở Dữ Liệu**
   - Xác minh chuỗi kết nối
   - Kiểm tra khả năng truy cập máy chủ cơ sở dữ liệu
   - Đảm bảo EF Core tools đã được cài đặt

4. **Lỗi Triển Khai**
   - Kiểm tra cổng container
   - Xác minh biến môi trường
   - Kiểm tra kết nối mạng Docker

### Lệnh Hữu Ích

```bash
# Kiểm tra Jenkins agent
java -version
dotnet --version
docker --version

# Test build Docker cục bộ
docker build -t ecommerce-shop:test .

# Chạy ứng dụng cục bộ
docker run -p 8080:80 ecommerce-shop:test

# Kiểm tra workspace Jenkins
ls -la /var/lib/jenkins/workspace/
```

## Tối Ưu Hóa Hiệu Suất

### 1. Tối Ưu Hóa Build
- Sử dụng Docker layer caching
- Triển khai thực thi test song song
- Tối ưu hóa file .dockerignore

### 2. Tối Ưu Hóa Triển Khai
- Sử dụng Docker multi-stage builds
- Triển khai health checks
- Sử dụng rolling updates để triển khai không downtime

## Sao Lưu Và Khôi Phục

### 1. Sao Lưu Cơ Sở Dữ Liệu
```bash
# Tạo script sao lưu
docker exec sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P YourStrong@Passw0rd -Q "BACKUP DATABASE BaiTapWeb TO DISK = '/var/opt/mssql/backup/backup.bak'"
```

### 2. Sao Lưu Ứng Dụng
- Sao lưu Docker images
- Sao lưu file cấu hình
- Sao lưu workspace Jenkins

## Hỗ Trợ

Nếu gặp vấn đề, hãy kiểm tra:
1. Log Jenkins
2. Log Docker
3. Log ứng dụng
4. Kết nối mạng
5. Cấu hình thông tin xác thực 