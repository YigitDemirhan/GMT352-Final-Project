
# GMT 352 – Final Project: Urban Green Space Accessibility & Environmental Monitoring System (Ankara)

* **Student:** Yiğit Hasan Demirhan
* **Student ID:** 2230674046
* **Department:** Department of Geomatics Engineering, Hacettepe University
* **Course:** GMT 352 – Geographical Information Systems
* **Instructor:** Dr. Berk Anbaroğlu

## 1. UN Sustainable Development Goals (SDG) Linkage & Problem Definition
Rapid urbanization in metropolitan areas such as Ankara leads to unequal access to public green spaces and intensifies the Urban Heat Island (UHI) effect. Decision-makers often lack an integrated geospatial system that simultaneously tracks green space accessibility, microclimatic conditions, and citizen feedback.

* **Selected UN SDG:** **SDG 11 – Sustainable Cities and Communities**
* **Target 11.7:** *By 2030, provide universal access to safe, inclusive and accessible, green and public spaces, in particular for women and children, older persons and persons with disabilities.*
* **Indicator 11.7.1:** *Average share of the built-up area of cities that is open space for public use for all, by sex, age and persons with disabilities.*

**Contribution to Measuring SDG Indicators:**
This system integrates spatial vector data (neighborhood boundaries, parks, pedestrian networks) with environmental sensor readings and maintenance reports. Through spatial SQL queries (e.g., buffer analysis, area ratios, and proximity calculations), the system directly quantifies the share of public green space per neighborhood, identifies underserved populations beyond a 300-meter walking threshold, and monitors environmental quality (temperature, air quality) within these spaces.

---

## 2. Legal and Ethical Aspects
* **Personal Data Protection (KVKK / GDPR):** Citizen-submitted reports (e.g., maintenance issues, safety concerns) include geographic coordinates and user identifiers. To comply with Turkey's Personal Data Protection Law (KVKK No. 6698), personal identifiers must be pseudonymized, and exact home locations must not be stored or exposed publicly.
* **Data Licensing & Open Data Compliance:** Real-world spatial datasets (e.g., OpenStreetMap) will be used in compliance with the Open Database License (ODbL), ensuring proper attribution.
* **Spatial Equity & Algorithmic Bias:** Crowdsourced citizen reports tend to be denser in higher-income or digitally literate neighborhoods. The system must not allocate maintenance resources solely based on report volume; it must combine citizen data with objective spatial accessibility metrics to prevent reinforcing socio-economic inequalities.
* **Data Accuracy & Transparency:** Environmental sensor data must include timestamps and calibration statuses so that faulty readings do not mislead public health or municipal decisions.

---

## 3. Mini-World Definition
The mini-world represents the urban green space management and environmental monitoring ecosystem of **Ankara (specifically focusing on selected districts such as Yenimahalle and Çankaya)**.

* **Spatial Extent & Coordinate System:** Ankara metropolitan area; spatial data stored in **WGS 84 (EPSG:4326)** or projected to **ITRF96 / TM33 (EPSG:5255)** for accurate metric area and distance calculations.
* **Core Real-World Objects (Entities):**
  1. **Neighborhoods:** Administrative polygons containing population and demographic attributes.
  2. **Green Spaces (Parks/Recreation Areas):** Polygons representing public parks, categorized by type, area, and accessibility features (e.g., wheelchair access, lighting).
  3. **Environmental Sensors:** Point locations installed inside or near green spaces that periodically record temperature, humidity, and PM2.5 air quality levels.
  4. **Sensor Readings:** Time-series measurements linked to specific environmental sensors.
  5. **Citizen Reports:** Georeferenced point submissions from citizens reporting issues (e.g., broken lighting, irrigation failure, waste) within a green space.
  6. **Maintenance Teams:** Municipal units assigned to resolve citizen reports and maintain specific green spaces.

---

## 4. Requirements – I

### 4.1 Functional Requirements
* **FR-1 (Spatial Data Storage):** The system shall store and manage vector geometries (polygons for neighborhoods and green spaces; points for sensors and citizen reports).
* **FR-2 (Accessibility Analysis):** The system shall calculate the total green space area per capita for each neighborhood and identify areas outside a 300 m / 500 m buffer of any park.
* **FR-3 (Environmental Monitoring):** The system shall log time-series readings from environmental sensors and flag anomalies (e.g., high PM2.5 or extreme heat).
* **FR-4 (Issue Tracking):** The system shall allow citizens to submit georeferenced reports and allow municipal managers to assign these reports to maintenance teams.
* **FR-5 (Spatial Querying):** The system shall support spatial queries (e.g., `ST_Within`, `ST_DWithin`, `ST_Area`, `ST_Intersects`) to evaluate SDG 11.7.1 metrics.

### 4.2 Non-Functional Requirements
* **NFR-1 (Data Integrity):** All spatial records must have valid geometries (`ST_IsValid`) and a consistent Spatial Reference Identifier (SRID).
* **NFR-2 (Privacy & Security):** User contact details in citizen reports must be restricted to authorized municipal roles and anonymized in analytical exports.
* **NFR-3 (Scalability):** The database schema must handle at least 200+ records per table efficiently using spatial indexing (GiST).
* **NFR-4 (Interoperability):** The database must be compatible with open-source GIS software (QGIS) and standard spatial formats (GeoJSON, Shapefile).
