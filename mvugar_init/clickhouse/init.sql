-- mvugar_init/clickhouse/init.sql

CREATE DATABASE IF NOT EXISTS mvugar_db;

USE mvugar_db;

CREATE TABLE flight_sales
(
    id UInt32,
    flight_no String,
    origin String,
    destination String,
    price Float32,
    sale_date Date
)
ENGINE = MergeTree
ORDER BY id;

INSERT INTO flight_sales VALUES
(1,'J276','GYD','IST',120,'2026-04-01'),
(2,'J277','IST','GYD',115,'2026-04-02'),
(3,'J500','GYD','DXB',220,'2026-04-02'),
(4,'J501','DXB','GYD',210,'2026-04-03');

SELECT * FROM flight_sales;