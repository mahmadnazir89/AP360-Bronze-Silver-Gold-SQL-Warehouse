-- ============================================================
-- Script 03: Create Silver Clean Tables with Keys
-- Layer: SILVER
-- ============================================================

-- ------------------------------------------------------------
-- Query Purpose:
-- Delete the silver schema if it already exists.
--
-- Data Source:
-- Existing PostgreSQL database metadata.
--
-- Target:
-- silver schema.
--
-- Formula / Logic:
-- CASCADE removes all dependent tables/views inside silver.
-- ------------------------------------------------------------
DROP SCHEMA IF EXISTS silver CASCADE;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create a new silver schema.
--
-- Data Source:
-- No table source; creates database structure.
--
-- Target:
-- silver schema.
--
-- Formula / Logic:
-- Silver stores cleaned and validated data from bronze.
-- ------------------------------------------------------------
CREATE SCHEMA silver;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean subsidiary master table.
--
-- Data Source:
-- Data will be loaded from bronze.b_subsidiaries in script 04.
--
-- Target:
-- silver.s_subsidiaries
--
-- Formula / Logic:
-- subsidiary_id is the primary key.
-- NOT NULL ensures required values are present.
-- ------------------------------------------------------------
CREATE TABLE silver.s_subsidiaries (
    subsidiary_id INT PRIMARY KEY,
    subsidiary_name TEXT NOT NULL,
    region TEXT,
    currency TEXT NOT NULL,
    year_end_month TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean vendor master table.
--
-- Data Source:
-- Data will be loaded from bronze.b_vendors in script 04.
--
-- Target:
-- silver.s_vendors
--
-- Formula / Logic:
-- vendor_id is the primary key.
-- vendor_code is unique to avoid duplicate supplier codes.
-- ------------------------------------------------------------
CREATE TABLE silver.s_vendors (
    vendor_id INT PRIMARY KEY,
    vendor_code TEXT UNIQUE NOT NULL,
    vendor_name TEXT NOT NULL,
    category TEXT,
    payment_terms_days INT,
    vendor_status TEXT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean account master table.
--
-- Data Source:
-- Data will be loaded from bronze.b_accounts in script 04.
--
-- Target:
-- silver.s_accounts
--
-- Formula / Logic:
-- account_id is the primary key.
-- account_code is unique because a GL code should exist only once.
-- ------------------------------------------------------------
CREATE TABLE silver.s_accounts (
    account_id INT PRIMARY KEY,
    account_code TEXT UNIQUE NOT NULL,
    account_name TEXT NOT NULL,
    account_type TEXT NOT NULL
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean project master table.
--
-- Data Source:
-- Data will be loaded from bronze.b_projects in script 04.
--
-- Target:
-- silver.s_projects
--
-- Formula / Logic:
-- project_id is the primary key.
-- project_code is unique.
-- ------------------------------------------------------------
CREATE TABLE silver.s_projects (
    project_id INT PRIMARY KEY,
    project_code TEXT UNIQUE NOT NULL,
    project_name TEXT NOT NULL
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean purchase order header table.
--
-- Data Source:
-- Data will be loaded from bronze.b_purchase_orders in script 04.
--
-- Target:
-- silver.s_purchase_orders
--
-- Formula / Logic:
-- po_id is the primary key.
-- subsidiary_id references silver.s_subsidiaries.
-- vendor_id references silver.s_vendors.
-- project_id references silver.s_projects.
-- CHECK (po_total >= 0) prevents negative PO values.
-- ------------------------------------------------------------
CREATE TABLE silver.s_purchase_orders (
    po_id INT PRIMARY KEY,
    po_number TEXT UNIQUE NOT NULL,
    subsidiary_id INT NOT NULL REFERENCES silver.s_subsidiaries(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES silver.s_vendors(vendor_id),
    po_date DATE NOT NULL,
    status TEXT,
    project_id INT REFERENCES silver.s_projects(project_id),
    po_total NUMERIC(14,2) CHECK (po_total >= 0),
    po_year INT,
    po_month INT
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean purchase order line table.
--
-- Data Source:
-- Data will be loaded from bronze.b_po_lines in script 04.
--
-- Target:
-- silver.s_po_lines
--
-- Formula / Logic:
-- po_line_id is the primary key.
-- po_id links each line to silver.s_purchase_orders.
-- account_id links each line to silver.s_accounts.
-- CHECK (line_amount >= 0) prevents negative line amounts.
-- ------------------------------------------------------------
CREATE TABLE silver.s_po_lines (
    po_line_id INT PRIMARY KEY,
    po_id INT NOT NULL REFERENCES silver.s_purchase_orders(po_id),
    item_description TEXT,
    account_id INT REFERENCES silver.s_accounts(account_id),
    quantity NUMERIC(14,2),
    unit_price NUMERIC(14,2),
    line_amount NUMERIC(14,2) CHECK (line_amount >= 0)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean goods receipt table.
--
-- Data Source:
-- Data will be loaded from bronze.b_goods_receipts in script 04.
--
-- Target:
-- silver.s_goods_receipts
--
-- Formula / Logic:
-- grn_id is the primary key.
-- po_id links the receipt to a PO.
-- subsidiary_id links the receipt to a subsidiary.
-- CHECK (received_total >= 0) prevents negative receipt values.
-- ------------------------------------------------------------
CREATE TABLE silver.s_goods_receipts (
    grn_id INT PRIMARY KEY,
    grn_number TEXT UNIQUE NOT NULL,
    po_id INT NOT NULL REFERENCES silver.s_purchase_orders(po_id),
    subsidiary_id INT NOT NULL REFERENCES silver.s_subsidiaries(subsidiary_id),
    receipt_date DATE NOT NULL,
    received_total NUMERIC(14,2) CHECK (received_total >= 0)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean invoice header table.
--
-- Data Source:
-- Data will be loaded from bronze.b_invoices in script 04.
--
-- Target:
-- silver.s_invoices
--
-- Formula / Logic:
-- invoice_id is the primary key.
-- invoice_number is unique.
-- subsidiary_id, vendor_id, po_id and project_id create relationships.
-- CHECK (invoice_total >= 0) prevents negative invoices.
-- CHECK (due_date >= invoice_date) prevents invalid invoice dates.
-- ------------------------------------------------------------
CREATE TABLE silver.s_invoices (
    invoice_id INT PRIMARY KEY,
    invoice_number TEXT UNIQUE NOT NULL,
    subsidiary_id INT NOT NULL REFERENCES silver.s_subsidiaries(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES silver.s_vendors(vendor_id),
    po_id INT REFERENCES silver.s_purchase_orders(po_id),
    invoice_date DATE NOT NULL,
    due_date DATE NOT NULL,
    invoice_total NUMERIC(14,2) CHECK (invoice_total >= 0),
    payment_status TEXT,
    project_id INT REFERENCES silver.s_projects(project_id),
    invoice_year INT,
    invoice_month INT,
    CHECK (due_date >= invoice_date)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean invoice line table.
--
-- Data Source:
-- Data will be loaded from bronze.b_invoice_lines in script 04.
--
-- Target:
-- silver.s_invoice_lines
--
-- Formula / Logic:
-- invoice_line_id is the primary key.
-- invoice_id links each line to silver.s_invoices.
-- account_id links each line to silver.s_accounts.
-- ------------------------------------------------------------
CREATE TABLE silver.s_invoice_lines (
    invoice_line_id INT PRIMARY KEY,
    invoice_id INT NOT NULL REFERENCES silver.s_invoices(invoice_id),
    item_description TEXT,
    account_id INT REFERENCES silver.s_accounts(account_id),
    quantity NUMERIC(14,2),
    unit_price NUMERIC(14,2),
    line_amount NUMERIC(14,2) CHECK (line_amount >= 0)
);

-- ------------------------------------------------------------
-- Query Purpose:
-- Create clean payments table.
--
-- Data Source:
-- Data will be loaded from bronze.b_payments in script 04.
--
-- Target:
-- silver.s_payments
--
-- Formula / Logic:
-- payment_id is the primary key.
-- invoice_id links each payment to silver.s_invoices.
-- payment_amount must be zero or positive.
-- ------------------------------------------------------------
CREATE TABLE silver.s_payments (
    payment_id INT PRIMARY KEY,
    payment_number TEXT UNIQUE NOT NULL,
    invoice_id INT NOT NULL REFERENCES silver.s_invoices(invoice_id),
    subsidiary_id INT NOT NULL REFERENCES silver.s_subsidiaries(subsidiary_id),
    vendor_id INT NOT NULL REFERENCES silver.s_vendors(vendor_id),
    payment_date DATE NOT NULL,
    payment_amount NUMERIC(14,2) CHECK (payment_amount >= 0),
    payment_method TEXT
);
