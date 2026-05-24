-- ============================================================
-- Script 02: Load CSV Data to Bronze
-- Layer: BRONZE
-- ============================================================
-- Replace '/your/local/path/data/' with your actual local folder path.

-- ------------------------------------------------------------
-- Query Purpose:
-- Load subsidiary CSV data into the bronze layer.
--
-- Data Source:
-- /data/subsidiaries.csv
--
-- Target:
-- bronze.b_subsidiaries
--
-- Formula / Logic:
-- COPY imports CSV rows directly.
-- HEADER true tells PostgreSQL to skip the first row because it contains column names.
-- ------------------------------------------------------------
COPY bronze.b_subsidiaries
FROM '/your/local/path/data/subsidiaries.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load vendor CSV data into the bronze layer.
--
-- Data Source:
-- /data/vendors.csv
--
-- Target:
-- bronze.b_vendors
--
-- Formula / Logic:
-- Data is loaded as-is without cleaning.
-- Cleaning happens later in the silver layer.
-- ------------------------------------------------------------
COPY bronze.b_vendors
FROM '/your/local/path/data/vendors.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load account CSV data into the bronze layer.
--
-- Data Source:
-- /data/accounts.csv
--
-- Target:
-- bronze.b_accounts
--
-- Formula / Logic:
-- Imports chart of accounts used for AP line coding.
-- ------------------------------------------------------------
COPY bronze.b_accounts
FROM '/your/local/path/data/accounts.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load project CSV data into the bronze layer.
--
-- Data Source:
-- /data/projects.csv
--
-- Target:
-- bronze.b_projects
--
-- Formula / Logic:
-- Imports project/class data for project-level AP reporting.
-- ------------------------------------------------------------
COPY bronze.b_projects
FROM '/your/local/path/data/projects.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load purchase order header CSV data into bronze.
--
-- Data Source:
-- /data/purchase_orders.csv
--
-- Target:
-- bronze.b_purchase_orders
--
-- Formula / Logic:
-- Imports PO header rows before validation.
-- ------------------------------------------------------------
COPY bronze.b_purchase_orders
FROM '/your/local/path/data/purchase_orders.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load purchase order line CSV data into bronze.
--
-- Data Source:
-- /data/po_lines.csv
--
-- Target:
-- bronze.b_po_lines
--
-- Formula / Logic:
-- Imports PO line detail before validation.
-- ------------------------------------------------------------
COPY bronze.b_po_lines
FROM '/your/local/path/data/po_lines.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load goods receipt CSV data into bronze.
--
-- Data Source:
-- /data/goods_receipts.csv
--
-- Target:
-- bronze.b_goods_receipts
--
-- Formula / Logic:
-- Imports GRN data for later 3-way match and accrual logic.
-- ------------------------------------------------------------
COPY bronze.b_goods_receipts
FROM '/your/local/path/data/goods_receipts.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load invoice header CSV data into bronze.
--
-- Data Source:
-- /data/invoices.csv
--
-- Target:
-- bronze.b_invoices
--
-- Formula / Logic:
-- Imports supplier invoice headers before validation.
-- ------------------------------------------------------------
COPY bronze.b_invoices
FROM '/your/local/path/data/invoices.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load invoice line CSV data into bronze.
--
-- Data Source:
-- /data/invoice_lines.csv
--
-- Target:
-- bronze.b_invoice_lines
--
-- Formula / Logic:
-- Imports invoice line detail before validation.
-- ------------------------------------------------------------
COPY bronze.b_invoice_lines
FROM '/your/local/path/data/invoice_lines.csv'
WITH (FORMAT csv, HEADER true);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load payment CSV data into bronze.
--
-- Data Source:
-- /data/payments.csv
--
-- Target:
-- bronze.b_payments
--
-- Formula / Logic:
-- Imports payment data used later to calculate paid and outstanding amounts.
-- ------------------------------------------------------------
COPY bronze.b_payments
FROM '/your/local/path/data/payments.csv'
WITH (FORMAT csv, HEADER true);
