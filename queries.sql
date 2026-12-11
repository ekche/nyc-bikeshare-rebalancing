-- NYC Citi Bike, July 2026: weekday morning rebalancing analysis
-- Run: sqlite3 bikeshare.db < queries.sql  (after downloading the July 2026 files into data/)

CREATE TABLE IF NOT EXISTS trips (
  ride_id TEXT, rideable_type TEXT, started_at TEXT, ended_at TEXT,
  start_station_name TEXT, start_station_id TEXT,
  end_station_name TEXT, end_station_id TEXT,
  start_lat REAL, start_lng REAL, end_lat REAL, end_lng REAL,
  member_casual TEXT
);
.mode csv
.import --skip 1 data/202607-citibike-tripdata_1.csv trips
.import --skip 1 data/202607-citibike-tripdata_2.csv trips
.import --skip 1 data/202607-citibike-tripdata_3.csv trips
.import --skip 1 data/202607-citibike-tripdata_4.csv trips
.import --skip 1 data/202607-citibike-tripdata_5.csv trips
.mode column

-- Clean: drop rides before July 1 and rides with a missing station
DROP TABLE IF EXISTS clean;
CREATE TABLE clean AS
SELECT ride_id, rideable_type, member_casual,
       start_station_name, end_station_name,
       substr(started_at,1,10) AS ride_date,
       CAST(substr(started_at,12,2) AS INTEGER) AS start_hour,
       CAST(substr(ended_at,12,2) AS INTEGER) AS end_hour,
       CASE WHEN strftime('%w', substr(started_at,1,10)) IN ('0','6')
            THEN 'weekend' ELSE 'weekday' END AS day_type
FROM trips
WHERE started_at >= '2026-07-01'
  AND start_station_name <> '' AND end_station_name <> '';

-- Net flow per station, weekday mornings (7-10am)
DROP TABLE IF EXISTS flow_am;
CREATE TABLE flow_am AS
WITH dep AS (
  SELECT start_station_name AS station, COUNT(*) AS departures
  FROM clean WHERE day_type='weekday' AND start_hour BETWEEN 7 AND 9 GROUP BY 1),
arr AS (
  SELECT end_station_name AS station, COUNT(*) AS arrivals
  FROM clean WHERE day_type='weekday' AND end_hour BETWEEN 7 AND 9 GROUP BY 1)
SELECT COALESCE(d.station, a.station) AS station,
       COALESCE(d.departures,0) AS departures,
       COALESCE(a.arrivals,0) AS arrivals,
       COALESCE(a.arrivals,0) - COALESCE(d.departures,0) AS net_arrivals
FROM dep d FULL JOIN arr a ON d.station = a.station;

-- Net flow per station, weekday evenings (4-7pm)
DROP TABLE IF EXISTS flow_pm;
CREATE TABLE flow_pm AS
WITH dep AS (
  SELECT start_station_name AS station, COUNT(*) AS departures
  FROM clean WHERE day_type='weekday' AND start_hour BETWEEN 16 AND 18 GROUP BY 1),
arr AS (
  SELECT end_station_name AS station, COUNT(*) AS arrivals
  FROM clean WHERE day_type='weekday' AND end_hour BETWEEN 16 AND 18 GROUP BY 1)
SELECT COALESCE(d.station, a.station) AS station,
       COALESCE(d.departures,0) AS departures,
       COALESCE(a.arrivals,0) AS arrivals,
       COALESCE(a.arrivals,0) - COALESCE(d.departures,0) AS net_arrivals
FROM dep d FULL JOIN arr a ON d.station = a.station;

-- Station coordinates and combined table used for the dashboard
DROP TABLE IF EXISTS coords;
CREATE TABLE coords AS
SELECT start_station_name AS station, AVG(start_lat) AS lat, AVG(start_lng) AS lng
FROM trips WHERE start_station_name <> '' AND start_lat BETWEEN 40 AND 41 GROUP BY 1;

DROP TABLE IF EXISTS station_flow;
CREATE TABLE station_flow AS
SELECT c.station, c.lat, c.lng,
       COALESCE(a.departures,0) + COALESCE(a.arrivals,0) AS am_trips,
       COALESCE(a.net_arrivals,0) AS am_net,
       COALESCE(p.net_arrivals,0) AS pm_net
FROM coords c
LEFT JOIN flow_am a ON a.station = c.station
LEFT JOIN flow_pm p ON p.station = c.station;

-- Headline numbers: stations with a 300+ morning imbalance
SELECT SUM(am_net <= -300) AS drained_stations,
       SUM(am_net >= 300)  AS filled_stations,
       COUNT(*) AS total_stations FROM station_flow;

-- Concentration: stations needed to cover 25 / 50 / 75 percent of each side
WITH x AS (
  SELECT 'drained' AS side, -am_net AS bikes FROM station_flow WHERE am_net < 0
  UNION ALL
  SELECT 'filled', am_net FROM station_flow WHERE am_net > 0),
r AS (
  SELECT side, bikes,
    ROW_NUMBER() OVER (PARTITION BY side ORDER BY bikes DESC) AS n,
    1.0 * SUM(bikes) OVER (PARTITION BY side ORDER BY bikes DESC ROWS UNBOUNDED PRECEDING)
        / SUM(bikes) OVER (PARTITION BY side) AS cum
  FROM x)
SELECT side,
       MIN(CASE WHEN cum >= 0.25 THEN n END) AS stations_for_25pct,
       MIN(CASE WHEN cum >= 0.50 THEN n END) AS stations_for_50pct,
       MIN(CASE WHEN cum >= 0.75 THEN n END) AS stations_for_75pct,
       MAX(n) AS total_stations
FROM r GROUP BY side;
