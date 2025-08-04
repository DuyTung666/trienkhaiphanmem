# Sử dụng image SQL Server 2022 chính thức làm base
FROM mcr.microsoft.com/mssql/server:2019-latest

# Sao chép script restore vào image và đặt quyền thực thi
COPY restore-database.sh /usr/src/restore-database.sh
RUN chmod +x /usr/src/restore-database.sh

# Sửa CMD để chạy script restore trước và khởi động dịch vụ SQL Server
CMD ["/bin/bash", "-c", "/usr/src/restore-database.sh & /opt/mssql/bin/sqlservr"]
RUN apt-get update && \
    apt-get install -y apt-transport-https curl gnupg && \
    curl https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /usr/share/keyrings/microsoft.gpg && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/22.04/prod jammy main" | tee /etc/apt/sources.list.d/mssql-tools.list && \
    apt-get update && \
    apt-get install -y mssql-tools18 unixodbc-dev && \
    rm -rf /var/lib/apt/lists/*

 USER mssql
