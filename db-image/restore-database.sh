#!/bin/bash

# Chờ SQL Server khởi động hoàn toàn (đủ 30s)
sleep 30s

# Kiểm tra xem cơ sở dữ liệu đã tồn tại chưa
if [ ! -f "/var/opt/mssql/data/BaiTapWeb.mdf" ]; then
    echo "Restoring database from /backups/BaiTapWeb.bak"
    /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -Q "RESTORE DATABASE BaiTapWeb FROM DISK = '/backups/BaiTapWeb.bak' WITH MOVE 'BaiTapWeb' TO '/var/opt/mssql/data/BaiTapWeb.mdf', MOVE 'BaiTapWeb_log' TO '/var/opt/mssql/data/BaiTapWeb_log.ldf'"
fi
