# LumiGIS: Final Project Report

**Project:** LumiGIS – Urban Light Pollution & Smart Lighting Project  
**Course:** GMT 352 – Geographical Information Systems (Hacettepe University, Geomatics Engineering)  
**Instructor:** Dr. Berk Anbaroğlu  
**Name / Student ID:** Ali Bumin Töremen – 2230674020  
**Date:** December 27, 2026  
**Area:** Çankaya, Ankara (`32.78–32.90° E`, `39.84–39.93° N`, including Eskişehir Yolu, Atatürk Bulvarı, Dikmen Vadisi, and Kuğulu Park)  
**Coordinate System:** `EPSG:5259` (TUREF / TM30)

---

## 1. Introduction
In most cities, street lights stay at 100% power all night, even when there are almost no cars. This wastes electricity and creates light pollution (*light trespass* and *skyglow*). Strong light going into windows or parks bothers people who want to sleep, hospital patients, and animals. Also, when a lamp breaks, the street gets too dark and becomes unsafe.

**LumiGIS** is a GIS project for **Çankaya, Ankara**. The main goals are:
- Find street lights that are too bright inside or near sensitive areas (hospitals, homes, parks).
- Find quiet roads at night where we can dim the lights to save power.
- Find areas where many people complain about light pollution.
- Check broken lamps and find the closest working lamp to see where dark spots are.

## 2. UN Goals (SDGs)
This project supports three UN Sustainable Development Goals:
- **SDG 7 (Affordable and Clean Energy) – Target 7.3 / Indicator 7.3.1:** Saves electricity by finding roads that can be dimmed late at night.
- **SDG 11 (Sustainable Cities and Communities) – Target 11.6:** Helps reduce light pollution in the city.
- **SDG 15 (Life on Land) – Target 15.5:** Helps protect parks, birds, and insects from too much light at night.

## 3. Legal, Privacy and Safety Rules
This project follows three main rules:
- **Privacy (KVKK – Law No. 6698):** Sensors do not take videos, faces, or license plates. They only save numbers like light level (`measured_lux`) and `traffic_count`. Citizen reports do not save names, phone numbers, or home addresses. We only save a SHA-256 `reporter_hash`.
- **Road Safety (TS EN 13201 Standard):** Saving power must not make roads dark or unsafe. Busy roads and crossings must still have enough light for cars and people.
- **Fairness:** New smart lights should be used in all parts of Çankaya, not only in central or rich areas.

## 4. Literature Review (Scopus)
*Replace these blanks with the real papers you find on Scopus.*

1. **`[Author(s), Year] – "[Paper Title]"`**
   - **Journal / DOI:** `[Journal Name, DOI]`
   - **Short summary:** `[1–2 simple sentences about what they did and what they found.]`
   - **Link to my project:** `[1 sentence about how it helps LumiGIS.]`

2. **`[Author(s), Year] – "[Paper Title]"`**
   - **Journal / DOI:** `[Journal Name, DOI]`
   - **Short summary:** `[1–2 simple sentences about what they did and what they found.]`
   - **Link to my project:** `[1 sentence about how it helps LumiGIS.]`

3. **`[Author(s), Year] – "[Paper Title]"`**
   - **Journal / DOI:** `[Journal Name, DOI]`
   - **Short summary:** `[1–2 simple sentences about what they did and what they found.]`
   - **Link to my project:** `[1 sentence about how it helps LumiGIS.]`

## 5. Users, Requirements and Diagrams
All requirements are in two files: [`W1_Problem_and_Requirements.md`](W1_Problem_and_Requirements.md) (`FR-1` to `FR-6`, `NFR-1` to `NFR-3`) and [`W2_Requirements.md`](W2_Requirements.md) (`FR-7` to `FR-10`, `DR-1`, `DR-2`). W1 gives `5 lux` as a general example, and W2 sets the exact rules we use in the database: hospitals `100 m / 5 lux`, homes `50 m / 10 lux`, and parks `150 m / 2 lux`.

**Main Users:**
- **Municipal Lighting Engineer:** Controls lamps, checks wasted electricity, and sets night dimming times.
- **Urban Planner:** Looks at satellite maps and buffers to protect hospitals and parks.
- **Field Technician:** Fixes broken lights and changes pole angles.
- **Citizen:** Reports bright or broken lights without sharing private info.

**Diagrams (`diagrams/` folder):**
- **ER Diagram:** `../diagrams/street_light_er_diagram.png` — Shows the 6 tables and how they link.
- **Class Diagram:** `../diagrams/lumiGIS-class-diagram.png` — Shows the classes (`HospitalZone`, `ParkZone`, etc.) and functions.
- **State Diagram:** `../diagrams/street_light_state_diagram.png` — Shows how a lamp switches between off, full power, dimmed, and repair.
- **Use-Case Diagram:** `../diagrams/street_light_use_case.png` — Shows what the users and sensors do in the system.

## 6. Database and Data

### 6.1 PostgreSQL / PostGIS Tables (`sql/01_create_tables.sql`)
I used **PostgreSQL + PostGIS** for the database. Every geometry uses **`EPSG:5259` (TUREF / TM30)** so distances and lengths are measured in meters. I also added `GiST` indexes on the geometry columns to make queries faster.

