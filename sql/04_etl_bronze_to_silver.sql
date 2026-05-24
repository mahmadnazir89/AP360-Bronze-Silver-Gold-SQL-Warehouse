-- ============================================================
-- Script 04: ETL from Bronze to Silver
-- Layer: BRONZE -> SILVER
-- ============================================================

-- ------------------------------------------------------------
-- Query Purpose:
-- Load and clean subsidiary master data.
--
-- Data Source:
-- bronze.b_subsidiaries
--
-- Target:
-- silver.s_subsidiaries
--
-- Formula / Logic:
-- DISTINCT removes duplicate rows.
-- TRIM removes leading/trailing spaces.
-- WHERE removes rows without subsidiary_id or subsidiary_name.
-- ------------------------------------------------------------
INSERT INTO silver.s_subsidiaries
SELECT DISTINCT
    subsidiary_id,
    TRIM(subsidiary_name),
    TRIM(region),
    TRIM(currency),
    TRIM(year_end_month)
FROM bronze.b_subsidiaries
WHERE subsidiary_id IS NOT NULL
  AND subsidiary_name IS NOT NULL;

-- ------------------------------------------------------------
-- Query Purpose:
-- Load and clean vendor master data.
--
-- Data Source:
-- bronze.b_vendors
--
-- Target:
-- silver.s_vendors
--
-- Formula / Logic:
-- DISTINCT removes duplicates.
-- TRIM cleans text fields.
-- WHERE ensures key supplier fields are present.
-- ------------------------------------------------------------
INSERT INTO silver.s_vendors
SELECT DISTINCT
    vendor_id,
    TRIM(vendor_code),
    TRIM(vendor_name),
    TRIM(category),
    payment_terms_days,
    TRIM(vendor_status)
FROM bronze.b_vendors
WHERE vendor_id IS NOT NULL
  AND vendor_code IS NOT NULL
  AND vendor_name IS NOT NULL;

-- ------------------------------------------------------------
-- Query Purpose:
-- Load and clean account master data.
--
-- Data Source:
-- bronze.b_accounts
--
-- Target:
-- silver.s_accounts
--
-- Formula / Logic:
-- DISTINCT removes duplicates.
-- TRIM cleans account text fields.
-- WHERE removes rows without an account_id.
-- ------------------------------------------------------------
INSERT INTO silver.s_accounts
SELECT DISTINCT
    account_id,
    TRIM(account_code),
    TRIM(account_name),
    TRIM(account_type)
FROM bronze.b_accounts
WHERE account_id IS NOT NULL;

-- ------------------------------------------------------------
-- Query Purpose:
-- Load and clean project master data.
--
-- Data Source:
-- bronze.b_projects
--
-- Target:
-- silver.s_projects
--
-- Formula / Logic:
-- DISTINCT removes duplicate projects.
-- TRIM cleans project code and project name.
-- ------------------------------------------------------------
INSERT INTO silver.s_projects
SELECT DISTINCT
    project_id,
    TRIM(project_code),
    TRIM(project_name)
FROM bronze.b_projects
WHERE project_id IS NOT NULL;

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid purchase orders into silver.
--
-- Data Source:
-- bronze.b_purchase_orders
--
-- Target:
-- silver.s_purchase_orders
--
-- Formula / Logic:
-- Excludes cancelled POs.
-- Excludes negative PO values.
-- IN subqueries ensure subsidiary, vendor and project exist in silver.
-- This protects foreign key relationships before insert.
-- ------------------------------------------------------------
INSERT INTO silver.s_purchase_orders
SELECT DISTINCT
    po_id,
    TRIM(po_number),
    subsidiary_id,
    vendor_id,
    po_date,
    TRIM(status),
    project_id,
    po_total,
    po_year,
    po_month
FROM bronze.b_purchase_orders
WHERE po_id IS NOT NULL
  AND po_number IS NOT NULL
  AND po_total >= 0
  AND status <> 'Cancelled'
  AND subsidiary_id IN (SELECT subsidiary_id FROM silver.s_subsidiaries)
  AND vendor_id IN (SELECT vendor_id FROM silver.s_vendors)
  AND project_id IN (SELECT project_id FROM silver.s_projects);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid PO lines into silver.
