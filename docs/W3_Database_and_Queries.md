# W3 Deliverable: Spatial Database, Synthetic Data & SQL Queries

**Project:** LumiGIS — Urban Light Pollution and Smart Lighting System (Çankaya, Ankara)  
**Database Engine:** PostgreSQL + PostGIS  
**Coordinate Reference System:** `EPSG:5259` (TUREF / TM30 — metric accuracy for Ankara)

---

## 1. Schema Design (`sql/01_create_tables.sql`)

The relational-spatial schema implements the 6 entities defined in the W2 ER diagram (`diagrams/street_light_er_diagram.png`), enforcing referential integrity, check constraints, and `GiST` spatial indexing on all geometry columns.

| Table | Geometry Type | Spatial? | Role & Key Constraints |
| :--- | :--- | :---: | :--- |
| `sensitive_zones` | `Polygon` | Yes | Protected Hospital (`5.0 lux`, `100 m` buffer), Residential (`10.0 lux`, `50 m`), and Park (`2.0 lux`, `150 m`) zones. |
| `road_segments` | `LineString` | Yes | Street network (`Arterial`, `Collector`, `Local`), speed limit, and nighttime traffic density (`High`, `Medium`, `Low`). |
| `street_lights` | `Point` | Yes | Core table. Mandatory `road_id` FK (`NOT NULL`); nullable `zone_id` FK (`ON DELETE SET NULL`). `dimming_level` constrained to `0–100`. |
| `lux_sensors` | `Point` | Yes | Optional IoT sensor per pole (`pole_id UNIQUE`), tracking model and active state. |
| `sensor_readings` | — | **No** | Normalized time-series table linked via `sensor_id`. Stores timestamp, `measured_lux`, anonymous `traffic_count`, and `is_violation`. |
| `citizen_reports` | `Point` | Yes | Crowd-sourced complaints linked to a pole. KVKK-compliant via SHA-256 `reporter_hash` instead of personal identifiers. |

### Key Architectural Decisions
* **Normalization:** `sensor_readings` intentionally omits a `geom` column because coordinates remain constant on the linked pole (`sensor_id → pole_id`), avoiding redundant geometry storage.
* **Spatial Indexing:** Five `GiST` indexes (`idx_*_geom`) accelerate predicates such as `ST_Within`, `ST_DWithin`, `ST_Intersects`, and KNN (`<->`).
* **Privacy (KVKK):** No names, phone numbers, images, or license plates are stored; citizen reports use hashed IDs and sensors log only numeric traffic counts.

---

## 2. Synthetic Dataset Generation (`scripts/generate_data.py`)

Using Python's standard library (`random.seed(352)` for reproducibility), the generator produces `sql/02_insert_data.sql` with coordinates bounded to Çankaya (`32.78–32.90 E`, `39.84–39.93 N`), transformed from `EPSG:4326` to `EPSG:5259` on insert.

| Table | Generated Rows | Generation Notes |
| :--- | :---: | :--- |
| `sensitive_zones` | 200 | 15% Hospital, 55% Residential, 30% Park |
| `road_segments` | 200 | First 130 segments intersect sensitive zones for realistic overlap |
| `street_lights` | 300 | Placed along road segments; `zone_id` assigned only if inside a polygon |
| `lux_sensors` | 200 | Attached to poles `1..200` (~95% active) |
| `sensor_readings` | 600 | 3 nighttime readings per sensor (`19:00–04:59`, Dec 15–21, 2026) |
| `citizen_reports` | 250 | Includes forced hotspot clusters (3–4 open `Light_Trespass` reports within 7 days on poles `1..15`) |
| **Total** | **1,750** | Exceeds the 200-row minimum per table |

*(Note: For final cartographic visualization and cross-validation, OpenStreetMap road/building layers and CORINE Land Cover data are planned to complement the synthetic dataset in the final report.)*

---

## 3. Core Spatial SQL Queries (`sql/03_spatial_queries.sql`)

