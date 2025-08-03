# Sử dụng image SQL Server 2022 chính thức làm base
FROM mcr.microsoft.com/mssql/server:2022-latest

# Chuyển sang user root để có quyền cài đặt
USER root

# Cài đặt các gói phụ thuộc và mssql-tools
# Các bước này đảm bảo rằng công cụ sqlcmd được cài đặt trong image
# giúp healthcheck chạy thành công.
RUN apt-get update && \
    apt-get install -y apt-transport-https curl gnupg && \
    curl https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /usr/share/keyrings/microsoft.gpg && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/22.04/prod jammy main" | tee /etc/apt/sources.list.d/mssql-tools.list && \
    apt-get update && \
    apt-get install -y mssql-tools18 unixodbc-dev && \
    rm -rf /var/lib/apt/lists/*

# Chuyển về user mặc định của image sau khi cài đặt xong
# USER mssql
