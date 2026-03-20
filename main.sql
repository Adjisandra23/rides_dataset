CREATE DATABASE rides_dataset;

USE rides_dataset;

SELECT *
FROM INFORMATION_SCHEMA.TABLES;


-- TAMPILKAN JUMLAH DATA DARI TABEL rides, stations dan users
SELECT
	(SELECT COUNT(*) FROM rides) AS total_riders,
	(SELECT COUNT(*) FROM stations) AS total_stations,
	(SELECT COUNT(*) FROM users) AS total_users;


-- CEK NILAI NULL PADA TABEL rides
SELECT
	SUM(CASE WHEN ride_id IS NULL THEN 1 ELSE 0 END) AS ride_id,
	SUM(CASE WHEN user_id IS NULL THEN 1 ELSE 0 END) AS user_id,
	SUM(CASE WHEN start_station_id IS NULL THEN 1 ELSE 0 END) AS start_station_id,
	SUM(CASE WHEN end_station_id IS NULL THEN 1 ELSE 0 END) AS end_station_id,
	SUM(CASE WHEN start_time IS NULL THEN 1 ELSE 0 END) AS start_time,
	SUM(CASE WHEN end_time IS NULL THEN 1 ELSE 0 END) AS end_time,
	SUM(CASE WHEN distance_km IS NULL THEN 1 ELSE 0 END) AS distance_km
FROM rides


-- CEK NILAI MIN, MAX, AVG PADA KOLOM distance_km & duration
SELECT
	MIN(distance_km) AS min_distance,
	ROUND(MAX(distance_km),2)AS max_distance,
	ROUND(AVG(distance_km),2) AS avg_distance,
	MIN(DATEDIFF(MINUTE, start_time, end_time)) AS min_duration,
	MAX(DATEDIFF(MINUTE, start_time, end_time)) AS max_duration,
	AVG(DATEDIFF(MINUTE, start_time, end_time)) AS avg_duration
FROM rides



-- CEK NILAI duaration & distance YANG 0
SELECT
	SUM(CASE WHEN distance_km = 0 THEN 1 ELSE 0 END) AS distance_zero,
	SUM(CASE WHEN (DATEDIFF(MINUTE, start_time, end_time)) = 0 THEN 1 ELSE 0 END) AS zero_minute
FROM rides


-- ANALISA MEMBERSHIP -> TOTAL PENGGUNA, AVG DISTANCE, AVG_DURATION PEMAKAIAN
SELECT
	u.membership_level,
	COUNT(r.user_id) AS total_user,
	ROUND(AVG(distance_km),1) AS avg_distance_km,
	AVG(DATEDIFF(MINUTE, start_time, end_time)) AS avg_using_duration_minute
FROM rides r
JOIN users u
	ON r.user_id = u.user_id
GROUP BY u.membership_level



-- CEK PEAK HOURS
SELECT
	DATEPART(HOUR, start_time) start_time,
	COUNT(*) AS total_activities
FROM rides
GROUP BY DATEPART(HOUR, start_time)
ORDER BY DATEPART(HOUR, start_time) ASC



-- TOP 10 THE MOST POPULAR STATIONS
SELECT TOP 10
	s.station_name,
	COUNT(r.start_station_id) AS total_activities
FROM rides r
JOIN stations s
	ON r.start_station_id = s.station_id
GROUP BY s.station_name
ORDER BY COUNT(r.start_station_id) DESC



-- BUAT KATEGORI LOW, MID, LONG untuk durasi perjalanan
WITH time_durations AS (
	SELECT
		CASE
			WHEN (DATEDIFF(MINUTE, start_time, end_time)) <= 30 THEN 'sort_duration'
			WHEN (DATEDIFF(MINUTE, start_time, end_time) > 30) AND (DATEDIFF(MINUTE, start_time, end_time) <= 60) THEN 'middle_duration'
			ELSE 'long_duration'
		END AS duration_category
	FROM rides
)
SELECT
	duration_category,
	COUNT(*) AS total_activities
FROM time_durations
GROUP BY duration_category



-- CEK APAKAH KEBERANGKATAN SAMA DENGAN KEPULANGAN DARI MASING-MASING STATION
WITH keberangkatan AS (
	SELECT
		start_station_id,
		COUNT(*) AS total_keberangkatan
	FROM rides
	GROUP BY start_station_id
),
kepulangan AS (
	SELECT
		end_station_id,
		COUNT(*) AS total_kepulangan
	FROM rides
	GROUP BY end_station_id
)
SELECT
	kb.*,
	kp.*,
	kb.total_keberangkatan - kp.total_kepulangan AS selisih
FROM keberangkatan kb
JOIN kepulangan kp
	ON kb.start_station_id = kp.end_station_id
ORDER BY kb.start_station_id



SELECT *
FROM rides




SELECT *
FROM rides


SELECT *
FROM stations


WITH overtime AS (
	SELECT
		MONTH(created_at) AS month_join,
		COUNT(*) total_new_member
	FROM users
	WHERE YEAR(created_at) = 2024
	GROUP BY MONTH(created_at)
)
SELECT
	*,
	LAG(total_new_member) OVER(ORDER BY month_join) AS prev_member,
	total_new_member - LAG(total_new_member) OVER(ORDER BY month_join) AS growth
FROM overtime
ORDER BY month_join