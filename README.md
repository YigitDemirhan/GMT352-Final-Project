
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

---

## 5. Stakeholders (Actors) & System Usage (Requirements – II)
* **Urban Planners & Municipal Decision-Makers:** Use spatial queries and SDG 11.7.1 metrics to identify underserved neighborhoods (beyond a 300 m walking distance to parks) and prioritize new green space investments.
* **Environmental Engineers / Analysts:** Monitor time-series sensor data (temperature, humidity, PM2.5) to detect Urban Heat Island (UHI) hotspots and air quality anomalies.
* **Citizens (Residents):** Submit georeferenced reports about park conditions (e.g., broken lighting, irrigation issues, waste) and check nearby park accessibility features.
* **Maintenance Teams:** Receive assigned citizen reports, update repair statuses, and log completed maintenance tasks in specific green spaces.
* **System / GIS Administrator:** Manages spatial database integrity (SRID consistency, GiST indexing), user roles, and KVKK/GDPR data anonymization rules.

---

## 6. Entity-Relationship (ER) Diagram
The database consists of **6 core entities** (exceeding the minimum requirement of 5 entities) designed for PostgreSQL/PostGIS:

```mermaid
erDiagram
    NEIGHBORHOOD {
        int neighborhood_id PK
        varchar name
        varchar district
        int population
        geometry geom "Polygon (EPSG:5255)"
    }
    GREEN_SPACE {
        int park_id PK
        int neighborhood_id FK
        varchar name
        varchar park_type
        boolean wheelchair_access
        boolean has_lighting
        geometry geom "Polygon (EPSG:5255)"
    }
    ENVIRONMENTAL_SENSOR {
        int sensor_id PK
        int park_id FK
        varchar sensor_model
        varchar status
        date install_date
        geometry geom "Point (EPSG:5255)"
    }
    SENSOR_READING {
        int reading_id PK
        int sensor_id FK
        timestamp recorded_at
        float temperature_c
        float humidity_pct
        float pm25_ugm3
    }
    CITIZEN_REPORT {
        int report_id PK
        int park_id FK
        int team_id FK
        varchar issue_type
        varchar status
        timestamp reported_at
        varchar citizen_hash "Anonymized ID (KVKK)"
        geometry geom "Point (EPSG:5255)"
    }
    MAINTENANCE_TEAM {
        int team_id PK
        varchar team_name
        varchar specialization
        varchar contact_unit
    }

    NEIGHBORHOOD ||--o{ GREEN_SPACE : "contains"
    GREEN_SPACE ||--o{ ENVIRONMENTAL_SENSOR : "hosts"
    ENVIRONMENTAL_SENSOR ||--o{ SENSOR_READING : "generates"
    GREEN_SPACE ||--o{ CITIZEN_REPORT : "receives"
    MAINTENANCE_TEAM ||--o{ CITIZEN_REPORT : "resolves"
```

---

## 7. UML Design Diagrams

### 7.1 Class Diagram
Illustrates the static structure of the system, including **Association**, **Aggregation**, and **Inheritance** (`AirQualitySensor` and `WeatherSensor` inherit from `EnvironmentalSensor`).

```mermaid
classDiagram
    class Neighborhood {
        -int neighborhood_id
        -String name
        -String district
        -int population
        -Geometry geom
        +calcGreenSpacePerCapita() float
        +getUnderservedArea() Geometry
    }

    class GreenSpace {
        -int park_id
        -String name
        -String park_type
        -boolean wheelchair_access
        -boolean has_lighting
        -Geometry geom
        +calcAreaSqm() float
        +getBufferZone(int meters) Geometry
    }

    class EnvironmentalSensor {
        <<abstract>>
        -int sensor_id
        -String sensor_model
        -String status
        -Date install_date
        -Geometry geom
        +checkCalibration() boolean
        +recordReading() SensorReading
    }

    class AirQualitySensor {
        -float pm25_threshold
        +detectPollutionSpike() boolean
    }

    class WeatherSensor {
        -float heat_threshold_c
        +detectHeatIsland() boolean
    }

    class SensorReading {
        -int reading_id
        -Timestamp recorded_at
        -float temperature_c
        -float humidity_pct
        -float pm25_ugm3
        +isAnomaly() boolean
    }

    class CitizenReport {
        -int report_id
        -String issue_type
        -String status
        -Timestamp reported_at
        -String citizen_hash
        -Geometry geom
        +updateStatus(String newStatus) void
    }

    class MaintenanceTeam {
        -int team_id
        -String team_name
        -String specialization
        +assignReport(CitizenReport r) void
        +resolveReport(int report_id) void
    }

    Neighborhood "1" -- "0..*" GreenSpace : contains
    GreenSpace "1" o-- "0..*" EnvironmentalSensor : hosts
    EnvironmentalSensor <|-- AirQualitySensor : is-a
    EnvironmentalSensor <|-- WeatherSensor : is-a
    EnvironmentalSensor "1" -- "0..*" SensorReading : generates
    GreenSpace "1" -- "0..*" CitizenReport : receives
    MaintenanceTeam "1" -- "0..*" CitizenReport : resolves
```

