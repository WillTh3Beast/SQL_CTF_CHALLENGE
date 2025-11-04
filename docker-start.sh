#!/bin/bash
set -e

echo "Starting initialization..."

# Remove old MySQL data
rm -rf /var/lib/mysql/*
rm -rf /var/run/mysqld/*

# Change www-data shell to bash
usermod -s /bin/bash www-data

# Set up MySQL directories as www-data
mkdir -p /var/lib/mysql /var/run/mysqld /var/log/mysql
chown -R www-data:www-data /var/lib/mysql /var/run/mysqld /var/log/mysql
chmod 755 /var/lib/mysql
chmod 777 /var/run/mysqld

# Make web directory owned by www-data
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

echo "Initializing MySQL as www-data..."
# Run mysqld --initialize as www-data without the --user flag
runuser -u www-data -- mysqld --initialize-insecure --datadir=/var/lib/mysql

# Start MySQL as www-data temporarily
echo "Starting MySQL temporarily as www-data..."
runuser -u www-data -- mysqld --datadir=/var/lib/mysql &
MYSQL_PID=$!

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
for i in {1..30}; do
    if mysqladmin ping -h localhost >/dev/null 2>&1; then
        echo "MySQL is ready!"
        break
    fi
    sleep 2
done

sleep 2

echo "Running initial SQL..."
mysql -u root < /docker-entrypoint-initdb.d/init.sql

echo "Granting FILE privilege to appuser..."
#mysql -u root -e "GRANT FILE ON *.* TO 'appuser'@'localhost'; FLUSH PRIVILEGES;"
#mysql -u root -e "GRANT FILE ON *.* TO 'appuser'@'%'; FLUSH PRIVILEGES;"

#echo "Verifying privileges..."
#mysql -u root -e "SHOW GRANTS FOR 'appuser'@'localhost';"
#echo "Verifying database..."
#mysql -u root -e "USE appdb; SELECT * FROM users;"

#echo "Testing INTO OUTFILE..."
#mysql -u root -e "SELECT 'test' INTO OUTFILE '/var/www/html/init-test.txt';"
#ls -la /var/www/html/init-test.txt
#rm -f /var/www/html/init-test.txt

echo "Shutting down temporary MySQL..."
mysqladmin -u root shutdown
wait $MYSQL_PID || true

echo "MySQL initialization complete!"

# Start supervisord
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
