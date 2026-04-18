#!/usr/bin/env bash
set -e

echo "mvugar data stack hazırdır 🚀"
echo "MySQL     -> localhost:${MVUGAR_MYSQL_PORT}"
echo "Postgres  -> localhost:${MVUGAR_POSTGRES_PORT}"
echo "MongoDB   -> localhost:${MVUGAR_MONGO_PORT}"
echo "ClickHouse-> localhost:${MVUGAR_CLICKHOUSE_HTTP_PORT}"

exec "$@"