### 7.2 Use-Case Diagram
Describes the functional interactions between stakeholders (actors) and the geospatial system, including `<<include>>` and `<<extend>>` relationships.

```mermaid
flowchart LR
    Citizen([Citizen])
    Planner([Urban Planner])
    Analyst([Environmental Analyst])
    Team([Maintenance Team])
    Admin([GIS Admin])

    subgraph System [Urban Green Space & Environmental Monitoring System]
        UC1(Submit Citizen Report)
        UC2(Anonymize User ID - KVKK)
        UC3(Attach Geo-Location)
        UC4(Query Park Accessibility / SDG 11.7.1)
        UC5(Monitor Sensor Readings)
        UC6(Flag Environmental Anomaly)
        UC7(Assign & Resolve Maintenance Task)
        UC8(Validate Geometries & Manage DB)
    end

    Citizen --> UC1
    Citizen --> UC4
    UC1 -. "<<include>>" .-> UC2
    UC1 -. "<<include>>" .-> UC3

    Planner --> UC4
    Analyst --> UC5
    UC6 -. "<<extend>>" .-> UC5

    Team --> UC7
    Admin --> UC8
```

### 7.3 State-Machine Diagram (Citizen Report Lifecycle)
Visualizes the permitted states, transitions, and triggering events for a `CitizenReport` object from submission to closure.

```mermaid
stateDiagram-v2
    [*] --> Submitted : citizen submits report

    Submitted --> UnderReview : system validates geometry & anonymizes ID
    UnderReview --> Rejected : duplicate or invalid location
    Rejected --> [*]

    UnderReview --> Assigned : manager assigns MaintenanceTeam
    Assigned --> InProgress : team arrives on site

    InProgress --> Resolved : repair completed & logged
    InProgress --> Escalated : requires external equipment
    Escalated --> InProgress : equipment provided

    Resolved --> Closed : quality check passed
    Resolved --> Assigned : issue persists (reopened)
    Closed --> [*]
```


---

## 8. Literature Integration (Scopus-Indexed Paper)
* **Reference:** *Green Urban Public Spaces Accessibility: A Spatial Analysis for the Urban Area of the 14 Italian Metropolitan Cities Based on SDG Methodology*, published in **Land** (MDPI, Scopus-indexed), Vol. 13, Issue 12, Article 2174, 2024.
* **Key Findings:** The study evaluates UN SDG Indicator 11.7.1 across 14 metropolitan cities using open-source spatial data (OpenStreetMap) and GIS proximity analysis. It highlights that OpenStreetMap is a recommended open data source for identifying public green spaces when official ownership cadastres are incomplete, and applies walking-distance thresholds of **300 m** (IUCN 3-30-300 rule) and **400 m** (UN SDG 11.7.1 metadata) to measure equitable access.
* **Utilization in Our System Design:**
  1. **Data Source Selection:** Following the paper's methodology, real-world park polygons for Ankara (Yenimahalle/Çankaya) were extracted from OpenStreetMap (`leisure=park`) and integrated into our PostGIS database (`osm_ankara_parks`) in **EPSG:5255**.
  2. **Spatial Query Thresholds:** Our accessibility query (`Query 2` using `ST_DWithin`) directly adopts the **300 m walking threshold** referenced in the paper to identify underserved neighborhoods.
  3. **Inclusiveness Attributes:** To address the paper's emphasis on safe and inclusive public spaces under SDG 11.7, we added `wheelchair_access` and `has_lighting` attributes to our `green_space` entity.

