-- =============================================
-- DAY 4 NYC TAXI DASHBOARD - PORTFOLIO PROJECT
-- Created by: You (complete beginner Data Engineer)
-- Date: April 2026
-- =============================================

-- 1. Locations table
CREATE TABLE locations (
    location_id   INTEGER PRIMARY KEY,
    zone_name     VARCHAR(100)
);

INSERT INTO locations VALUES
(1, 'JFK Airport'),(2, 'Times Square'),(3, 'Central Park'),
(4, 'Penn Station'),(5, 'Brooklyn Bridge');

-- 2. Main taxi trips table
CREATE TABLE nyc_taxi_trips (
    trip_id               INTEGER PRIMARY KEY,
    pickup_datetime       TIMESTAMP,
    dropoff_datetime      TIMESTAMP,
    trip_distance         NUMERIC(5,2),
    fare_amount           NUMERIC(6,2),
    passenger_count       SMALLINT,
    pickup_location_id    INTEGER,
    dropoff_location_id   INTEGER
);

INSERT INTO nyc_taxi_trips VALUES
(1, '2023-10-01 09:00:00', '2023-10-01 09:45:00', 10.50, 35.00, 2, 1, 2),
(2, '2023-10-01 10:00:00', '2023-10-01 10:15:00',  1.20,  8.50, 1, 2, 3),
(3, '2023-10-01 11:00:00', '2023-10-01 11:20:00',  3.00, 15.00, 3, 3, 4),
(4, '2023-10-01 12:00:00', '2023-10-01 12:30:00',  4.50, 18.00, 1, 4, 5),
(5, '2023-10-01 13:00:00', '2023-10-01 13:50:00', 12.00, 40.00, 4, 1, 5),
(6, '2023-10-02 08:30:00', '2023-10-02 08:50:00',  2.80, 12.00, 2, 2, 4),
(7, '2023-10-02 09:15:00', '2023-10-02 09:40:00',  5.10, 22.50, 1, 3, 1),
(8, '2023-10-02 10:00:00', '2023-10-02 10:25:00',  1.80, 10.00, 3, 5, 2),
(9, '2023-10-02 11:30:00', '2023-10-02 11:55:00',  6.20, 25.00, 2, 4, 3),
(10,'2023-10-02 14:00:00', '2023-10-02 14:35:00',  8.00, 30.00, 1, 1, 3);

-- 3. Summary table
CREATE TABLE trip_summary (
    summary_id          SERIAL PRIMARY KEY,
    pickup_date         DATE,
    pickup_location_id  INTEGER,
    total_trips         INTEGER,
    total_fare          NUMERIC(10,2),
    avg_fare            NUMERIC(6,2),
    total_distance      NUMERIC(8,2)
);

INSERT INTO trip_summary (pickup_date, pickup_location_id, total_trips, total_fare, avg_fare, total_distance)
SELECT 
    DATE(pickup_datetime),
    pickup_location_id,
    COUNT(*),
    SUM(fare_amount),
    AVG(fare_amount),
    SUM(trip_distance)
FROM nyc_taxi_trips
GROUP BY DATE(pickup_datetime), pickup_location_id;

-- 4. Daily summary view
CREATE VIEW v_daily_summary AS
SELECT 
    DATE(pickup_datetime) AS pickup_date,
    COUNT(*) AS total_trips,
    SUM(fare_amount) AS total_revenue,
    AVG(fare_amount) AS avg_fare
FROM nyc_taxi_trips
GROUP BY DATE(pickup_datetime);

-- 5. Materialized view (fast dashboard)
CREATE MATERIALIZED VIEW mv_zone_performance AS
SELECT 
    p.zone_name,
    COUNT(*) AS total_trips,
    SUM(t.fare_amount) AS total_fare,
    AVG(t.fare_amount) AS avg_fare,
    SUM(t.trip_distance) AS total_distance
FROM nyc_taxi_trips t
JOIN locations p ON t.pickup_location_id = p.location_id
GROUP BY p.zone_name;