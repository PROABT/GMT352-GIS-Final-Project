# LumiGIS: Final Project Report

**Project:** LumiGIS – Urban Light Pollution & Smart Lighting Project  
**Course:** GMT 352 – Geographical Information Systems (Hacettepe University, Geomatics Engineering)  
**Instructor:** Dr. Berk Anbaroğlu  
**Name / Student ID:** Ali Bumin Töremen – 2230674020  
**Date:** December 27, 2026  
**Area:** Çankaya, Ankara (`32.78–32.90° E`, `39.84–39.93° N`, including Eskişehir Yolu, Atatürk Bulvarı, Dikmen Vadisi, and Kuğulu Park)  
**Coordinate System:** `EPSG:5255` (TUREF / TM33) for the map *(first database setup used `EPSG:5259`; see Section 6.1 and Section 9)*

---

## 1. Introduction
In most cities, street lights stay at 100% power all night, even when there are almost no cars. This wastes electricity and causes light pollution (*light trespass* and *skyglow*). Strong light going into windows or parks bothers people trying to sleep, hospital patients, and animals. Also, when a lamp breaks, the street gets too dark and becomes unsafe.

**LumiGIS** is a GIS project for **Çankaya, Ankara**. My main goals are:
- Find street lights that are too bright inside or near sensitive areas (hospitals, homes, parks).
- Find quiet roads at night where dimming the lights can save power.
- Find places where many people complain about light pollution.
- Check broken lamps and find the closest working lamp to see where dark spots are.

## 2. UN Goals (SDGs)
This project connects to three UN Sustainable Development Goals:
- **SDG 7 (Affordable and Clean Energy) – Target 7.3 / Indicator 7.3.1:** Saves electricity by finding roads that can be dimmed late at night.
- **SDG 11 (Sustainable Cities and Communities) – Target 11.6:** Helps reduce light pollution in the city.
- **SDG 15 (Life on Land) – Target 15.5:** Helps protect parks, birds, and insects from too much light at night.

## 3. Legal, Privacy and Safety Rules
This project follows three main rules:
- **Privacy (KVKK – Law No. 6698):** Sensors do not record videos, faces, or license plates. They only save numbers like light level (`measured_lux`) and `traffic_count`. Citizen reports do not save names, phone numbers, or home addresses. I only save a SHA-256 `reporter_hash`.
- **Road Safety (TS EN 13201 Standard):** Saving power should not make roads dark or unsafe. Busy roads and crossings must still have enough light for cars and people.
- **Fairness:** Smart street lights should be used across all parts of Çankaya, not only in central or rich areas.

## 4. Literature Review (Scopus Reference)

**Paper:** Sönmez Erdoğan, F., & Aslan, A. S. (2026). Light pollution as a spatial planning challenge: Regulatory gaps and multi-level governance in Türkiye. *A/Z ITU Journal of the Faculty of Architecture*, 23(3), 527–546. https://doi.org/10.58278/0.2026.137

- **What the paper does:** It looks at Türkiye's outdoor lighting laws and the 1/100,000 Environmental Plans of Istanbul (2009), Ankara (2017), and Izmir-Manisa (2014). It compares them with rules from France, Croatia, and international lighting guides (CIE, IES, and IDA).
- **Main findings:**
  - Türkiye does not have one single law for light pollution. Environmental Law No. 2872 does not list light as a pollutant. The General Lighting Regulation (2013, updated 2018) says light pollution must be prevented and requires 50% dimming after 02:00 at some public places, but there are no ecological lighting zones.
  - None of the three city plans have binding rules to control light. Istanbul mentions lighting problems without real rules, while Ankara's 2017 plan (later cancelled by court) and Izmir-Manisa do not talk about light pollution at all.
  - LEDs save electricity, but bright blue-rich LEDs can still make skyglow worse. The authors suggest lighting zones, low-light buffers around sensitive areas, shielded lamps, warmer light (3000 K or less), and dimming at night.
- **Limitations:** The study only reads laws and plan documents; it does not measure real light outside. Also, only one person checked the texts, and the plans are from different years.
- **Why it helps my project:** It shows a real gap in Ankara and Türkiye. In LumiGIS, I try to put the paper's ideas (sensitive zones, buffers, lux limits, and dimming) into a simple PostGIS database for Çankaya.

## 5. Users, Requirements and Diagrams
All requirements are in two files: [`W1_Problem_and_Requirements.md`](W1_Problem_and_Requirements.md) (`FR-1` to `FR-6`, `NFR-1` to `NFR-3`) and [`W2_Requirements.md`](W2_Requirements.md) (`FR-7` to `FR-10`, `DR-1`, `DR-2`). W1 gives `5 lux` as a general example, and W2 sets the exact rules I use in the database: hospitals `100 m / 5 lux`, homes `50 m / 10 lux`, and parks `150 m / 2 lux`.

