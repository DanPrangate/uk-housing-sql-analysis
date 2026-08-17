CREATE TABLE price_paid (
    transaction_id      VARCHAR(50) PRIMARY KEY,
    price                INT,
    date_of_transfer     DATETIME,
    postcode              VARCHAR(10),
    property_type         CHAR(1),
    old_new               CHAR(1),
    duration              CHAR(1),
    paon                  VARCHAR(100),
    saon                  VARCHAR(100),
    street                VARCHAR(100),
    locality              VARCHAR(100),
    town_city             VARCHAR(100),
    district               VARCHAR(100),
    county                 VARCHAR(100),
    ppd_category_type      CHAR(1),
    record_status          CHAR(1)
);

SELECT COUNT(*) FROM price_paid;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pp-2023-clean.csv'
INTO TABLE price_paid
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(transaction_id, price, @date_col, postcode, property_type, old_new, duration,
 paon, saon, street, locality, town_city, district, county, ppd_category_type, record_status)
SET date_of_transfer = STR_TO_DATE(@date_col, '%c/%e/%Y %H:%i');

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pp-2024-clean.csv'
INTO TABLE price_paid
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(transaction_id, price, @date_col, postcode, property_type, old_new, duration,
 paon, saon, street, locality, town_city, district, county, ppd_category_type, record_status)
SET date_of_transfer = STR_TO_DATE(@date_col, '%c/%e/%Y %H:%i');

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pp-2025-clean.csv'
INTO TABLE price_paid
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(transaction_id, price, @date_col, postcode, property_type, old_new, duration,
 paon, saon, street, locality, town_city, district, county, ppd_category_type, record_status)
SET date_of_transfer = STR_TO_DATE(@date_col, '%c/%e/%Y %H:%i');

SELECT YEAR(date_of_transfer) AS yr, COUNT(*) AS total_sales
FROM price_paid
GROUP BY yr
ORDER BY yr;

SELECT 
    county,
    YEAR(date_of_transfer) AS yr,
    COUNT(*) AS total_sales,
    ROUND(AVG(price), 0) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM price_paid
WHERE price BETWEEN 10000 AND 5000000
GROUP BY county, yr
ORDER BY county, yr;

-- Observation worth noting for your project write-up:
-- Greater London's avg_price actually dipped slightly from £666,084 (2023) → £660,890 (2024) → £647,022 (2025)
-- a real trend worth highlighting on your dashboard.
-- Meanwhile Greater Manchester rose slightly (£258,031 → £269,829). That kind of "London cooling while regional cities grow

WITH yearly_avg AS (
    SELECT 
        county,
        YEAR(date_of_transfer) AS yr,
        ROUND(AVG(price), 0) AS avg_price
    FROM price_paid
    WHERE price BETWEEN 10000 AND 5000000
    GROUP BY county, yr
)
SELECT 
    county,
    yr,
    avg_price,
    LAG(avg_price) OVER (PARTITION BY county ORDER BY yr) AS prev_year_price,
    ROUND(
        (avg_price - LAG(avg_price) OVER (PARTITION BY county ORDER BY yr)) 
        / LAG(avg_price) OVER (PARTITION BY county ORDER BY yr) * 100, 
    2) AS yoy_pct_change
FROM yearly_avg
ORDER BY county, yr;

SELECT 
    county,
    CASE property_type
        WHEN 'D' THEN 'Detached'
        WHEN 'S' THEN 'Semi-Detached'
        WHEN 'T' THEN 'Terraced'
        WHEN 'F' THEN 'Flat/Maisonette'
        WHEN 'O' THEN 'Other'
    END AS property_type_label,
    COUNT(*) AS total_sales,
    ROUND(AVG(price), 0) AS avg_price
FROM price_paid
WHERE price BETWEEN 10000 AND 5000000
GROUP BY county, property_type
ORDER BY county, avg_price DESC;

WITH district_yearly AS (
    SELECT 
        district,
        county,
        YEAR(date_of_transfer) AS yr,
        COUNT(*) AS sales_count,
        ROUND(AVG(price), 0) AS avg_price
    FROM price_paid
    WHERE price BETWEEN 10000 AND 5000000
    GROUP BY district, county, yr
),
district_change AS (
    SELECT 
        district,
        county,
        MAX(CASE WHEN yr = 2023 THEN avg_price END) AS price_2023,
        MAX(CASE WHEN yr = 2025 THEN avg_price END) AS price_2025,
        MIN(sales_count) AS min_yearly_sales
    FROM district_yearly
    GROUP BY district, county
)
SELECT 
    district,
    county,
    price_2023,
    price_2025,
    ROUND((price_2025 - price_2023) / price_2023 * 100, 2) AS pct_change_2023_to_2025
FROM district_change
WHERE price_2023 IS NOT NULL 
  AND price_2025 IS NOT NULL
  AND min_yearly_sales >= 50
ORDER BY pct_change_2023_to_2025 DESC;

SELECT 
    county,
    CASE old_new
        WHEN 'Y' THEN 'New Build'
        WHEN 'N' THEN 'Established'
    END AS build_status,
    COUNT(*) AS total_sales,
    ROUND(AVG(price), 0) AS avg_price
FROM price_paid
WHERE price BETWEEN 10000 AND 5000000
GROUP BY county, old_new
ORDER BY county, build_status;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM price_paid WHERE county NOT IN ('GREATER LONDON', 'GREATER MANCHESTER', 'WEST MIDLANDS', 'WEST YORKSHIRE');
SELECT county, COUNT(*) FROM price_paid GROUP BY county;
-- END -- 
