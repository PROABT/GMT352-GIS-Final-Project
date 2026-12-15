# W2 Deliverable: Stakeholders & Requirements-II

## 1. Stakeholders (Actors)
* **Municipal Lighting Engineer:** Controls streetlights, checks wasted electricity, and sets night dimming times.
* **Urban Planner:** Uses satellite maps and buffer zones to stop too much light near hospitals and parks.
* **Field Technician:** Fixes broken lights and changes pole angles on the street.
* **Citizen:** Reports very bright or broken lights on a map without sharing private info (safe for KVKK).

## 2. Detailed Requirements (Requirements-II)
* **FR-7 (Buffer Limits):** Hospitals have a 100m buffer (max 5 lux), homes have a 50m buffer (max 10 lux), and parks have a 150m buffer (max 2 lux).
* **FR-8 (Light Alert):** If a sensor reads light higher than the limit, the system marks it as a problem.
* **FR-9 (Night Dimming):** On quiet roads between 00:00 and 06:00, the system lowers light power to 50% and calculates saved electricity (kWh).
* **FR-10 (Fast Repair):** If 3 or more people complain within 50m of the same light pole in 7 days, the system creates an urgent repair job.
* **DR-1 (Data Links):** Every sensor reading and citizen report must connect to a real streetlight ID (`pole_id`).
* **DR-2 (Data Size):** Every main table in the database will have at least 200 rows.