| Table | Geometry | Rows | What it stores |
| :--- | :--- | :---: | :--- |
| `sensitive_zones` | `Polygon` | 200 | Hospitals (`5.0 lux`, `100 m` buffer), homes (`10.0 lux`, `50 m`), parks (`2.0 lux`, `150 m`). |
| `road_segments` | `LineString` | 200 | Road type, speed limit, and night traffic (`High`, `Medium`, `Low`). |
| `street_lights` | `Point` | 300 | Lamp watt, lumen, tilt angle, dimming % (`0–100`), and status. |
| `lux_sensors` | `Point` | 200 | Sensor on a pole (max one sensor per pole). |
| `sensor_readings` | None | 600 | Time, lux value, traffic count, and violation flag. No geometry here because the location is already on the pole. |
| `citizen_reports` | `Point` | 250 | Anonymous complaints (`reporter_hash`, issue type, date, status). |

### 6.2 Real Data (`data/`)
*Write the exact links, dates, and file names here after you add the real data.*
- **NASA VIIRS Nighttime Lights:** `[Dataset name, date, resolution, short note.]`
- **OpenStreetMap (OSM):** `[Where/when you downloaded Çankaya roads and buildings.]`
- **CORINE Land Cover (if used):** `[Year and land classes used, or delete this line.]`

### 6.3 Synthetic Data (`scripts/generate_data.py`)
Real street lamp and sensor data from the municipality is not public, so I wrote a Python script (using `random.seed(352)` so results stay the same) to make `sql/02_insert_data.sql` with **1,750 rows** in Çankaya:
- Points are made in WGS84 (`EPSG:4326`) and changed to `EPSG:5259` during insert.
- The first 130 roads cross sensitive zones so the queries find real overlaps.
- Sensor data is from Dec 15–21, 2026 at night (`19:00–04:59`).
- Poles `1..15` have 3–4 open `Light_Trespass` reports in the last 7 days to test the hotspot query (FR-10).

## 7. Spatial SQL Queries (`sql/03_spatial_queries.sql`)
I wrote 5 PostGIS queries to test the system. *Fill in the blanks after running them in pgAdmin 4.*

| # | What it checks | Type | Functions used | Rows found | Main result |
| :-: | :--- | :--- | :--- | :---: | :--- |
| **Q1** | Lamps breaking lux limits inside sensitive zones | Spatio-temporal | `ST_Within` | `[__ rows]` | `[Add top pole & max lux]` |
| **Q2** | Lamps with `tilt >= 15°` near hospitals or parks | Spatial | `ST_DWithin`, `ST_Distance`, `ST_Within` | `[__ rows]` | `[Add closest distance]` |
| **Q3** | Energy saved by dimming low-traffic roads to 50% | Spatial | `ST_Intersects`, `ST_Length` | `[__ rows]` | `[Add total kWh/hr saved]` |
| **Q4** | Complaint hotspots (3+ open reports, 50 m, 7 days) | Spatio-temporal | `ST_DWithin`, `ST_Distance`, `ST_Centroid`, `ST_Collect` | `[__ rows]` | `[Add top hotspot pole]` |
| **Q5** | Distance from broken lamps to closest working lamp | Spatial (KNN) | `<->`, `ST_Distance`, `CROSS JOIN LATERAL` | `[__ rows]` | `[Add max distance & High Risk count]` |

### Short Notes & Screenshots
- **Query 1:** `[Write 1 sentence + link screenshot]`
- **Query 2:** `[Write 1 sentence + link screenshot]`
- **Query 3:** `[Write 1 sentence + link screenshot]`
- **Query 4:** `[Write 1 sentence + link screenshot]`
- **Query 5:** `[Write 1 sentence + link screenshot]`

## 8. QGIS Maps
All maps are made in QGIS using **`EPSG:5259`** and include: **Title, Legend, Scale Bar, North Arrow, Coordinate Grid / CRS, and Data Source.**

1. **Map 1 – Study Area:** Çankaya area, OSM base map, sensitive zones, roads, and street lights. `[Add image path]`
2. **Map 2 – Light Pollution & Glare (Q1 & Q2):** Lamps that break lux limits and high-tilt lamps near hospitals/parks. `[Add image path]`
3. **Map 3 – Energy Saving Roads (Q3):** Low-traffic roads inside sensitive zones that can be dimmed. `[Add image path]`
4. **Map 4 – Hotspots & Broken Lamps (Q4 & Q5):** Complaint cluster points and broken lamps by risk level. `[Add image path]`

## 9. Problems and Future Work
- **Test data:** Lamp power, tilt angles, and sensor logs are synthetic. Real city data would make the results more useful.
- **Time filters:** Query 3 shows power saved for *1 hour* (for `00:00–06:00`, multiply by 6 hours). Query 4 looks at the last 7 days from `MAX(reported_at)`, but a real app would use `NOW()`.
- **User roles:** NFR-2 asks for different roles for staff and public users, but SQL `CREATE ROLE` / `GRANT` commands are not added yet. They should be added in a real system.
- **Real-world effects:** Trees, weather, and tall buildings are not in the model yet, even though they block light.
- **Next steps:** Use live sensors, build a simple web map for reports, and compare results with NASA VIIRS maps from different years.

## 10. Conclusion
In this project, I used PostgreSQL/PostGIS, Python, and QGIS to study light pollution, energy waste, and broken street lamps in Çankaya, Ankara. Using `EPSG:5259` makes meter checks accurate. Not saving geometry in `sensor_readings` and hashing citizen IDs keeps the database clean and KVKK safe. `[Add 2 simple sentences about your final numbers after running the queries and making the maps.]`

## 11. References
- `[Scopus paper 1]`
- `[Scopus paper 2]`
- `[Scopus paper 3]`
- PostGIS Documentation (`https://postgis.net/documentation/`)
- QGIS User Guide (`https://docs.qgis.org/`)
- UN Sustainable Development Goals (`https://sdgs.un.org/goals`)
- `[Add NASA VIIRS, OpenStreetMap, and CORINE links with download date]`