--
-- Data Source:
-- bronze.b_po_lines
--
-- Target:
-- silver.s_po_lines
--
-- Formula / Logic:
-- Only inserts PO lines where the parent PO exists in silver.s_purchase_orders.
-- Only inserts account_id values that exist in silver.s_accounts.
-- Excludes negative line amounts.
-- ------------------------------------------------------------
INSERT INTO silver.s_po_lines
SELECT DISTINCT
    po_line_id,
    po_id,
    TRIM(item_description),
    account_id,
    quantity,
    unit_price,
    line_amount
FROM bronze.b_po_lines
WHERE po_line_id IS NOT NULL
  AND line_amount >= 0
  AND po_id IN (SELECT po_id FROM silver.s_purchase_orders)
  AND account_id IN (SELECT account_id FROM silver.s_accounts);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid goods receipts into silver.
--
-- Data Source:
-- bronze.b_goods_receipts
--
-- Target:
-- silver.s_goods_receipts
--
-- Formula / Logic:
-- Only inserts GRNs where parent PO and subsidiary exist.
-- Excludes negative received totals.
-- ------------------------------------------------------------
INSERT INTO silver.s_goods_receipts
SELECT DISTINCT
    grn_id,
    TRIM(grn_number),
    po_id,
    subsidiary_id,
    receipt_date,
    received_total
FROM bronze.b_goods_receipts
WHERE grn_id IS NOT NULL
  AND received_total >= 0
  AND po_id IN (SELECT po_id FROM silver.s_purchase_orders)
  AND subsidiary_id IN (SELECT subsidiary_id FROM silver.s_subsidiaries);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid invoices into silver.
--
-- Data Source:
-- bronze.b_invoices
--
-- Target:
-- silver.s_invoices
--
-- Formula / Logic:
-- Only inserts invoices linked to valid subsidiary, vendor, PO and project.
-- Excludes negative invoice totals.
-- Ensures due_date is not before invoice_date.
-- ------------------------------------------------------------
INSERT INTO silver.s_invoices
SELECT DISTINCT
    invoice_id,
    TRIM(invoice_number),
    subsidiary_id,
    vendor_id,
    po_id,
    invoice_date,
    due_date,
    invoice_total,
    TRIM(payment_status),
    project_id,
    invoice_year,
    invoice_month
FROM bronze.b_invoices
WHERE invoice_id IS NOT NULL
  AND invoice_total >= 0
  AND due_date >= invoice_date
  AND subsidiary_id IN (SELECT subsidiary_id FROM silver.s_subsidiaries)
  AND vendor_id IN (SELECT vendor_id FROM silver.s_vendors)
  AND po_id IN (SELECT po_id FROM silver.s_purchase_orders)
  AND project_id IN (SELECT project_id FROM silver.s_projects);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid invoice lines into silver.
--
-- Data Source:
-- bronze.b_invoice_lines
--
-- Target:
-- silver.s_invoice_lines
--
-- Formula / Logic:
-- Only inserts invoice lines linked to valid silver.s_invoices.
-- Only inserts account_id values that exist in silver.s_accounts.
-- Excludes negative line amounts.
-- ------------------------------------------------------------
INSERT INTO silver.s_invoice_lines
SELECT DISTINCT
    invoice_line_id,
    invoice_id,
    TRIM(item_description),
    account_id,
    quantity,
    unit_price,
    line_amount
FROM bronze.b_invoice_lines
WHERE invoice_line_id IS NOT NULL
  AND line_amount >= 0
  AND invoice_id IN (SELECT invoice_id FROM silver.s_invoices)
  AND account_id IN (SELECT account_id FROM silver.s_accounts);

-- ------------------------------------------------------------
-- Query Purpose:
-- Load valid payments into silver.
--
-- Data Source:
-- bronze.b_payments
--
-- Target:
-- silver.s_payments
--
-- Formula / Logic:
-- Only inserts payments linked to valid invoice, subsidiary and vendor.
-- Excludes negative payment amounts.
-- ------------------------------------------------------------
INSERT INTO silver.s_payments
SELECT DISTINCT
    payment_id,
    TRIM(payment_number),
    invoice_id,
    subsidiary_id,
    vendor_id,
    payment_date,
    payment_amount,
    TRIM(payment_method)
FROM bronze.b_payments
WHERE payment_id IS NOT NULL
  AND payment_amount >= 0
  AND invoice_id IN (SELECT invoice_id FROM silver.s_invoices)
  AND subsidiary_id IN (SELECT subsidiary_id FROM silver.s_subsidiaries)
  AND vendor_id IN (SELECT vendor_id FROM silver.s_vendors);
