
-- =====================================================
-- PROJECT: E-Commerce Customer & Sales Analytics
-- FILE: data_insertion.sql
-- DATABASE: ecommerce_analytics
-- TABLE: retail_transactions
-- =====================================================

USE ecommerce_analytics;

-- 1. Check table structure
DESCRIBE retail_transactions;

-- 2. Check local infile setting
SHOW SESSION VARIABLES LIKE 'local_infile';

-- 3. Import CSV data
-- NOTE: Run this LOAD DATA statement only once.
-- Your 39,996 records are already imported.

LOAD DATA LOCAL INFILE
'E:/E-Commerce Customer & Sales Analytics/Dataset/cleaned_data/cleaned_ecommerce_retail_records.csv'

INTO TABLE retail_transactions

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    @InvoiceNo,
    @StockCode,
    @Description,
    @Quantity,
    @InvoiceDate,
    @UnitPrice,
    @CustomerID,
    @Country,
    @Revenue,
    @Is_Cancelled,
    @Year,
    @Month,
    @Month_Name,
    @Quarter,
    @Day,
    @Day_Name
)

SET
    InvoiceNo = NULLIF(TRIM(@InvoiceNo), ''),
    StockCode = NULLIF(TRIM(@StockCode), ''),
    Description = NULLIF(TRIM(@Description), ''),
    Quantity = CAST(NULLIF(TRIM(@Quantity), '') AS SIGNED),

    InvoiceDate = COALESCE(
        STR_TO_DATE(TRIM(@InvoiceDate), '%Y-%m-%d %H:%i:%s'),
        STR_TO_DATE(TRIM(@InvoiceDate), '%m/%d/%Y %H:%i'),
        STR_TO_DATE(TRIM(@InvoiceDate), '%Y-%m-%d %H:%i'),
        STR_TO_DATE(TRIM(@InvoiceDate), '%Y-%m-%d')
    ),

    UnitPrice = CAST(NULLIF(TRIM(@UnitPrice), '') AS DECIMAL(12,2)),
    CustomerID = CAST(NULLIF(TRIM(@CustomerID), '') AS UNSIGNED),
    Country = NULLIF(TRIM(@Country), ''),
    Revenue = CAST(NULLIF(TRIM(@Revenue), '') AS DECIMAL(15,2)),

    Is_Cancelled = CASE
        WHEN LOWER(TRIM(@Is_Cancelled)) IN ('1', 'true', 'yes', 'y') THEN 1
        WHEN LOWER(TRIM(@Is_Cancelled)) IN ('0', 'false', 'no', 'n') THEN 0
        ELSE NULL
    END,

    Year = CAST(NULLIF(TRIM(@Year), '') AS UNSIGNED),
    Month = CAST(NULLIF(TRIM(@Month), '') AS UNSIGNED),
    Month_Name = NULLIF(TRIM(@Month_Name), ''),
    Quarter = NULLIF(TRIM(@Quarter), ''),
    Day = CAST(NULLIF(TRIM(@Day), '') AS UNSIGNED),
    Day_Name = NULLIF(TRIM(@Day_Name), '');

-- 4. Check total imported records
SELECT COUNT(*) AS total_records
FROM retail_transactions;

-- 5. Display first 10 records
SELECT *
FROM retail_transactions
LIMIT 10;

-- 6. Check unique customers
SELECT COUNT(DISTINCT CustomerID) AS total_customers
FROM retail_transactions
WHERE CustomerID IS NOT NULL;

-- 7. Check missing values
SELECT
    SUM(InvoiceNo IS NULL) AS missing_invoices,
    SUM(StockCode IS NULL) AS missing_stock_codes,
    SUM(CustomerID IS NULL) AS missing_customers,
    SUM(InvoiceDate IS NULL) AS missing_dates
FROM retail_transactions;

-- 8. Check revenue
SELECT
    SUM(Revenue) AS total_revenue,
    AVG(Revenue) AS average_revenue,
    MIN(Revenue) AS minimum_revenue,
    MAX(Revenue) AS maximum_revenue
FROM retail_transactions;

-- =====================================================
-- END OF DATA INSERTION
-- =====================================================
