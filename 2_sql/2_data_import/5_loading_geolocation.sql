/*LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;*/

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
@zip,
@lat,
@lng,
@city,
@state
)
SET
geolocation_zip_code_prefix = TRIM(@zip),
geolocation_lat = TRIM(@lat),
geolocation_lng = TRIM(@lng),
geolocation_city = TRIM(@city),
geolocation_state = TRIM(@state);