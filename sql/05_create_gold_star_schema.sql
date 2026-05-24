-- 05_create_gold_star_schema.sql
-- Layer: GOLD
-- Purpose: Analytics layer using star schema with dimension and fact tables.
-- Primary keys and foreign keys are written inline for readability.

-- ------------------------------------------------------------
-- Query Purpose:
-- Delete existing gold schema before rebuilding analytics tables.
--
-- Data Source:
-- Existing PostgreSQL database metadata.
--
-- Target:
-- gold schema.
--
-- Formula / Logic:
-- CASCADE removes all existing gold tables/views to allow a clean rebuild.
-- ------------------------------------------------------------
DROP SCHEMA IF EXISTS gold CASCADE;
-- ------------------------------------------------------------
-- Query Purpose:
-- Create the gold analytics schema.
--
-- Data Source:
-- No table source; creates database structure.
--
-- Target:
-- gold schema.
--
-- Formula / Logic:
-- Gold stores reporting-ready dimensions, facts and views.
-- ------------------------------------------------------------
CREATE SCHEMA gold;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create date dimension table.
--
-- Data Source:
-- Generated dates using PostgreSQL generate_series in the next INSERT query.
--
-- Target:
-- gold.gold_dim_date
--
-- Formula / Logic:
-- date_key is the primary key.
-- This table supports calendar and financial period reporting.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_dim_date (
    date_key DATE PRIMARY KEY,
    calendar_year INT,
    calendar_month INT,
    calendar_quarter INT,
    year_month TEXT,
    financial_year_sep INT,
    financial_quarter_sep TEXT,
    financial_year_mar INT,
    financial_quarter_mar TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Populate gold.gold_dim_date with daily dates.
--
-- Data Source:
-- generate_series('2023-01-01', '2026-12-31', interval '1 day')
--
-- Target:
-- gold.gold_dim_date
--
-- Formula / Logic:
-- calendar_year/month/quarter use EXTRACT().
-- financial_year_sep treats October as start of year.
-- financial_year_mar treats April as start of year.
-- CASE statements calculate financial quarters.
-- ------------------------------------------------------------
INSERT INTO gold.gold_dim_date
SELECT
    d::date AS date_key,
    EXTRACT(YEAR FROM d)::int AS calendar_year,
    EXTRACT(MONTH FROM d)::int AS calendar_month,
    EXTRACT(QUARTER FROM d)::int AS calendar_quarter,
    TO_CHAR(d, 'YYYY-MM') AS year_month,
    CASE WHEN EXTRACT(MONTH FROM d) >= 10 THEN EXTRACT(YEAR FROM d)::int + 1 ELSE EXTRACT(YEAR FROM d)::int END AS financial_year_sep,
    CASE
        WHEN EXTRACT(MONTH FROM d) IN (10,11,12) THEN 'Q1'
        WHEN EXTRACT(MONTH FROM d) IN (1,2,3) THEN 'Q2'
        WHEN EXTRACT(MONTH FROM d) IN (4,5,6) THEN 'Q3'
        ELSE 'Q4'
    END AS financial_quarter_sep,
    CASE WHEN EXTRACT(MONTH FROM d) >= 4 THEN EXTRACT(YEAR FROM d)::int + 1 ELSE EXTRACT(YEAR FROM d)::int END AS financial_year_mar,
    CASE
        WHEN EXTRACT(MONTH FROM d) IN (4,5,6) THEN 'Q1'
        WHEN EXTRACT(MONTH FROM d) IN (7,8,9) THEN 'Q2'
        WHEN EXTRACT(MONTH FROM d) IN (10,11,12) THEN 'Q3'
        ELSE 'Q4'
    END AS financial_quarter_mar
FROM generate_series('2023-01-01'::date, '2026-12-31'::date, interval '1 day') d;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create subsidiary dimension.
--
-- Data Source:
-- silver.s_subsidiaries in the next INSERT query.
--
-- Target:
-- gold.gold_dim_subsidiary
--
-- Formula / Logic:
-- Stores descriptive subsidiary fields for joining to fact tables.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_dim_subsidiary (
    subsidiary_id INT PRIMARY KEY,
    subsidiary_name TEXT NOT NULL,
    region TEXT,
    currency TEXT,
    year_end_month TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load subsidiary dimension.
--
-- Data Source:
-- silver.s_subsidiaries
--
-- Target:
-- gold.gold_dim_subsidiary
--
-- Formula / Logic:
-- Direct copy because the data is already cleaned in silver.
-- ------------------------------------------------------------
INSERT INTO gold.gold_dim_subsidiary SELECT * FROM silver.s_subsidiaries;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create vendor dimension.
--
-- Data Source:
-- silver.s_vendors in the next INSERT query.
--
-- Target:
-- gold.gold_dim_vendor
--
-- Formula / Logic:
-- Stores vendor attributes used for supplier spend and payment analysis.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_dim_vendor (
    vendor_id INT PRIMARY KEY,
    vendor_code TEXT,
    vendor_name TEXT NOT NULL,
    category TEXT,
    payment_terms_days INT,
    vendor_status TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load vendor dimension.
--
-- Data Source:
-- silver.s_vendors
--
-- Target:
-- gold.gold_dim_vendor
--
-- Formula / Logic:
-- Direct copy because vendor data was cleaned in silver.
-- ------------------------------------------------------------
INSERT INTO gold.gold_dim_vendor SELECT * FROM silver.s_vendors;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create account dimension.
--
-- Data Source:
-- silver.s_accounts in the next INSERT query.
--
-- Target:
-- gold.gold_dim_account
--
-- Formula / Logic:
-- Stores GL account details for line-level reporting.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_dim_account (
    account_id INT PRIMARY KEY,
    account_code TEXT,
    account_name TEXT NOT NULL,
    account_type TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load account dimension.
--
-- Data Source:
-- silver.s_accounts
--
-- Target:
-- gold.gold_dim_account
--
-- Formula / Logic:
-- Direct copy from cleaned silver accounts.
-- ------------------------------------------------------------
INSERT INTO gold.gold_dim_account SELECT * FROM silver.s_accounts;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create project dimension.
--
-- Data Source:
-- silver.s_projects in the next INSERT query.
--
-- Target:
-- gold.gold_dim_project
--
-- Formula / Logic:
-- Stores project/class details for project reporting.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_dim_project (
    project_id INT PRIMARY KEY,
    project_code TEXT,
    project_name TEXT NOT NULL
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load project dimension.
--
-- Data Source:
-- silver.s_projects
--
-- Target:
-- gold.gold_dim_project
--
-- Formula / Logic:
-- Direct copy from cleaned silver projects.
-- ------------------------------------------------------------
INSERT INTO gold.gold_dim_project SELECT * FROM silver.s_projects;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create purchase order fact table.
--
-- Data Source:
-- silver.s_purchase_orders in the next INSERT query.
--
-- Target:
-- gold.gold_fact_purchase_orders
--
-- Formula / Logic:
-- Stores measurable PO values and links to subsidiary, vendor,
-- project and date dimensions using foreign keys.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_fact_purchase_orders (
    po_id INT PRIMARY KEY,
    po_number TEXT,
    subsidiary_id INT NOT NULL REFERENCES gold.gold_dim_subsidiary(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES gold.gold_dim_vendor(vendor_id),
    po_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    status TEXT,
    project_id INT REFERENCES gold.gold_dim_project(project_id),
    po_total NUMERIC(14,2),
    po_year INT,
    po_month INT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load purchase order fact table.
--
-- Data Source:
-- silver.s_purchase_orders
--
-- Target:
-- gold.gold_fact_purchase_orders
--
-- Formula / Logic:
-- Direct load from silver because PO header data is already cleaned.
-- ------------------------------------------------------------
INSERT INTO gold.gold_fact_purchase_orders SELECT * FROM silver.s_purchase_orders;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create invoice fact table.
--
-- Data Source:
-- Calculated from silver.s_invoices and silver.s_payments in the next INSERT query.
--
-- Target:
-- gold.gold_fact_invoices
--
-- Formula / Logic:
-- Stores invoice_total, paid_amount and outstanding_amount.
-- outstanding_amount = invoice_total - paid_amount.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_fact_invoices (
    invoice_id INT PRIMARY KEY,
    invoice_number TEXT,
    subsidiary_id INT NOT NULL REFERENCES gold.gold_dim_subsidiary(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES gold.gold_dim_vendor(vendor_id),
    po_id INT REFERENCES gold.gold_fact_purchase_orders(po_id),
    project_id INT REFERENCES gold.gold_dim_project(project_id),
    invoice_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    due_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    invoice_total NUMERIC(14,2),
    paid_amount NUMERIC(14,2),
    outstanding_amount NUMERIC(14,2),
    calculated_payment_status TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load invoice fact table with payment calculations.
--
-- Data Source:
-- silver.s_invoices and silver.s_payments
--
-- Target:
-- gold.gold_fact_invoices
--
-- Formula / Logic:
-- paid_amount = COALESCE(SUM(payment_amount), 0)
-- outstanding_amount = invoice_total - paid_amount
-- calculated_payment_status =
--   Paid if outstanding_amount <= 0
--   Partially Paid if paid_amount > 0 but not fully paid
--   Unpaid otherwise
-- ------------------------------------------------------------
INSERT INTO gold.gold_fact_invoices
SELECT
    i.invoice_id,
    i.invoice_number,
    i.subsidiary_id,
    i.vendor_id,
    i.po_id,
    i.project_id,
    i.invoice_date,
    i.due_date,
    i.invoice_total,
    COALESCE(SUM(p.payment_amount), 0) AS paid_amount,
    i.invoice_total - COALESCE(SUM(p.payment_amount), 0) AS outstanding_amount,
    CASE
        WHEN i.invoice_total - COALESCE(SUM(p.payment_amount), 0) <= 0 THEN 'Paid'
        WHEN COALESCE(SUM(p.payment_amount), 0) > 0 THEN 'Partially Paid'
        ELSE 'Unpaid'
    END AS calculated_payment_status
FROM silver.s_invoices i
LEFT JOIN silver.s_payments p ON i.invoice_id = p.invoice_id
GROUP BY i.invoice_id;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create payment fact table.
--
-- Data Source:
-- silver.s_payments in the next INSERT query.
--
-- Target:
-- gold.gold_fact_payments
--
-- Formula / Logic:
-- Stores supplier payment transactions for payment reporting.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_fact_payments (
    payment_id INT PRIMARY KEY,
    payment_number TEXT,
    invoice_id INT NOT NULL REFERENCES gold.gold_fact_invoices(invoice_id),
    subsidiary_id INT NOT NULL REFERENCES gold.gold_dim_subsidiary(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES gold.gold_dim_vendor(vendor_id),
    payment_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    payment_amount NUMERIC(14,2),
    payment_method TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load payment fact table.
--
-- Data Source:
-- silver.s_payments
--
-- Target:
-- gold.gold_fact_payments
--
-- Formula / Logic:
-- Direct copy from cleaned silver payments.
-- ------------------------------------------------------------
INSERT INTO gold.gold_fact_payments SELECT * FROM silver.s_payments;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create 3-way match fact table.
--
-- Data Source:
-- Calculated from silver.s_purchase_orders, silver.s_goods_receipts and silver.s_invoices.
--
-- Target:
-- gold.gold_fact_3way_match
--
-- Formula / Logic:
-- Compares PO total, received total and invoice total.
-- Used to identify Matched, Missing Invoice, Missing GRN or Exception.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_fact_3way_match (
    po_id INT PRIMARY KEY,
    po_number TEXT,
    subsidiary_id INT NOT NULL REFERENCES gold.gold_dim_subsidiary(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES gold.gold_dim_vendor(vendor_id),
    project_id INT REFERENCES gold.gold_dim_project(project_id),
    po_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    po_total NUMERIC(14,2),
    received_total NUMERIC(14,2),
    invoice_total NUMERIC(14,2),
    po_invoice_variance NUMERIC(14,2),
    grn_invoice_variance NUMERIC(14,2),
    match_status TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load 3-way match fact table.
--
-- Data Source:
-- silver.s_purchase_orders, silver.s_goods_receipts, silver.s_invoices
--
-- Target:
-- gold.gold_fact_3way_match
--
-- Formula / Logic:
-- 3-way match should only compare transactions where all 3 documents exist:
-- 1. Purchase Order
-- 2. Goods Receipt
-- 3. Supplier Invoice
--
-- Therefore this query uses INNER JOIN instead of LEFT JOIN.
-- This avoids creating unnecessary exceptions for open POs or uninvoiced POs.
--
-- po_invoice_variance = po_total - invoice_total
-- grn_invoice_variance = received_total - invoice_total
--
-- match_status:
-- Matched = PO, GRN and Invoice are within £10 tolerance.
-- Variance Exception = PO, GRN and Invoice exist but values are outside tolerance.
-- ------------------------------------------------------------
INSERT INTO gold.gold_fact_3way_match
SELECT
    po.po_id,
    po.po_number,
    po.subsidiary_id,
    po.vendor_id,
    po.project_id,
    po.po_date,
    po.po_total,
    grn.received_total AS received_total,
    inv.invoice_total AS invoice_total,
    ROUND(po.po_total - inv.invoice_total, 2) AS po_invoice_variance,
    ROUND(grn.received_total - inv.invoice_total, 2) AS grn_invoice_variance,
    CASE
        WHEN ABS(po.po_total - grn.received_total) <= 10
         AND ABS(grn.received_total - inv.invoice_total) <= 10
        THEN 'Matched'
        ELSE 'Variance Exception'
    END AS match_status
FROM silver.s_purchase_orders po
JOIN silver.s_goods_receipts grn ON po.po_id = grn.po_id
JOIN silver.s_invoices inv ON po.po_id = inv.po_id;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create accrual fact table.
--
-- Data Source:
-- Calculated from silver.s_purchase_orders, silver.s_goods_receipts and silver.s_invoices.
--
-- Target:
-- gold.gold_fact_accruals
--
-- Formula / Logic:
-- Accruals represent received goods/services not yet invoiced.
-- accrual_amount = received_amount - invoiced_amount.
-- ------------------------------------------------------------
CREATE TABLE gold.gold_fact_accruals (
    accrual_id BIGSERIAL PRIMARY KEY,
    po_id INT NOT NULL REFERENCES gold.gold_fact_purchase_orders(po_id),
    subsidiary_id INT NOT NULL REFERENCES gold.gold_dim_subsidiary(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES gold.gold_dim_vendor(vendor_id),
    project_id INT REFERENCES gold.gold_dim_project(project_id),
    po_date DATE NOT NULL,
    receipt_date DATE NOT NULL REFERENCES gold.gold_dim_date(date_key),
    received_amount NUMERIC(14,2),
    invoiced_amount NUMERIC(14,2),
    accrual_amount NUMERIC(14,2)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load accrual fact table.
--
-- Data Source:
-- silver.s_purchase_orders, silver.s_goods_receipts, silver.s_invoices
--
-- Target:
-- gold.gold_fact_accruals
--
-- Formula / Logic:
-- received_amount = COALESCE(received_total, po_total)
-- invoiced_amount = COALESCE(invoice_total, 0)
-- accrual_amount = received_amount - invoiced_amount
-- Only positive accruals are included.
-- ------------------------------------------------------------
INSERT INTO gold.gold_fact_accruals (
    po_id, subsidiary_id, vendor_id, project_id, po_date, receipt_date,
    received_amount, invoiced_amount, accrual_amount
)
SELECT
    po.po_id,
    po.subsidiary_id,
    po.vendor_id,
    po.project_id,
    po.po_date,
    grn.receipt_date,
    COALESCE(grn.received_total, po.po_total),
    COALESCE(inv.invoice_total, 0),
    ROUND(COALESCE(grn.received_total, po.po_total) - COALESCE(inv.invoice_total, 0), 2)
FROM silver.s_purchase_orders po
JOIN silver.s_goods_receipts grn ON po.po_id = grn.po_id
LEFT JOIN silver.s_invoices inv ON po.po_id = inv.po_id
WHERE ROUND(COALESCE(grn.received_total, po.po_total) - COALESCE(inv.invoice_total, 0), 2) > 0;
