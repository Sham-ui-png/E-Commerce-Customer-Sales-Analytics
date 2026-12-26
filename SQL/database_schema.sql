
-- =====================================================
-- PROJECT: E-Commerce Customer & Sales Analytics
-- FILE: database_schema.sql
-- DATABASE: ecommerce_analytics
-- TABLE: retail_transactions
-- =====================================================

-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS ecommerce_analytics;

USE ecommerce_analytics;


-- STEP 2: REMOVE OLD TABLE
-- WARNING: This deletes the existing table and its data.

DROP TABLE IF EXISTS retail_transactions;


-- STEP 3: CREATE NEW TABLE

CREATE TABLE retail_transactions (

    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    InvoiceNo VARCHAR(20),

    StockCode VARCHAR(30),

    Description VARCHAR(255),

    Quantity INT,

    InvoiceDate DATETIME,

    UnitPrice DECIMAL(12,2),

    CustomerID BIGINT NULL,

    Country VARCHAR(100),

    Revenue DECIMAL(15,2),

    Is_Cancelled TINYINT(1),

    Year INT,

    Month INT,

    Month_Name VARCHAR(20),

    Quarter VARCHAR(10),

    Day INT,

    Day_Name VARCHAR(20)

);


-- STEP 4: CREATE INDEXES

CREATE INDEX idx_invoice
ON retail_transactions(InvoiceNo);

CREATE INDEX idx_customer
ON retail_transactions(CustomerID);

CREATE INDEX idx_product
ON retail_transactions(StockCode);

CREATE INDEX idx_date
ON retail_transactions(InvoiceDate);

CREATE INDEX idx_country
ON retail_transactions(Country);

CREATE INDEX idx_cancelled
ON retail_transactions(Is_Cancelled);


-- STEP 5: VERIFY TABLE

DESCRIBE retail_transactions;

SHOW TABLES;


-- =====================================================
-- END OF DATABASE SCHEMA
-- =====================================================