**Main Users:**
- **Municipal Lighting Engineer:** Controls lamps, checks wasted electricity, and sets night dimming times.
- **Urban Planner:** Looks at maps and buffers to protect hospitals and parks.
- **Field Technician:** Fixes broken lights and changes pole angles.
- **Citizen:** Reports bright or broken lights without sharing private info.

**Diagrams (`diagrams/` folder):**
- **ER Diagram:** `../diagrams/street_light_er_diagram.png` — Shows the 6 tables and how they link.
- **Class Diagram:** `../diagrams/smart_lighting_class_diagram.png` — Shows the classes (`HospitalZone`, `ParkZone`, etc.) and functions.
- **State Diagram:** `../diagrams/street_light_state_diagram.png` — Shows how a lamp moves between off, full power, dimmed, and repair.
- **Use-Case Diagram:** `../diagrams/street_light_use_case.png` — Shows what the users and sensors do in the system.

## 6. Database and Data

### 6.1 PostgreSQL / PostGIS Tables (`sql/01_create_tables.sql`)
I used **PostgreSQL + PostGIS** for the database and added `GiST` indexes on the geometry columns so queries run faster. At first, I built the tables with **`EPSG:5259`** (I wrote TM30 by mistake, but `5259` is actually **TUREF / TM45**, which is for eastern Türkiye). When I opened the layers in QGIS, the grid did not line up well with Ankara. Since Ankara is around 32.8° E, I checked the correct code and used **`EPSG:5255` (TUREF / TM33)** for the map.

| Table | Geometry | Rows | What it stores |
| :--- | :--- | :---: | :--- |
| `sensitive_zones` | `Polygon` | 200 | Hospitals (`5.0 lux`, `100 m` buffer), homes (`10.0 lux`, `50 m`), parks (`2.0 lux`, `150 m`). |
| `road_segments` | `LineString` | 200 | Road type, speed limit, and night traffic (`High`, `Medium`, `Low`). |
| `street_lights` | `Point` | 300 | Lamp watt, lumen, tilt angle, dimming % (`0–100`), and status. |
| `lux_sensors` | `Point` | 200 | Sensor on a pole (max one sensor per pole). |
| `sensor_readings` | None | 600 | Time, lux value, traffic count, and violation flag. No geometry here because the location is already on the pole. |
| `citizen_reports` | `Point` | 250 | Anonymous complaints (`reporter_hash`, issue type, date, status). |

### 6.2 Real Data (`data/`)
I also added real map data from **OpenStreetMap (OSM, ODbL)** to show real places in Çankaya next to my test data:
- **OSM Hospitals & Parks (GeoJSON in `data/`):** Real park and hospital polygons in Çankaya. I opened them in QGIS with my PostGIS layers to check how they look on the map. *(Downloaded December 2026 — add exact file name / date if needed.)*
- **OSM Standard Base Map (QGIS):** Used as the background map so roads, neighborhoods, and land use are easy to read.

### 6.3 Synthetic Data (`scripts/generate_data.py`)
Real street lamp and sensor data from the municipality is not public, so I wrote a Python script (using `random.seed(352)` so results stay the same) to make `sql/02_insert_data.sql` with **1,750 rows** in Çankaya:
- Points are made in WGS84 (`EPSG:4326`) and converted during insert (first into `EPSG:5259`; changing this to `EPSG:5255` is better for Ankara).
- The first 130 roads cross sensitive zones so the queries find real overlaps.
- Sensor data is from Dec 15–21, 2026 at night (`19:00–04:59`).
- Poles `1..15` have 3–4 open `Light_Trespass` reports in the last 7 days to test the hotspot query (FR-10).
- I checked all row counts (`200 / 200 / 300 / 200 / 600 / 250`) in pgAdmin 4 with `COUNT(*)` (`63 ms`). Because of Turkish Windows settings, I initialized PostgreSQL in `C:\pgdata` with `--locale=C` and made the `lumigis` database from `template0` with `UTF8` encoding.

## 7. Spatial SQL Queries (`sql/03_spatial_queries.sql`)
I ran all 5 PostGIS queries in pgAdmin 4 on the 1,750-row test data (using the first `EPSG:5259` database). Every query worked with no errors and finished in under 0.5 seconds.