| # | Query Name | PostGIS Functions | Analytical Dimension & Purpose |
| :-: | :--- | :--- | :--- |
| **1** | Light Trespass Violations in Sensitive Zones | `ST_Within` | **Spatio-temporal:** Finds active poles inside protected zones whose sensor readings exceed `max_lux_limit`. |
| **2** | Buffer Zone Glare Risk (Hospitals & Parks) | `ST_DWithin`, `ST_Distance`, `ST_Within` | **Spatial:** Flags poles outside zone boundaries yet within `buffer_m` having upward `tilt_angle >= 15°`. |
| **3** | Late-Night Energy Savings Potential | `ST_Intersects`, `ST_Length` | **Spatial / Efficiency:** Identifies `Low` night-traffic roads intersecting sensitive zones with full-power (`100%`) lamps and estimates hourly kWh saved at 50% dimming. |
| **4** | Citizen Complaint Hotspot Clusters (FR-10) | `ST_DWithin`, `ST_Distance`, `ST_Centroid`, `ST_Collect` | **Spatio-temporal:** Detects poles with `3+` open `Light_Trespass` reports within `50 m` in the latest 7-day window and returns cluster centroids (WKT). |
| **5** | Faulty Pole Safety Gaps (KNN) | `<->`, `ST_Distance` (`CROSS JOIN LATERAL`) | **Spatial / Safety:** Matches each faulty pole with its nearest operational pole and classifies dark-spot risk (`High`, `Moderate`, `Low`). |

---

## 4. Execution Order (Testing Stage)

1. Generate data SQL locally:
   ```bash
   python scripts/generate_data.py
   ```
2. Run SQL scripts in order inside PostgreSQL/PostGIS (`lumigis` database):
   * `sql/01_create_tables.sql`
   * `sql/02_insert_data.sql`
   * `sql/03_spatial_queries.sql` (run each query block individually to inspect all 5 result sets)
3. Connect QGIS to PostgreSQL (`EPSG:5259`) to produce final cartographic maps.

## 5. Verification Results

- **Row counts verified (`200 / 200 / 300 / 200 / 600 / 250`, total `1,750`):** Done (checked with `COUNT(*)`, `63 ms`).
- **All 5 queries executed cleanly in pgAdmin 4:** Done (each query ran in under 0.5 seconds with no errors).
- **Result screenshots:** Captured from pgAdmin 4 *(upload to repository if required)*.
- **QGIS map exports:** `[Pending]`

### Table Row Counts (DR-2)

| Table | Rows |
| :--- | :---: |
| `sensitive_zones` | 200 |
| `road_segments` | 200 |
| `street_lights` | 300 |
| `lux_sensors` | 200 |
| `sensor_readings` | 600 |
| `citizen_reports` | 250 |
| **Total** | **1,750** |

### Spatial Query Results (`03_spatial_queries.sql`)
All 5 queries use `EPSG:5259` (TUREF / TM30), so all distances and lengths are in meters.

| Query | What It Checks | Rows | Time | Main Result |
| :--- | :--- | :---: | :---: | :--- |
| **Q1** | Too much light inside sensitive zones (`ST_Within`) | 119 | 89 ms *(first run: 72 ms)* | Highest light: `pole_id 9` at `Cankaya Hastane #152` (5 lux limit, 16.71 avg / 18.50 max lux, 2 violations) |
| **Q2** | Tilted poles (`>= 15°`) near hospitals and parks | 6 | 69 ms | All 6 rows are `Park` zones (150 m buffer); tilt is `15.9°–26°`, distance is `62.96–98.35 m` |
| **Q3** | Full-power poles on quiet (`Low` traffic) roads | 46 | 114 ms *(first run: 403 ms)* | Top row: `Ugur Mumcu Cad. Seg-68` (199.68 m, 2 poles, 0.12 kWh/h); first 20 rows total `1.73 kWh/h` |
| **Q4** | Recent open citizen reports near poles (`>= 3` in 7 days) | 23 | 96 ms | Top 3 poles (`pole_id` 9, 123, 103) each have 5 open reports and run at 100% power |
| **Q5** | Broken poles and distance to the nearest working pole (KNN) | 29 | 59 ms *(first run: 209 ms)* | Biggest gap: `faulty_pole_id 174` (703.53 m, High Risk); busy-road poles `272` (40.32 m) and `181` (37.30 m) are also High Risk |

### Local Setup Notes (PostgreSQL on Windows)
- Because of Turkish Windows settings, PostgreSQL was initialized manually in `C:\pgdata` with `--locale=C`.
- The `bin` folder is not in Windows `PATH`, and the service does not start automatically, so the server is started from CMD with the full path to `pg_ctl.exe` (`-D "C:\pgdata" start`).
- `template1` used `SQL_ASCII`, which caused an error when creating a `UTF8` database. To keep Turkish letters safe, `lumigis` was created from `template0` with `UTF8`.
- PostGIS was enabled with `CREATE EXTENSION IF NOT EXISTS postgis;`.
