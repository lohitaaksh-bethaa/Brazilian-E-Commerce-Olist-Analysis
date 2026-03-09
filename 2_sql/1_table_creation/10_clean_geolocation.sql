/*CREATE TABLE geolocation_clean AS
SELECT
geolocation_zip_code_prefix,
AVG(geolocation_lat) AS lat,
AVG(geolocation_lng) AS lng
FROM geolocation
GROUP BY geolocation_zip_code_prefix;*/

SELECT * FROM geolocation_clean
LIMIT 10;