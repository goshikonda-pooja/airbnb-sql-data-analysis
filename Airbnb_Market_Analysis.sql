/*
=========================================================
PROJECT: New York Airbnb Market Analysis
DATABASE: airbnb_nyc_2019
TOOL: PostgreSQL + pgAdmin 4
DATASET: AB_NYC_2019.csv

OBJECTIVE:
To clean, validate and analyze Airbnb listing data
to identify pricing patterns, room type distribution,
neighbourhood trends and host listing activity.

=========================================================
*/


-- =====================================================
-- SECTION 01: DATABASE INFORMATION
-- =====================================================

SELECT
    current_database() AS database_name;


-- =====================================================
-- SECTION 02: RAW DATA SUMMARY
-- =====================================================

SELECT
    COUNT(*) AS total_raw_records
FROM airbnb_listings_raw;


-- =====================================================
-- SECTION 03: DATA EXPLORATION
-- =====================================================

SELECT *
FROM airbnb_listings_raw
LIMIT 10;

SELECT
    neighbourhood_group,
    COUNT(*) AS total_listings
FROM airbnb_listings_raw
GROUP BY neighbourhood_group
ORDER BY total_listings DESC;


SELECT
    room_type,
    COUNT(*) AS total_listings
FROM airbnb_listings_raw
GROUP BY room_type
ORDER BY total_listings DESC;


-- =====================================================
-- SECTION 04: DATA QUALITY CHECKS
-- =====================================================

SELECT
    COUNT(*) FILTER (WHERE name IS NULL) AS missing_names,
    COUNT(*) FILTER (WHERE host_name IS NULL) AS missing_host_names,
    COUNT(*) FILTER (WHERE last_review IS NULL) AS missing_last_reviews,
    COUNT(*) FILTER (WHERE reviews_per_month IS NULL) AS missing_review_rates
FROM airbnb_listings_raw;


SELECT
    COUNT(*) AS duplicate_listing_ids
FROM (
    SELECT id
    FROM airbnb_listings_raw
    GROUP BY id
    HAVING COUNT(*) > 1
) AS duplicates;


SELECT
    COUNT(*) AS zero_price_records
FROM airbnb_listings_raw
WHERE price = 0;


SELECT
    COUNT(*) AS negative_price_records
FROM airbnb_listings_raw
WHERE price < 0;


-- =====================================================
-- SECTION 05: CLEANED DATA SUMMARY
-- =====================================================

SELECT
    COUNT(*) AS total_clean_records
FROM airbnb_listings_clean;


SELECT
    COUNT(DISTINCT listing_id) AS unique_listings
FROM airbnb_listings_clean;


SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price
FROM airbnb_listings_clean;


-- =====================================================
-- SECTION 06: BUSINESS ANALYSIS
-- =====================================================

-- Business Question 1:
-- What is the overall Airbnb listing performance?

SELECT
    COUNT(*) AS total_listings,
    COUNT(DISTINCT host_id) AS total_hosts,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    ROUND(AVG(availability_365)::NUMERIC, 2) AS average_availability,
    SUM(number_of_reviews) AS total_reviews
FROM airbnb_listings_clean;


-- Business Question 2:
-- Which borough has the highest number of listings?

SELECT
    borough,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY borough
ORDER BY total_listings DESC;


-- Business Question 3:
-- Which room type is most popular?

SELECT
    room_type,
    COUNT(*) AS total_listings,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS listing_percentage
FROM airbnb_listings_clean
GROUP BY room_type
ORDER BY total_listings DESC;


-- Business Question 4:
-- What is the average price by borough and room type?

SELECT
    borough,
    room_type,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price
FROM airbnb_listings_clean
GROUP BY borough, room_type
ORDER BY borough, average_price DESC;


-- Business Question 5:
-- Which neighbourhoods have the highest listing counts?

SELECT
    neighbourhood,
    borough,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY neighbourhood, borough
ORDER BY total_listings DESC
LIMIT 10;


-- Business Question 6:
-- Which hosts have the most listings?

SELECT
    host_id,
    host_name,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY host_id, host_name
ORDER BY total_listings DESC
LIMIT 10;


-- Business Question 7:
-- How are listings distributed by price category?

SELECT
    CASE
        WHEN price < 100 THEN 'Budget'
        WHEN price < 200 THEN 'Mid-Range'
        WHEN price < 500 THEN 'Premium'
        ELSE 'Luxury'
    END AS price_category,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY price_category
ORDER BY total_listings DESC;


-- Business Question 8:
-- How are listings distributed by availability?

