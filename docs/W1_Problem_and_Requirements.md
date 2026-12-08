# W1 Deliverable: Problem Definition, UN SDG Linkage, Legal/Ethical Analysis & Requirements-I

## 1. Problem Definition
In many cities, outdoor streetlights stay at 100% brightness all night, even when there are no cars or pedestrians around. In addition, poorly angled lights shine directly into apartment windows, hospital rooms, and city parks. This problem is called **light pollution** (or **light trespass**). It wastes a lot of electricity, increases energy costs, disturbs people's sleep, and harms nocturnal animals.

**LumiGIS** solves this problem using a spatial database (**PostgreSQL/PostGIS**). The system combines streetlight locations, light sensor data, satellite night-light images, and city land-use maps to find areas with excessive lighting and suggest smart dimming schedules.

---

## 2. UN Sustainable Development Goals (SDG) & Indicator Measurement
LumiGIS supports three UN Sustainable Development Goals and measures their progress using spatial analysis:

1. **Primary – SDG 7 (Affordable and Clean Energy), Target 7.3 & Indicator 7.3.1 (Energy Efficiency):**
   * *How LumiGIS Measures It:* The system checks streetlights on low-traffic roads between **01:00 and 05:00**. If these lights run at 100% power, LumiGIS calculates how much electricity (in **kWh**) is wasted and how much energy can be saved by dimming them.
2. **Secondary – SDG 11 (Sustainable Cities and Communities), Target 11.6 (Urban Environmental Quality):**
   * *How LumiGIS Measures It:* Using spatial buffers (`ST_Buffer`, `ST_DWithin`) around hospitals and residential buildings, the system counts how many sensitive buildings receive light above safe limits (for example, more than 5 lux at bedroom or hospital windows).
3. **Secondary – SDG 15 (Life on Land), Target 15.5 (Biodiversity Protection):**
   * *How LumiGIS Measures It:* The system finds bright, upward-facing lights inside or near city parks and green corridors, helping create "Dark Buffer Zones" to protect local wildlife.

---

## 3. Mini-World Definition
* **Study Area (Spatial Scope):** **Çankaya District, Ankara, Turkey**. This area includes busy main roads (such as Eskişehir Yolu and Atatürk Bulvarı), hospitals, residential neighborhoods, and large parks (such as Dikmen Vadisi and Kuğulu Park).
* **Time Scope:** Nighttime hours (**18:00 – 06:00**), divided into busy evening hours (18:00–00:00) and quiet late-night hours (00:00–06:00).
* **Main Objects (Entities) in the System:**
  * Streetlight poles and lamps (location, height, tilt angle, power in watts, brightness in lumens).
  * Light (lux) and motion sensors installed on poles or buildings.
  * Sensitive areas (polygons of hospitals, residential blocks, and parks).
  * Road segments (road type, speed limit, nighttime traffic level).
  * Citizen complaints about bright lights and municipal maintenance teams.

---

## 4. Legal and Ethical Aspects
1. **Privacy and Data Protection (KVKK – Law No. 6698):**
   * Smart streetlights with motion or optical sensors must not violate people's privacy. LumiGIS sensors do not record faces, videos, or car license plates. They only send anonymous numbers (such as light level in lux and vehicle count).
   * When citizens report a light problem, their personal details and exact home addresses are hidden using anonymous IDs.
2. **Road Safety Rules (TS EN 13201 Standard):**
   * Saving electricity must not make streets unsafe. Dimming schedules must follow **TS EN 13201** lighting standards so that pedestrian crossings, intersections, and busy roads always have enough light for safety.
3. **Fairness Across Neighborhoods:**
   * Smart lighting improvements should be applied fairly to all neighborhoods, not only to rich or central districts.

---

## 5. System Requirements – I

### Functional Requirements (FR)
* **FR-1 (Streetlight Inventory):** The system shall store the exact coordinates (`Point`) and technical details (wattage, lumen, tilt angle) of all streetlights.
* **FR-2 (Sensitive Zones):** The system shall create buffer zones (`Polygon`) around hospitals, homes, and parks with maximum allowed light limits.
* **FR-3 (Light Trespass Detection):** The system shall find streetlights inside buffer zones that exceed light limits or shine upward.
* **FR-4 (Energy Waste Analysis):** The system shall find low-traffic roads (`LineString`) where lights stay at 100% power after 00:00 and calculate wasted kWh.
* **FR-5 (Citizen Complaints & Maintenance):** The system shall record citizen complaints on a map, match them to the nearest streetlight, and create repair tasks for maintenance teams.
* **FR-6 (Satellite Data Comparison):** The system shall compare NASA VIIRS nighttime satellite images with streetlight locations to verify bright hotspots.

### Non-Functional Requirements (NFR)
* **NFR-1 (Coordinate System):** All map data shall use a metric Projected Coordinate Reference System (**EPSG:5259** – TUREF / TM30 or **EPSG:32636** – UTM Zone 36N) so distance and buffer calculations are accurate in meters.
* **NFR-2 (Security & Privacy):** The database shall block raw camera/video data and use role-based access control for municipal staff and public users.
* **NFR-3 (Performance):** Spatial tables shall use PostGIS spatial indexes (`GiST`) so map queries run fast.
