-- ============================================================
-- AP360 Bronze/Silver/Gold SQL Warehouse
-- Script 01: Create Bronze Tables
-- Layer: BRONZE
-- ============================================================

-- ------------------------------------------------------------
-- Query Purpose:
-- Delete the bronze schema if it already exists.
--
-- Data Source:
-- Existing PostgreSQL database metadata.
--
-- Target:
-- bronze schema.
--
-- Formula / Logic:
-- IF EXISTS avoids an error if the schema does not exist.
-- CASCADE removes all tables inside bronze as well.
-- ------------------------------------------------------------
DROP SCHEMA IF EXISTS bronze CASCADE;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create a new empty bronze schema.
--
-- Data Source:
-- No table source; this creates a schema structure.
--
-- Target:
-- bronze schema.
--
-- Formula / Logic:
-- Bronze is the raw/source landing layer for CSV imports.
-- ------------------------------------------------------------
CREATE SCHEMA bronze;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze subsidiaries table.
--
-- Data Source:
-- data/subsidiaries.csv
--
-- Target:
-- bronze.b_subsidiaries
--
-- Formula / Logic:
-- No transformations are applied in bronze.
-- The table structure matches the CSV columns.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_subsidiaries (
    subsidiary_id INT,
    subsidiary_name TEXT,
    region TEXT,
    currency TEXT,
    year_end_month TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze vendors table.
--
-- Data Source:
-- data/vendors.csv
--
-- Target:
-- bronze.b_vendors
--
-- Formula / Logic:
-- No primary key is added in bronze because this layer stores
-- source data exactly as received.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_vendors (
    vendor_id INT,
    vendor_code TEXT,
    vendor_name TEXT,
    category TEXT,
    payment_terms_days INT,
    vendor_status TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze accounts table.
--
-- Data Source:
-- data/accounts.csv
--
-- Target:
-- bronze.b_accounts
--
-- Formula / Logic:
-- Stores chart of accounts data used later for PO and invoice lines.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_accounts (
    account_id INT,
    account_code TEXT,
    account_name TEXT,
    account_type TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze projects table.
--
-- Data Source:
-- data/projects.csv
--
-- Target:
-- bronze.b_projects
--
-- Formula / Logic:
-- Stores project/class data used later for project-level reporting.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_projects (
    project_id INT,
    project_code TEXT,
    project_name TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze purchase order header table.
--
-- Data Source:
-- data/purchase_orders.csv
--
-- Target:
-- bronze.b_purchase_orders
--
-- Formula / Logic:
-- One row represents one purchase order header.
-- PO lines are stored separately in bronze.b_po_lines.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_purchase_orders (
    po_id INT,
    po_number TEXT,
    subsidiary_id INT,
    vendor_id INT,
    po_date DATE,
    status TEXT,
    project_id INT,
    po_total NUMERIC(14,2),
    po_year INT,
    po_month INT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze purchase order line table.
--
-- Data Source:
-- data/po_lines.csv
--
-- Target:
-- bronze.b_po_lines
--
-- Formula / Logic:
-- One purchase order can have many lines.
-- po_id is used later to link lines to purchase orders.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_po_lines (
    po_line_id INT,
    po_id INT,
    item_description TEXT,
    account_id INT,
    quantity NUMERIC(14,2),
    unit_price NUMERIC(14,2),
    line_amount NUMERIC(14,2)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze goods receipts table.
--
-- Data Source:
-- data/goods_receipts.csv
--
-- Target:
-- bronze.b_goods_receipts
--
-- Formula / Logic:
-- Used later for 3-way match and received-not-invoiced accruals.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_goods_receipts (
    grn_id INT,
    grn_number TEXT,
    po_id INT,
    subsidiary_id INT,
    receipt_date DATE,
    received_total NUMERIC(14,2)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze invoices table.
--
-- Data Source:
-- data/invoices.csv
--
-- Target:
-- bronze.b_invoices
--
-- Formula / Logic:
-- One row represents one supplier invoice header.
-- Invoice lines are stored separately in bronze.b_invoice_lines.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_invoices (
    invoice_id INT,
    invoice_number TEXT,
    subsidiary_id INT,
    vendor_id INT,
    po_id INT,
    invoice_date DATE,
    due_date DATE,
    invoice_total NUMERIC(14,2),
    payment_status TEXT,
    project_id INT,
    invoice_year INT,
    invoice_month INT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze invoice lines table.
--
-- Data Source:
-- data/invoice_lines.csv
--
-- Target:
-- bronze.b_invoice_lines
--
-- Formula / Logic:
-- One invoice can have many invoice lines.
-- invoice_id is used later to link lines to invoices.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_invoice_lines (
    invoice_line_id INT,
    invoice_id INT,
    item_description TEXT,
    account_id INT,
    quantity NUMERIC(14,2),
    unit_price NUMERIC(14,2),
    line_amount NUMERIC(14,2)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create the bronze payments table.
--
-- Data Source:
-- data/payments.csv
--
-- Target:
-- bronze.b_payments
--
-- Formula / Logic:
-- Stores supplier payments used later to calculate paid amount
-- and outstanding amount.
-- ------------------------------------------------------------
CREATE TABLE bronze.b_payments (
    payment_id INT,
    payment_number TEXT,
    invoice_id INT,
    subsidiary_id INT,
    vendor_id INT,
    payment_date DATE,
    payment_amount NUMERIC(14,2),
    payment_method TEXT
);
