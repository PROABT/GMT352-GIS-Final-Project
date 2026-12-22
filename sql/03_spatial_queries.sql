-- LumiGIS: 5 Core Spatial SQL Queries (PostgreSQL + PostGIS)
-- CRS: EPSG:5259 (TUREF / TM30 - all distances and lengths are in meters)

-- ---------------------------------------------------------------------------
-- Query 1: Light Trespass Violations Inside Sensitive Zones (ST_Within)
-- Purpose: Detects active poles physically inside a protected polygon whose
-- active sensors measured lux values above the zone's max_lux_limit.
-- ---------------------------------------------------------------------------
SELECT
    sz.zone_id,
    sz.zone_name,
    sz.zone_type,
    sl.pole_id,
    sl.tilt_angle,
    sz.max_lux_limit,
    COUNT(sr.reading_id) AS violation_count,
    ROUND(AVG(sr.measured_lux)::numeric, 2) AS avg_measured_lux,
    ROUND(MAX(sr.measured_lux)::numeric, 2) AS max_measured_lux
FROM street_lights sl
JOIN sensitive_zones sz
    ON ST_Within(sl.geom, sz.geom)
JOIN lux_sensors ls
    ON ls.pole_id = sl.pole_id
JOIN sensor_readings sr
    ON sr.sensor_id = ls.sensor_id
WHERE sr.measured_lux > sz.max_lux_limit
  AND sl.status <> 'Faulty'
  AND ls.is_active = TRUE
GROUP BY
    sz.zone_id,
    sz.zone_name,
    sz.zone_type,
    sl.pole_id,
    sl.tilt_angle,
    sz.max_lux_limit
ORDER BY max_measured_lux DESC, violation_count DESC;


-- ---------------------------------------------------------------------------
-- Query 2: Buffer Zone Glare Risk Around Hospitals & Parks (ST_DWithin, ST_Distance)
-- Purpose: Flags poles outside Hospital/Park boundaries but inside their legal
-- buffer distance (buffer_m) that have an upward tilt angle >= 15 degrees.
-- ---------------------------------------------------------------------------
SELECT
    sl.pole_id,
    sz.zone_name,
    sz.zone_type,
    sl.tilt_angle,
    sz.buffer_m,
    ROUND(ST_Distance(sl.geom, sz.geom)::numeric, 2) AS dist_to_zone_m
FROM street_lights sl
JOIN sensitive_zones sz
    ON ST_DWithin(sl.geom, sz.geom, sz.buffer_m)
WHERE sz.zone_type IN ('Hospital', 'Park')
  AND NOT ST_Within(sl.geom, sz.geom)
  AND sl.tilt_angle >= 15.0
  AND sl.status <> 'Faulty'
ORDER BY dist_to_zone_m ASC, sl.tilt_angle DESC;


-- ---------------------------------------------------------------------------
-- Query 3: Late-Night Energy Savings on Low-Traffic Roads (ST_Intersects, ST_Length)
-- Purpose: Lists low-traffic roads intersecting sensitive zones that still have
-- full-power (100%) lamps, and estimates hourly kWh saved by dimming to 50%.
-- ---------------------------------------------------------------------------
SELECT
    r.road_id,
    r.road_name,
    r.road_class,
    r.night_traffic,
    ROUND(ST_Length(r.geom)::numeric, 2) AS road_length_m,
    COUNT(sl.pole_id) AS full_power_poles,
    ROUND(SUM(sl.wattage * 0.5 / 1000.0)::numeric, 2) AS est_hourly_kwh_savings
FROM road_segments r
JOIN street_lights sl
    ON sl.road_id = r.road_id
WHERE r.night_traffic = 'Low'
  AND sl.status = 'Active'
  AND sl.dimming_level = 100
  AND EXISTS (
      SELECT 1
      FROM sensitive_zones sz
      WHERE ST_Intersects(r.geom, sz.geom)
  )
GROUP BY
    r.road_id,
    r.road_name,
    r.road_class,
    r.night_traffic,
    r.geom
ORDER BY est_hourly_kwh_savings DESC;


-- ---------------------------------------------------------------------------
-- Query 4: Citizen Complaint Hotspot Clusters - FR-10 (ST_DWithin, ST_Centroid)
-- Purpose: Finds poles with 3+ open 'Light_Trespass' reports within 50 m over
-- the latest 7-day window. (Swap MAX(reported_at) for NOW() in live deployment.)
-- ---------------------------------------------------------------------------
SELECT
    sl.pole_id,
    sl.status,
    sl.dimming_level,
    COUNT(DISTINCT cr.report_id) AS recent_open_reports,
    ROUND(AVG(ST_Distance(cr.geom, sl.geom))::numeric, 2) AS avg_dist_from_pole_m,
    MIN(cr.reported_at) AS first_report_at,
    MAX(cr.reported_at) AS last_report_at,
    ST_AsText(ST_Centroid(ST_Collect(cr.geom))) AS cluster_centroid_wkt
FROM street_lights sl
JOIN citizen_reports cr
    ON ST_DWithin(cr.geom, sl.geom, 50)
WHERE cr.issue_type = 'Light_Trespass'
  AND cr.status = 'Open'
  AND cr.reported_at >= (SELECT MAX(reported_at) FROM citizen_reports) - INTERVAL '7 days'
GROUP BY
    sl.pole_id,
    sl.status,
    sl.dimming_level
HAVING COUNT(DISTINCT cr.report_id) >= 3
ORDER BY recent_open_reports DESC, last_report_at DESC;


-- ---------------------------------------------------------------------------
-- Query 5: Faulty Pole Safety Gaps via KNN Nearest Neighbor (<->, ST_Distance)
-- Purpose: Pairs each faulty pole with its nearest working pole (GiST-indexed
-- KNN operator) and classifies dark-spot risk based on distance and traffic.
-- ---------------------------------------------------------------------------
SELECT
    sf.pole_id AS faulty_pole_id,
    r.road_name,
    r.night_traffic,
    nearest.pole_id AS nearest_working_pole_id,
    ROUND(nearest.dist_m::numeric, 2) AS distance_to_working_m,
    CASE
        WHEN nearest.dist_m > 200 OR r.night_traffic = 'High' THEN 'High Risk'
        WHEN nearest.dist_m > 100 THEN 'Moderate Risk'
        ELSE 'Low Risk'
    END AS safety_priority
FROM street_lights sf
JOIN road_segments r
    ON r.road_id = sf.road_id
CROSS JOIN LATERAL (
    SELECT
        sw.pole_id,
        ST_Distance(sf.geom, sw.geom) AS dist_m
    FROM street_lights sw
    WHERE sw.status IN ('Active', 'Dimmed')
      AND sw.pole_id <> sf.pole_id
    ORDER BY sf.geom <-> sw.geom
    LIMIT 1
) nearest
WHERE sf.status = 'Faulty'
ORDER BY distance_to_working_m DESC;
