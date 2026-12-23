# LumiGIS: Urban Light Pollution & Smart Lighting Project

**Course:** GMT 352 – Geographical Information Systems (Hacettepe University, Geomatics Engineering)  
**Instructor:** Dr. Berk Anbaroğlu  
**Student:** Ali Bumin Töremen  
**Study Area:** Çankaya, Ankara (`32.78–32.90° E`, `39.84–39.93° N`)  
**Coordinate System:** `EPSG:5259` (TUREF / TM30, for accurate meter measurements)

## About the Project
LumiGIS is a GIS project about street lighting and light pollution in **Çankaya, Ankara**. The main idea is to find places where street lights shine too brightly (*light trespass*), save electricity late at night when fewer cars are on the road, and protect sensitive areas like hospitals, residential buildings, and parks. It also lets citizens report broken or disturbing lamps without sharing personal information.

## UN Sustainable Development Goals (SDGs)
- **SDG 7 (Affordable and Clean Energy) – Target 7.3 / Indicator 7.3.1:** Helps save energy by finding roads that stay at full brightness late at night and can be dimmed.
- **SDG 11 (Sustainable Cities and Communities) – Target 11.6:** Aims to lower light pollution and make city lighting better for people living nearby.
- **SDG 15 (Life on Land) – Target 15.5:** Helps protect urban parks, wildlife, and birds from too much artificial light at night.

## Folders & Files
```text
GMT352-GIS-Final-Project/
├── docs/
│   ├── W1_Problem_and_Requirements.md # Problem, SDGs, legal/ethical notes & FR-1..FR-6
│   ├── W2_Requirements.md             # Stakeholders, FR-7..FR-10 & data rules
│   ├── W3_Database_and_Queries.md     # Database design, test data & query results
│   └── Final_Report.md                # Final project report (Dec 27)
├── diagrams/
│   ├── street_light_er_diagram.png
│   ├── smart_lighting_class_diagram.png
│   ├── street_light_state_diagram.png
│   └── street_light_use_case.png
├── sql/
│   ├── 01_create_tables.sql           # Tables, rules, and GiST spatial indexes
│   ├── 02_insert_data.sql             # Generated test data (1,750 rows)
│   └── 03_spatial_queries.sql         # 5 spatial SQL queries
├── data/                              # Planned real data (NASA VIIRS Nighttime Lights, OpenStreetMap)
├── scripts/
│   └── generate_data.py               # Python script to create 1,750 test rows
└── README.md
```

## Tools Used
- **Database:** PostgreSQL + PostGIS (with `GiST` spatial indexes)
- **Data Generation:** Python 3 (built-in libraries only, `random.seed(352)`)
- **Diagrams:** Mermaid (ER, Class, State) and PlantUML (Use-Case)
- **Mapping:** QGIS (planned for final maps with OpenStreetMap and NASA VIIRS layers)

## Database & Queries (Short Summary)
- **6 Tables (`sql/01_create_tables.sql`):**
  - With geometry: `sensitive_zones` (`Polygon`), `road_segments` (`LineString`), `street_lights` (`Point`), `lux_sensors` (`Point`), `citizen_reports` (`Point`)
  - Without geometry: `sensor_readings` (only stores time, lux value, and traffic count because the location is already stored on the connected pole)
  - **Privacy (KVKK):** No names or camera images are saved. Reports use a SHA-256 `reporter_hash`, and sensors only count numbers (`traffic_count`).
- **Test Data (`scripts/generate_data.py`):** Creates 1,750 synthetic rows in total: `200` zones, `200` roads, `300` poles, `200` sensors, `600` sensor readings, and `250` citizen reports.
- **5 Spatial Queries (`sql/03_spatial_queries.sql` — all tested in pgAdmin 4, under 0.5 s each):**
  1. Find bright lamps inside sensitive zones that break the lux limit (`ST_Within` — **119 rows**).
  2. Find lamps near hospitals and parks with a high upward tilt angle (`ST_DWithin`, `ST_Distance` — **6 rows**).
  3. Calculate how much energy (kWh) can be saved by dimming low-traffic roads (`ST_Intersects`, `ST_Length` — **46 rows**).
  4. Find complaint hotspots where 3+ reports happen within 50 m in 7 days (`ST_DWithin`, `ST_Centroid` — **23 rows**).
  5. Find the nearest working lamp for each broken lamp using KNN (`<->` — **29 rows**).

More details and Windows setup notes are in [`docs/W3_Database_and_Queries.md`](docs/W3_Database_and_Queries.md).

## How to Run
1. Run the Python script to create `sql/02_insert_data.sql`:
   ```bash
   python scripts/generate_data.py
   ```
2. Create a database named `lumigis` in PostgreSQL / pgAdmin 4 with `UTF8` encoding and PostGIS enabled *(see `docs/W3_Database_and_Queries.md` for Windows `--locale=C` / `template0` notes)*.
3. Run the SQL files in order:
   - `sql/01_create_tables.sql`
   - `sql/02_insert_data.sql`
   - `sql/03_spatial_queries.sql` *(select and run each `SELECT` query one by one to see all 5 results)*
4. Open QGIS, connect to the `lumigis` database (`EPSG:5259`), and view the layers on the map.

## Schedule & Progress
- [x] **W1 (8 Dec):** Repo setup, UN SDGs, problem definition, legal/ethical notes, and Requirements-I.
- [x] **W2 (15 Dec):** Requirements-II (`docs/W2_Requirements.md`), ER diagram, and 3 UML diagrams (`diagrams/`).
- [x] **W3 (22 Dec):** Database tables, Python data script, `02_insert_data.sql`, 5 spatial SQL queries, local pgAdmin 4 tests, and W3 doc completed.
- [ ] **Final (27 Dec):** Add literature review (Scopus), NASA VIIRS & OSM layers, QGIS maps, and submit the final report on *hadi*.
