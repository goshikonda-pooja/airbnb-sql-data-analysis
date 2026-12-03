[readme.md.txt](https://github.com/user-attachments/files/35794964/readme.md.txt)
# airbnb-sql-data-analysis
End-to-end NYC Airbnb data analysis using PostgreSQL, including data cleaning, SQL queries, views, and business insights.
# New York Airbnb Market Analysis Using PostgreSQL

## Project Overview

This project analyzes New York City Airbnb listing data using PostgreSQL. The objective is to understand listing distribution, pricing patterns, room types, neighbourhood trends, host activity, reviews and availability.

## Dataset

- Dataset: AB_NYC_2019.csv
- Source: Kaggle – New York City Airbnb Open Data
- Original records: 48,895
- Expected cleaned records: 48,884

## Tools Used

- PostgreSQL
- pgAdmin 4
- SQL

## Data Cleaning

The project includes:

- Missing value analysis.
- Duplicate listing ID validation.
- Zero and negative price checks.
- Text cleaning.
- Date conversion.
- Creation of a cleaned analysis table.
- Validation of cleaned records.

Listings with zero prices were excluded from the cleaned analysis table.

## SQL Skills

- SELECT, WHERE, ORDER BY
- GROUP BY
- Aggregate functions
- CASE statements
- Subqueries
- Common Table Expressions (CTEs)
- Window functions
- DENSE_RANK()
- Views
- Data validation

## Business Questions

1. Which borough has the most Airbnb listings?
2. Which room type is most popular?
3. How do prices differ across boroughs?
4. Which neighbourhoods have the most listings?
5. Which hosts manage the most listings?
6. How are listings distributed across price categories?
7. How does availability vary?
8. Which borough has the highest number of reviews?

## Database Objects

Tables:
- airbnb_listings_raw
- airbnb_listings_clean

Views:
- vw_borough_summary
- vw_room_type_summary

## Deliverables

- SQL analysis script.
- PostgreSQL database backup.
- SQL database export.
- Project screenshots.
- Project documentation.

## Dataset Limitation

This dataset contains listing information. It does not contain actual booking transactions or confirmed rental revenue. Therefore, this project focuses on listing prices, reviews, availability and market distribution rather than actual revenue or occupancy.

## Findings and Recommendations

Findings and recommendations will be added after reviewing the actual SQL query results.

## Dataset Attribution

New York City Airbnb Open Data, AB_NYC_2019, sourced from Kaggle. Please refer to the original dataset page for licensing and attribution requirements.