### Main Results from the Spatial Queries
- **Q1 — Too Much Light Inside Sensitive Zones (119 rows):** Active poles inside these zones went over the lux limits. `pole_id 9` at `Cankaya Hastane #152` (Hospital, 5 lux limit) had the highest value: 18.50 lux max (16.71 lux average, 2 violations, 6.6° tilt). `pole_id 32` at `Cankaya Korusu #22` (Park, 2 lux limit) reached 18.44 lux max (16.13 lux average, 3 violations) with a 27° tilt. Some zones overlap, so one pole can appear more than once (like `pole_id 56`, `75`, `79`, and `61`).
- **Q2 — Tilted Poles Near Sensitive Zones (6 rows):** All 6 poles are within the 150 m buffer of `Park` zones. Their tilt angles are between 15.9° and 26°, and their distances are between 62.96 m (`pole_id 22`, `Cankaya Parki #23`) and 98.35 m (`pole_id 258`, `Cankaya Parki #10`). `pole_id 56` shows up in both Q1 and Q2.
- **Q3 — Power Saving Chances (46 rows):** Forty-six quiet roads still have full-power poles. The top road is `Ugur Mumcu Cad. Seg-68` (199.68 m, 2 poles, 0.12 kWh/h saved). In the first 20 rows, roads with 2 poles save 0.09–0.12 kWh/h (rows 1–13) and roads with 1 pole save 0.06 kWh/h (rows 14–20). Together, these 20 rows save 1.73 kWh/h (10.38 kWh in 6 night hours, 00:00–06:00).
- **Q4 — Citizen Reports Match Sensor Data (23 rows):** Three active poles at 100% power (`pole_id` 9, 123, and 103) had the most recent open reports (5 each). Poles `2`, `7`, `9`, and `13` show up in both Q1 and Q4. This means sensor data and citizen reports find the same problem poles.
- **Q5 — Broken Poles and Safety Risk (29 rows):** The biggest dark gap was `faulty_pole_id 174` (703.53 m from working pole `24`, High Risk). Next was `faulty_pole_id 46` on a busy road (`Iran Cad. Seg-46`, 612.04 m, High Risk). In the first 20 rows, rows 1–7 are High Risk because of long distance (703.53 m to 274.97 m), rows 8–10 are Moderate Risk, and rows 11–16 are Low Risk. Poles `272` (40.32 m) and `181` (37.30 m) are close to working poles, but they are still High Risk because night traffic is `High`.

| # | What it checks | Type | Functions used | Rows found | Time | Main result |
| :-: | :--- | :--- | :--- | :---: | :---: | :--- |
| **Q1** | Lamps breaking lux limits inside sensitive zones | Spatio-temporal | `ST_Within` | 119 | 89 ms *(first run: 72 ms)* | `pole_id 9` at `Cankaya Hastane #152` (18.50 max / 16.71 avg lux) |
| **Q2** | Lamps with `tilt >= 15°` near hospitals or parks | Spatial | `ST_DWithin`, `ST_Distance`, `ST_Within` | 6 | 69 ms | All 6 in `Park` zones; closest is `pole_id 22` at 62.96 m |
| **Q3** | Energy saved by dimming low-traffic roads to 50% | Spatial | `ST_Intersects`, `ST_Length` | 46 | 114 ms *(first run: 403 ms)* | Top road: `Ugur Mumcu Cad. Seg-68` (0.12 kWh/h); first 20 rows total 1.73 kWh/h |
| **Q4** | Complaint hotspots (3+ open reports, 50 m, 7 days) | Spatio-temporal | `ST_DWithin`, `ST_Distance`, `ST_Centroid`, `ST_Collect` | 23 | 96 ms | Top 3 poles (`9`, `123`, `103`) have 5 open reports each |
| **Q5** | Distance from broken lamps to closest working lamp | Spatial (KNN) | `<->`, `ST_Distance`, `CROSS JOIN LATERAL` | 29 | 59 ms *(first run: 209 ms)* | Max gap: `faulty_pole_id 174` (703.53 m); 9 High Risk in first 20 rows |

### Query Screenshots (`screenshots/` folder)
- **Q1 (`../screenshots/q1.png`):** Active lamps breaking lux limits inside sensitive zones, with `pole_id 9` reaching 18.50 lux in a 5 lux hospital zone.
- **Q2 (`../screenshots/q2.png`):** Six tilted poles (15.9°–26°) within 150 m of park zones, led by `pole_id 22` at 62.96 m.
- **Q3 (`../screenshots/q3.png`):** Forty-six quiet roads with full-power lamps and hourly energy savings if dimmed by 50%.
- **Q4 (`../screenshots/q4.png`):** Open citizen complaints grouped within 50 m, matching problem poles found by sensors (`2`, `7`, `9`, and `13`).
- **Q5 (`../screenshots/q5.png`):** KNN (`<->`) dark-gap distances around 29 broken lamps, marking long gaps or busy roads as High Risk.

