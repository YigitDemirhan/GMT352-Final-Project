-- 1. PostGIS eklentisini aktifleştir
CREATE EXTENSION IF NOT EXISTS postgis;

-- 2. Mahalleler (Neighborhood)
CREATE TABLE neighborhood (
    neighborhood_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    population INTEGER NOT NULL CHECK (population >= 0),
    geom GEOMETRY(MultiPolygon, 5255) NOT NULL
);

-- 3. Yeşil Alanlar / Parklar (Green Space)
CREATE TABLE green_space (
    park_id SERIAL PRIMARY KEY,
    neighborhood_id INTEGER REFERENCES neighborhood(neighborhood_id) ON DELETE SET NULL,
    name VARCHAR(150) NOT NULL,
    park_type VARCHAR(50) NOT NULL,
    wheelchair_access BOOLEAN DEFAULT FALSE,
    has_lighting BOOLEAN DEFAULT TRUE,
    geom GEOMETRY(MultiPolygon, 5255) NOT NULL
);

-- 4. Bakım Ekipleri (Maintenance Team)
CREATE TABLE maintenance_team (
    team_id SERIAL PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    contact_unit VARCHAR(100) NOT NULL
);

-- 5. Çevresel Sensörler (Environmental Sensor)
CREATE TABLE environmental_sensor (
    sensor_id SERIAL PRIMARY KEY,
    park_id INTEGER REFERENCES green_space(park_id) ON DELETE CASCADE,
    sensor_model VARCHAR(100) NOT NULL,
    status VARCHAR(30) DEFAULT 'Active',
    install_date DATE NOT NULL,
    geom GEOMETRY(Point, 5255) NOT NULL
);

-- 6. Sensör Ölçümleri (Sensor Reading)
CREATE TABLE sensor_reading (
    reading_id SERIAL PRIMARY KEY,
    sensor_id INTEGER REFERENCES environmental_sensor(sensor_id) ON DELETE CASCADE,
    recorded_at TIMESTAMP NOT NULL,
    temperature_c DOUBLE PRECISION,
    humidity_pct DOUBLE PRECISION CHECK (humidity_pct BETWEEN 0 AND 100),
    pm25_ugm3 DOUBLE PRECISION CHECK (pm25_ugm3 >= 0)
);

-- 7. Vatandaş Bildirimleri (Citizen Report - KVKK uyumlu anonim ID)
CREATE TABLE citizen_report (
    report_id SERIAL PRIMARY KEY,
    park_id INTEGER REFERENCES green_space(park_id) ON DELETE CASCADE,
    team_id INTEGER REFERENCES maintenance_team(team_id) ON DELETE SET NULL,
    issue_type VARCHAR(100) NOT NULL,
    status VARCHAR(30) DEFAULT 'Submitted',
    reported_at TIMESTAMP NOT NULL,
    citizen_hash VARCHAR(64) NOT NULL,
    geom GEOMETRY(Point, 5255) NOT NULL
);

-- 8. Mekansal İndeksler (GiST - NFR-3 gereksinimi)
CREATE INDEX idx_neighborhood_geom ON neighborhood USING GIST (geom);
CREATE INDEX idx_green_space_geom ON green_space USING GIST (geom);
CREATE INDEX idx_sensor_geom ON environmental_sensor USING GIST (geom);
CREATE INDEX idx_report_geom ON citizen_report USING GIST (geom);
