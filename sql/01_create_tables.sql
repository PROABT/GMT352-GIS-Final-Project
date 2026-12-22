-- LumiGIS: Spatial Database Schema (PostgreSQL + PostGIS)
-- CRS: EPSG:5259 (TUREF / TM30 - metric accuracy for Ankara)

CREATE EXTENSION IF NOT EXISTS postgis;

-- Drop old tables if re-running the script
DROP TABLE IF EXISTS citizen_reports CASCADE;
DROP TABLE IF EXISTS sensor_readings CASCADE;
DROP TABLE IF EXISTS lux_sensors CASCADE;
DROP TABLE IF EXISTS street_lights CASCADE;
DROP TABLE IF EXISTS road_segments CASCADE;
DROP TABLE IF EXISTS sensitive_zones CASCADE;

-- 1. Sensitive Zones (Hospitals, Residential Areas, Parks)
CREATE TABLE sensitive_zones (
    zone_id SERIAL PRIMARY KEY,
    zone_name VARCHAR(100) NOT NULL,
    zone_type VARCHAR(20) NOT NULL CHECK (zone_type IN ('Hospital', 'Residential', 'Park')),
    max_lux_limit REAL NOT NULL,
    buffer_m INT NOT NULL,
    geom GEOMETRY(Polygon, 5259) NOT NULL
);

-- 2. Road Segments (Street network and nighttime traffic)
CREATE TABLE road_segments (
    road_id SERIAL PRIMARY KEY,
    road_name VARCHAR(100) NOT NULL,
    road_class VARCHAR(20) NOT NULL CHECK (road_class IN ('Arterial', 'Collector', 'Local')),
    night_traffic VARCHAR(10) NOT NULL CHECK (night_traffic IN ('High', 'Medium', 'Low')),
    speed_limit INT NOT NULL,
    geom GEOMETRY(LineString, 5259) NOT NULL
);

-- 3. Street Lights (Core table)
CREATE TABLE street_lights (
    pole_id SERIAL PRIMARY KEY,
    road_id INT NOT NULL REFERENCES road_segments(road_id) ON DELETE CASCADE,
    zone_id INT REFERENCES sensitive_zones(zone_id) ON DELETE SET NULL,
    wattage INT NOT NULL CHECK (wattage > 0),
    lumen INT NOT NULL CHECK (lumen > 0),
    tilt_angle REAL NOT NULL,
    dimming_level INT NOT NULL DEFAULT 100 CHECK (dimming_level BETWEEN 0 AND 100),
    status VARCHAR(20) NOT NULL CHECK (status IN ('Active', 'Dimmed', 'Faulty')),
    geom GEOMETRY(Point, 5259) NOT NULL
);

-- 4. IoT Lux Sensors (0 or 1 sensor per pole)
CREATE TABLE lux_sensors (
    sensor_id SERIAL PRIMARY KEY,
    pole_id INT NOT NULL UNIQUE REFERENCES street_lights(pole_id) ON DELETE CASCADE,
    model VARCHAR(50) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    geom GEOMETRY(Point, 5259) NOT NULL
);

-- 5. Sensor Readings (Non-spatial time-series table)
CREATE TABLE sensor_readings (
    reading_id SERIAL PRIMARY KEY,
    sensor_id INT NOT NULL REFERENCES lux_sensors(sensor_id) ON DELETE CASCADE,
    recorded_at TIMESTAMP NOT NULL,
    measured_lux REAL NOT NULL CHECK (measured_lux >= 0),
    traffic_count INT NOT NULL CHECK (traffic_count >= 0),
    is_violation BOOLEAN NOT NULL DEFAULT FALSE
);

-- 6. Citizen Reports (KVKK compliant - anonymized reporter_hash)
CREATE TABLE citizen_reports (
    report_id SERIAL PRIMARY KEY,
    pole_id INT NOT NULL REFERENCES street_lights(pole_id) ON DELETE CASCADE,
    reporter_hash VARCHAR(64) NOT NULL,
    issue_type VARCHAR(20) NOT NULL CHECK (issue_type IN ('Light_Trespass', 'Glare', 'Broken')),
    reported_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Open', 'Assigned', 'Resolved')),
    geom GEOMETRY(Point, 5259) NOT NULL
);

-- Spatial Indexes (GiST) for fast spatial queries
CREATE INDEX idx_sensitive_zones_geom ON sensitive_zones USING GIST (geom);
CREATE INDEX idx_road_segments_geom ON road_segments USING GIST (geom);
CREATE INDEX idx_street_lights_geom ON street_lights USING GIST (geom);
CREATE INDEX idx_lux_sensors_geom ON lux_sensors USING GIST (geom);
CREATE INDEX idx_citizen_reports_geom ON citizen_reports USING GIST (geom);
