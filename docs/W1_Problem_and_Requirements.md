# W1 Deliverable: Problem Definition, UN SDG Linkage, Legal/Ethical Analysis & Requirements-I

## 1. Problem Definition
Rapid urbanization and uncalibrated outdoor lighting infrastructure cause severe **Artificial Light at Night (ALAN)** pollution, manifesting as upward skyglow, glare, and **light trespass** (unwanted light spilling onto neighboring properties, hospital wards, and wildlife habitats). Conventional street lighting systems operate at 100% static capacity throughout the night regardless of real-time pedestrian/vehicular traffic density or adjacent land-use sensitivity. This results in substantial municipal electricity waste, increased carbon emissions, circadian rhythm disruption in residents and patients, and ecological fragmentation in urban parks.

**LumiGIS** addresses this spatial engineering problem by integrating streetlamp inventory data, ambient lux sensor readings, satellite nighttime radiance, and urban land-use boundaries into a spatially enabled relational database (PostgreSQL/PostGIS) to detect light-trespass violations and optimize adaptive dimming schedules.

---

## 2. UN Sustainable Development Goals (SDG) Linkage & Indicator Measurement
This system directly contributes to three UN SDGs:

1. **Primary – SDG 7 (Affordable and Clean Energy), Target 7.3 & Indicator 7.3.1 (Energy Efficiency):**
   * *System Contribution & Measurement:* LumiGIS calculates wattage waste per road segment by cross-referencing luminaire power ratings (`wattage`), active dimming states, and nighttime traffic classes. By identifying streetlamps operating at full power on low-traffic roads between 01:00 and 05:00, the system quantifies potential kilowatt-hour (kWh) savings and tracks energy intensity improvements over time.
2. **Secondary – SDG 11 (Sustainable Cities and Communities), Target 11.6 (Urban Environmental Quality):**
   * *System Contribution & Measurement:* Using spatial buffering (`ST_Buffer`, `ST_DWithin`) around hospitals and high-density residential zones, the system measures the percentage of sensitive buildings exposed to illuminance exceeding threshold limits (e.g., >5 lux vertical illuminance at bedroom/ward windows).
3. **Secondary – SDG 15 (Life on Land), Target 15.5 (Biodiversity & Habitat Protection):**
   * *System Contribution & Measurement:* Tracks upward light ratio (ULR) and high-blue-spectrum (high Kelvin) luminaires intersecting urban ecological corridors and parks, establishing "Dark Sky Buffer Zones" to protect nocturnal fauna.

---

## 3. Mini-World Definition
* **Spatial Extent:** **Çankaya District, Ankara, Turkey** — a heterogeneous urban environment containing high-traffic arterial roads (e.g., Eskişehir Yolu, Atatürk Bulvarı), major healthcare facilities (hospitals), dense residential neighborhoods, and ecological green corridors (e.g., Dikmen Vadisi, Kuğulu Park, Eymir buffer).
* **Temporal Scope:** Nighttime operational window (**18:00 – 06:00**), segmented into peak evening hours (18:00–00:00) and off-peak late-night hours (00:00–06:00).
* **Core Entities in the Mini-World:**
  * Physical street lighting poles and luminaires (location, pole height, tilt angle, lumen output, color temperature in Kelvin, fixture shielding type).
  * Ambient light (lux) and motion IoT sensors mounted on poles or building facades.
  * Sensitive land-use polygons (hospitals, residential blocks, urban parks/ecological zones).
  * Road network segments (road hierarchy, speed limit, nighttime traffic volume class).
  * Citizen light-trespass complaint reports and municipal maintenance/calibration teams.

---

## 4. Legal and Ethical Aspects
1. **Personal Data Protection & Surveillance Ethics (KVKK – Law No. 6698):**
   * Smart streetlights equipped with adaptive motion or optical sensors can inadvertently become mass surveillance tools. To comply with KVKK and privacy-by-design principles, LumiGIS enforces **edge-level anonymization**: sensors transmit only aggregated scalar metrics (ambient lux levels and anonymized vehicle/pedestrian counts) without capturing or storing facial images or license plates.
   * Citizen complaint locations and reporter identities are stored using anonymized user hashes and spatial aggregation so individual home addresses are not publicly exposed.
2. **Public Safety Standards & Municipal Liability (TS EN 13201):**
   * Dimming streetlights to save energy introduces an ethical and legal trade-off between sustainability and public safety. Dimming profiles must strictly adhere to **TS EN 13201** road lighting standards, ensuring minimum luminance thresholds are maintained at pedestrian crossings, intersections, and high-crime or high-accident corridors.
3. **Spatial Equity & Algorithmic Fairness:**
   * Optimization algorithms must not disproportionately prioritize central commercial districts for smart upgrades while leaving lower-income peripheral neighborhoods either over-exposed to glare or under-lit due to delayed maintenance.

---

## 5. System Requirements – I (Initial Functional & Non-Functional Requirements)

### Functional Requirements (FR)
* **FR-1 (Spatial Inventory Management):** The system shall store and manage georeferenced locations (`Point`) and technical attributes (wattage, lumen, Kelvin, tilt angle, shielding) of all municipal streetlights.
* **FR-2 (Sensitive Zone Buffering):** The system shall define spatial buffer zones (`Polygon`) around hospitals, residential blocks, and ecological parks with maximum permissible nighttime lux thresholds.
* **FR-3 (Light Trespass Detection):** The system shall spatially query streetlights located within sensitive buffer zones whose measured lux levels or unshielded upward tilt angles violate zone thresholds.
* **FR-4 (Adaptive Dimming & Energy Waste Analysis):** The system shall identify road segments (`LineString`) with low nighttime traffic volume where luminaires remain at 100% power after 00:00, estimating excess kWh consumption.
* **FR-5 (Citizen Complaint & Field Maintenance Routing):** The system shall geocode citizen light-trespass complaints, link them to the nearest responsible streetlight(s), and generate maintenance work orders.
* **FR-6 (Remote Sensing Integration):** The system shall overlay satellite nighttime radiance rasters (NASA VIIRS Black Marble) with vector streetlamp density to validate macro-scale skyglow hotspots.

### Non-Functional Requirements (NFR)
* **NFR-1 (Spatial Reference Consistency):** All vector geometries shall be stored in a unified Projected Coordinate Reference System (**EPSG:5259** – TUREF / TM30 or **EPSG:32636** – WGS 84 / UTM zone 36N) to ensure accurate metric distance and buffer calculations.
* **NFR-2 (Privacy & Data Security):** Sensor ingestion endpoints shall reject raw video/image payloads and enforce role-based access control (RBAC) for municipal operators, researchers, and public users.
* **NFR-3 (Scalability & Indexing):** Spatial tables shall utilize GiST spatial indexes in PostGIS to execute multi-layer spatial joins within sub-second response times.