SELECT
    CASE
        WHEN availability_365 = 0 THEN 'Not Available'
        WHEN availability_365 <= 90 THEN 'Low Availability'
        WHEN availability_365 <= 180 THEN 'Medium Availability'
        ELSE 'High Availability'
    END AS availability_category,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY availability_category
ORDER BY total_listings DESC;


-- Business Question 9:
-- Which borough receives the highest number of reviews?

SELECT
    borough,
    SUM(number_of_reviews) AS total_reviews
FROM airbnb_listings_clean
GROUP BY borough
ORDER BY total_reviews DESC;


-- Business Question 10:
-- How many listings fall into each minimum-night category?

SELECT
    CASE
        WHEN minimum_nights <= 3 THEN '1-3 Nights'
        WHEN minimum_nights <= 7 THEN '4-7 Nights'
        WHEN minimum_nights <= 30 THEN '8-30 Nights'
        ELSE 'Above 30 Nights'
    END AS minimum_night_category,
    COUNT(*) AS total_listings
FROM airbnb_listings_clean
GROUP BY minimum_night_category
ORDER BY total_listings DESC;


-- =====================================================
-- SECTION 07: ADVANCED SQL ANALYSIS
-- =====================================================

-- CTE: Borough-level pricing analysis

WITH borough_analysis AS (
    SELECT
        borough,
        COUNT(*) AS total_listings,
        ROUND(AVG(price)::NUMERIC, 2) AS average_price
    FROM airbnb_listings_clean
    GROUP BY borough
)
SELECT *
FROM borough_analysis
ORDER BY average_price DESC;


-- CTE: Neighbourhood pricing analysis

WITH neighbourhood_analysis AS (
    SELECT
        neighbourhood,
        borough,
        COUNT(*) AS total_listings,
        ROUND(AVG(price)::NUMERIC, 2) AS average_price
    FROM airbnb_listings_clean
    GROUP BY neighbourhood, borough
)
SELECT *
FROM neighbourhood_analysis
WHERE total_listings >= 50
ORDER BY average_price DESC;


-- Window Function: Rank boroughs by average price

SELECT
    borough,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    DENSE_RANK() OVER (
        ORDER BY AVG(price) DESC
    ) AS price_rank
FROM airbnb_listings_clean
GROUP BY borough;


-- Window Function: Rank hosts by listing count

SELECT
    host_id,
    host_name,
    COUNT(*) AS total_listings,
    DENSE_RANK() OVER (
        ORDER BY COUNT(*) DESC
    ) AS host_rank
FROM airbnb_listings_clean
GROUP BY host_id, host_name;


-- =====================================================
-- SECTION 08: CREATE ANALYSIS VIEWS
-- =====================================================

CREATE OR REPLACE VIEW vw_borough_summary AS
SELECT
    borough,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    SUM(number_of_reviews) AS total_reviews,
    ROUND(AVG(availability_365)::NUMERIC, 2) AS average_availability
FROM airbnb_listings_clean
GROUP BY borough;


CREATE OR REPLACE VIEW vw_room_type_summary AS
SELECT
    room_type,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    ROUND(AVG(number_of_reviews)::NUMERIC, 2) AS average_reviews
FROM airbnb_listings_clean
GROUP BY room_type;


-- =====================================================
-- SECTION 09: FINAL VERIFICATION
-- =====================================================

SELECT *
FROM vw_borough_summary
ORDER BY total_listings DESC;


SELECT *
FROM vw_room_type_summary
ORDER BY total_listings DESC;


-- =====================================================
-- END OF PROJECT SQL SCRIPT
-- =====================================================
CREATE OR REPLACE VIEW vw_borough_summary AS
SELECT
    borough,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    SUM(number_of_reviews) AS total_reviews,
    ROUND(AVG(availability_365)::NUMERIC, 2) AS average_availability
FROM airbnb_listings_clean
GROUP BY borough;


CREATE OR REPLACE VIEW vw_room_type_summary AS
SELECT
    room_type,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    ROUND(AVG(number_of_reviews)::NUMERIC, 2) AS average_reviews
FROM airbnb_listings_clean
GROUP BY room_type;
ALTER VIEW vw_room_type_summary
RENAME COLUMN average_availability TO average_reviews;
CREATE OR REPLACE VIEW vw_room_type_summary AS
SELECT
    room_type,
    COUNT(*) AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2) AS average_price,
    ROUND(AVG(number_of_reviews)::NUMERIC, 2) AS average_reviews
FROM airbnb_listings_clean
GROUP BY room_type;
SELECT *
FROM vw_borough_summary
ORDER BY total_listings DESC;
SELECT *
FROM vw_room_type_summary
ORDER BY total_listings DESC;