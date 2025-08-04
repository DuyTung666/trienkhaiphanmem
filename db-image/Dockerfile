# Sử dụng image cơ bản của SQL Server
FROM mcr.microsoft.com/mssql/server:2019-latest

# Sao chép script restore vào image và đặt quyền thực thi
# Chú ý: đường dẫn đích đã được sửa thành /var/opt/mssql/
COPY restore-database.sh /var/opt/mssql/restore-database.sh
RUN chmod +x /var/opt/mssql/restore-database.sh

# Sửa CMD để chạy script restore trước và khởi động dịch vụ SQL Server
# Chú ý: đường dẫn script đã được sửa
CMD ["/bin/bash", "-c", "/var/opt/mssql/restore-database.sh & /opt/mssql/bin/sqlservr"]