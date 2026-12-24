SELECT
    n.name AS neighborhood_name,
    n.district,
    n.population,
    ROUND(SUM(ST_Area(g.geom))::numeric, 2) AS total_green_area_sqm,
    ROUND((SUM(ST_Area(g.geom)) / NULLIF(n.population, 0))::numeric, 2) AS sqm_per_capita,
    ROUND(((SUM(ST_Area(g.geom)) / ST_Area(n.geom)) * 100)::numeric, 2) AS green_share_pct
FROM neighborhood n
LEFT JOIN green_space g ON ST_Intersects(n.geom, g.geom)
GROUP BY n.neighborhood_id, n.name, n.district, n.population, n.geom
ORDER BY sqm_per_capita ASC NULLS FIRST
LIMIT 10;


SELECT
    n.name AS neighborhood_name,
    n.district,
    COUNT(g.park_id) AS accessible_parks_within_300m
FROM neighborhood n
LEFT JOIN green_space g
    ON ST_DWithin(ST_Centroid(n.geom), g.geom, 300)
    AND g.wheelchair_access = TRUE
    AND g.has_lighting = TRUE
GROUP BY n.neighborhood_id, n.name, n.district
ORDER BY accessible_parks_within_300m DESC
LIMIT 10;


SELECT
    g.name AS park_name,
    n.district,
    s.sensor_model,
    COUNT(r.reading_id) AS anomaly_count,
    ROUND(AVG(r.temperature_c)::numeric, 2) AS avg_temp_c,
    ROUND(MAX(r.pm25_ugm3)::numeric, 2) AS max_pm25
FROM green_space g
JOIN neighborhood n ON g.neighborhood_id = n.neighborhood_id
JOIN environmental_sensor s ON g.park_id = s.park_id
JOIN sensor_reading r ON s.sensor_id = r.sensor_id
WHERE r.temperature_c > 35 OR r.pm25_ugm3 > 50
GROUP BY g.name, n.district, s.sensor_model
ORDER BY max_pm25 DESC
LIMIT 10;


SELECT
    m.contact_unit,
    m.specialization,
    c.issue_type,
    COUNT(c.report_id) AS open_reports
FROM citizen_report c
JOIN green_space g ON ST_Within(c.geom, g.geom)
JOIN maintenance_team m ON c.team_id = m.team_id
WHERE c.status NOT IN ('Resolved', 'Closed')
GROUP BY m.contact_unit, m.specialization, c.issue_type
ORDER BY open_reports DESC
LIMIT 10;


SELECT 'neighborhood' AS table_name, COUNT(*) AS total_rows,
       COUNT(*) FILTER (WHERE NOT ST_IsValid(geom)) AS invalid_geoms,
       MIN(ST_SRID(geom)) AS srid
FROM neighborhood
UNION ALL
SELECT 'green_space', COUNT(*), COUNT(*) FILTER (WHERE NOT ST_IsValid(geom)), MIN(ST_SRID(geom))
FROM green_space
UNION ALL
SELECT 'environmental_sensor', COUNT(*), COUNT(*) FILTER (WHERE NOT ST_IsValid(geom)), MIN(ST_SRID(geom))
FROM environmental_sensor
UNION ALL
SELECT 'citizen_report', COUNT(*), COUNT(*) FILTER (WHERE NOT ST_IsValid(geom)), MIN(ST_SRID(geom))
FROM citizen_report;
