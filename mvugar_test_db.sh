#!/bin/bash

# load env variables
set -a
source .env
set +a

echo "======================================="
echo "        mvugar DB Test Starting 🚀      "
echo "======================================="

echo ""
echo "→ Testing MySQL..."
docker exec mvugar_mysql mysql -uroot -p$MYSQL_ROOT_PASSWORD -e "SELECT 'MySQL OK' as result;" \
&& echo "MySQL connection SUCCESS" || echo "MySQL test FAILED"

echo ""
echo "→ Testing PostgreSQL..."
docker exec mvugar_postgres psql -U $POSTGRES_USER -d $POSTGRES_DB -c "SELECT 'Postgres OK';" \
&& echo "PostgreSQL connection SUCCESS" || echo "PostgreSQL test FAILED"

echo ""
echo "→ Testing MongoDB..."
docker exec mvugar_mongo mongosh --eval "db.runCommand({ ping: 1 })" \
&& echo "MongoDB connection SUCCESS" || echo "MongoDB test FAILED"

echo ""
echo "→ Testing ClickHouse..."
docker exec mvugar_clickhouse clickhouse-client --query "SELECT 'ClickHouse OK';" \
&& echo "ClickHouse connection SUCCESS" || echo "ClickHouse test FAILED"

echo ""
echo "======================================="
echo "       mvugar DB Test Finished ✅       "
echo "======================================="
