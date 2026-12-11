-- NYC Citi Bike, July 2026: weekday morning rebalancing analysis
-- Needs SQLite 3.39+ (for FULL JOIN).
-- Usage: put the five July 2026 trip CSVs in data/, then run:
--   sqlite3 bikeshare.db < queries.sql
-- Also writes station_flow.csv and pareto.csv to the current folder.

DROP TABLE IF EXISTS trips;
CREATE TABLE trips (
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
.headers on

-- Clean: drop rides that started before July 1 and rides missing a station name.
-- day_type is based on the date the ride started.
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

-- Net flow per station, weekday mornings (7:00-9:59am): arrivals minus departures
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

-- Net flow per station, weekday evenings (4:00-6:59pm)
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

-- Station coordinates (stations are identified by name)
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

-- Headline numbers (stations with a 300+ net morning imbalance over the month)
SELECT SUM(am_net <= -300) AS drained_stations,
       SUM(am_net >= 300)  AS filled_stations,
       COUNT(*) AS total_stations,
       -SUM(CASE WHEN am_net <= -300 THEN am_net END) AS drained_bikes_month,
       SUM(CASE WHEN am_net >= 300 THEN am_net END)   AS filled_bikes_month,
       (SELECT COUNT(DISTINCT ride_date) FROM clean WHERE day_type = 'weekday') AS weekdays
FROM station_flow;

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

-- Evening check: the 8 most-drained stations in the morning
SELECT station, am_net, pm_net FROM station_flow ORDER BY am_net ASC LIMIT 8;

-- Exports used for the dashboard
.mode csv
.headers on
.output station_flow.csv
SELECT * FROM station_flow ORDER BY station;
.output pareto.csv
WITH x AS (
  SELECT 'drained' AS side, station, -am_net AS bikes FROM station_flow WHERE am_net < 0
  UNION ALL
  SELECT 'filled', station, am_net FROM station_flow WHERE am_net > 0)
SELECT side, station, bikes,
  ROW_NUMBER() OVER (PARTITION BY side ORDER BY bikes DESC, station) AS station_rank,
  ROUND(100.0 * SUM(bikes) OVER (PARTITION BY side ORDER BY bikes DESC, station ROWS UNBOUNDED PRECEDING)
        / SUM(bikes) OVER (PARTITION BY side), 1) AS cumulative_pct
FROM x ORDER BY side, station_rank;
.output stdout
