-- 08_gold_stored_procedures.sql
-- Layer: GOLD
-- Purpose: Create refreshable gold reporting tables using stored procedures.

-- ------------------------------------------------------------
-- Query Purpose:
-- Create physical reporting table for overdue invoices.
--
-- Data Source:
-- gold.gold_vw_overdue_invoices
--
-- Target:
-- gold.gold_report_overdue_invoices
--
-- Formula / Logic:
-- WITH NO DATA creates table structure only.
-- Data is inserted later by the stored procedure.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_report_overdue_invoices AS
SELECT * FROM gold.gold_vw_overdue_invoices WITH NO DATA;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create physical reporting table for supplier spend.
--
-- Data Source:
-- gold.gold_vw_supplier_spend
--
-- Target:
-- gold.gold_report_supplier_spend
--
-- Formula / Logic:
-- WITH NO DATA creates table structure only.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_report_supplier_spend AS
SELECT * FROM gold.gold_vw_supplier_spend WITH NO DATA;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create physical reporting table for 3-way match exceptions.
--
-- Data Source:
-- gold.gold_vw_3way_match_exceptions
--
-- Target:
-- gold.gold_report_3way_match_exceptions
--
-- Formula / Logic:
-- WITH NO DATA creates table structure only.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_report_3way_match_exceptions AS
SELECT * FROM gold.gold_vw_3way_match_exceptions WITH NO DATA;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create physical reporting table for accruals by quarter.
--
-- Data Source:
-- gold.gold_vw_accruals_by_quarter
--
-- Target:
-- gold.gold_report_accruals_by_quarter
--
-- Formula / Logic:
-- WITH NO DATA creates table structure only.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_report_accruals_by_quarter AS
SELECT * FROM gold.gold_vw_accruals_by_quarter WITH NO DATA;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create stored procedure to refresh all gold reporting tables.
--
-- Data Source:
-- gold.gold_vw_overdue_invoices, gold.gold_vw_supplier_spend,
-- gold.gold_vw_3way_match_exceptions, gold.gold_vw_accruals_by_quarter
--
-- Target:
-- gold.report_* tables
--
-- Formula / Logic:
-- TRUNCATE removes old report rows.
-- INSERT SELECT reloads fresh data from the views.
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE gold.refresh_reporting_tables()
LANGUAGE plpgsql
AS $$
BEGIN
    TRUNCATE TABLE gold.gold_report_overdue_invoices;
    INSERT INTO gold.gold_report_overdue_invoices SELECT * FROM gold.gold_vw_overdue_invoices;

    TRUNCATE TABLE gold.gold_report_supplier_spend;
    INSERT INTO gold.gold_report_supplier_spend SELECT * FROM gold.gold_vw_supplier_spend;

    TRUNCATE TABLE gold.gold_report_3way_match_exceptions;
    INSERT INTO gold.gold_report_3way_match_exceptions SELECT * FROM gold.gold_vw_3way_match_exceptions;

    TRUNCATE TABLE gold.gold_report_accruals_by_quarter;
    INSERT INTO gold.gold_report_accruals_by_quarter SELECT * FROM gold.gold_vw_accruals_by_quarter;
END;
$$;

-- CALL gold.refresh_reporting_tables();
