-- 1. NEIGHBORHOOD (200 Mahalle - Ankara Yenimahalle & Çankaya ölçeğinde 20x10 grid)
INSERT INTO neighborhood (name, district, population, geom)
SELECT
    'Mahalle_' || i,
    CASE WHEN i % 2 = 0 THEN 'Yenimahalle' ELSE 'Çankaya' END,
    (5000 + floor(random() * 25000))::int,
    ST_Multi(
        ST_MakeEnvelope(
            480000 + ((i - 1) % 20) * 1000,
            4415000 + ((i - 1) / 20) * 1000,
            480000 + ((i - 1) % 20) * 1000 + 1000,
            4415000 + ((i - 1) / 20) * 1000 + 1000,
            5255
        )
    )
FROM generate_series(1, 200) AS i;

-- 2. GREEN_SPACE (220 Park - Mahallelerin içine yerleştirilmiş poligonlar)
INSERT INTO green_space (neighborhood_id, name, park_type, wheelchair_access, has_lighting, geom)
SELECT
    n.neighborhood_id,
    'Park_' || i,
    (ARRAY['Neighborhood Park', 'Botanical Garden', 'Recreation Area', 'Children Playground'])[1 + (i % 4)],
    (random() > 0.35),
    (random() > 0.20),
    ST_Multi(
        ST_Buffer(
            ST_SetSRID(
                ST_MakePoint(
                    ST_XMin(n.geom) + 200 + random() * 600,
                    ST_YMin(n.geom) + 200 + random() * 600
                ),
                5255
            ),
            40 + random() * 110
        )
    )
FROM generate_series(1, 220) AS i
JOIN neighborhood n ON n.neighborhood_id = 1 + ((i - 1) % 200);

-- 3. MAINTENANCE_TEAM (200 Bakım Ekibi)
INSERT INTO maintenance_team (team_name, specialization, contact_unit)
SELECT
    'Team_' || i,
    (ARRAY['Lighting & Electrical', 'Irrigation & Landscaping', 'Waste Management', 'Playground & Safety'])[1 + (i % 4)],
    CASE WHEN i % 2 = 0 THEN 'Yenimahalle Municipality' ELSE 'Çankaya Municipality' END
FROM generate_series(1, 200) AS i;

-- 4. ENVIRONMENTAL_SENSOR (210 Çevresel Sensör - Parkların içinde noktalar)
INSERT INTO environmental_sensor (park_id, sensor_model, status, install_date, geom)
SELECT
    g.park_id,
    (ARRAY['AeroSense-PM25', 'ThermoGrid-Pro', 'EcoNode-V3', 'UrbanAir-X1'])[1 + (i % 4)],
    (ARRAY['Active', 'Active', 'Active', 'Maintenance'])[1 + (i % 4)],
    DATE '2024-01-01' + (floor(random() * 700))::int,
    ST_PointOnSurface(g.geom)
FROM generate_series(1, 210) AS i
JOIN green_space g ON g.park_id = 1 + ((i - 1) % 220);

-- 5. SENSOR_READING (500 Sensör Ölçümü - Zaman serisi)
INSERT INTO sensor_reading (sensor_id, recorded_at, temperature_c, humidity_pct, pm25_ugm3)
SELECT
    1 + ((i - 1) % 210),
    TIMESTAMP '2026-06-01 08:00:00' + (i * INTERVAL '2 hours'),
    round((15 + random() * 24)::numeric, 2)::double precision,
    round((25 + random() * 55)::numeric, 2)::double precision,
    round((5 + random() * 75)::numeric, 2)::double precision
FROM generate_series(1, 500) AS i;

-- 6. CITIZEN_REPORT (250 Vatandaş Bildirimi - KVKK uyumlu anonim hash)
INSERT INTO citizen_report (park_id, team_id, issue_type, status, reported_at, citizen_hash, geom)
SELECT
    g.park_id,
    1 + ((i - 1) % 200),
    (ARRAY['Broken Lighting', 'Irrigation Failure', 'Waste Accumulation', 'Damaged Bench', 'Accessibility Obstacle'])[1 + (i % 5)],
    (ARRAY['Submitted', 'UnderReview', 'Assigned', 'InProgress', 'Resolved', 'Closed'])[1 + (i % 6)],
    TIMESTAMP '2026-09-01 09:00:00' + (i * INTERVAL '6 hours'),
    md5(random()::text || i::text),
    ST_PointOnSurface(g.geom)
FROM generate_series(1, 250) AS i
JOIN green_space g ON g.park_id = 1 + ((i - 1) % 220);
