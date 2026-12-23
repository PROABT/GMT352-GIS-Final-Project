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