## 8. QGIS Maps
I made the study area map in **QGIS Print Layout** using **`EPSG:5255` (TUREF / TM33)**. It includes all basic map parts: **Title, Legend, Scale Bar, North Arrow, Coordinate Frame / CRS, and Data Sources.**

1. **Map 1 – Study Area (`../maps/Map1_StudyArea.png`):** Çankaya area with the OpenStreetMap base map, real **OSM Hospitals & Parks** polygons, and my PostGIS layers (`Sensitive Zones`, `Road Segments`, `Street Lights`, and `Citizen Reports`).
2. **Map 2 – Light Pollution & Glare (Q1 & Q2):** *Not finished yet (future addition)* — Lamps over lux limits and tilted lamps near hospitals/parks.
3. **Map 3 – Energy Saving Roads (Q3):** *Not finished yet (future addition)* — Low-traffic roads inside sensitive zones that can be dimmed.
4. **Map 4 – Hotspots & Broken Lamps (Q4 & Q5):** *Not finished yet (future addition)* — Complaint cluster points and broken lamps by risk level.

## 9. Problems and Future Work
- **Wrong CRS at first (`EPSG:5259` vs. `EPSG:5255`):** In my first SQL files, I used `EPSG:5259` (TUREF / TM45, which is far east of Ankara). Because of that, the grid was rotated and shifted in QGIS. When I changed the map to **`EPSG:5255` (TUREF / TM33)**, the map lined up properly. Next time, I should change `sql/01_create_tables.sql`, `scripts/generate_data.py`, and `sql/03_spatial_queries.sql` to `SRID 5255` and re-run them so all saved distances match `EPSG:5255` too.
- **Test data:** Lamp power, tilt angles, and sensor logs are synthetic. Real city data would give more accurate results.
- **Overlapping zones:** Some fake zones overlap, so a single lamp can appear more than once in Q1 (like `pole_id 56` and `75`).
- **Time filters:** Query 3 shows power saved for *1 hour* (multiply by 6 for `00:00–06:00`). Query 4 checks the last 7 days from `MAX(reported_at)`, but a real system would use `NOW()`.
- **User roles:** NFR-2 asks for different roles for staff and public users, but I did not add SQL `CREATE ROLE` / `GRANT` commands yet.
- **Missing real-world details:** Trees, weather, and tall buildings block light, but they are not in my database yet. Adding **NASA VIIRS** night light satellite images from different years and making Maps 2–4 would also make the project better.

## 10. Conclusion
In this project, I used PostgreSQL/PostGIS, Python, and QGIS to look at light pollution, wasted power, and broken street lamps in Çankaya, Ankara. I added real **OpenStreetMap** park and hospital areas and used ideas from Sönmez Erdoğan and Aslan (2026) — like sensitive zones, buffers, lux limits, and dimming — inside working SQL queries. Keeping geometry out of `sensor_readings` and hashing citizen IDs keeps the database clean and KVKK safe. I also fixed my map projection from `EPSG:5259` to **`EPSG:5255` (TUREF / TM33)** so Ankara sits in the right place. All 5 queries ran in under 0.5 seconds on 1,750 rows and found 119 light violations inside sensitive zones, 6 tilted poles near parks, 46 quiet roads ready for dimming, 23 complaint hotspots, and 29 broken lamps with dark gaps up to 703.53 m. Sensor violations and citizen complaints also matched on poles `2`, `7`, `9`, and `13`, which shows both data types can help find the same problems.

## 11. References & Link to Project Design

1. **Sönmez Erdoğan, F., & Aslan, A. S. (2026).** Light pollution as a spatial planning challenge: Regulatory gaps and multi-level governance in Türkiye. *A/Z ITU Journal of the Faculty of Architecture*, 23(3), 527–546. https://doi.org/10.58278/0.2026.137
2. **OpenStreetMap Contributors.** OpenStreetMap base map and Çankaya park/hospital polygon data (ODbL). https://www.openstreetmap.org

- **How I used the Scopus paper in LumiGIS:**
  - **Lighting Zones & Buffers (Q1–Q2):** Like Croatia's E0–E4 zone model and the buffer idea in the paper, I use `sensitive_zones` (residential, park, hospital) and real OSM park/hospital polygons to check lux limits and buffers.
  - **Night Dimming (Q3):** Following the 50% dimming rule after 02:00 in Türkiye's General Lighting Regulation (Art. 6(2)) and the paper's dimming suggestion, my query calculates power saved using `road_segments` traffic and `dimming` rates.
  - **Future Work:** Later, I can add light color (`cct_kelvin`, 3000 K or less near sensitive zones) and lamp shielding columns to `street_lights`, as the paper suggests.
