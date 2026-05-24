-- ============================================================
-- Script 11: Business Analysis Queries
-- Layer: GOLD
-- ============================================================

-- ------------------------------------------------------------
-- Query Purpose:
-- Show AP balance by subsidiary.
--
-- Data Source:
-- gold.gold_fact_invoices and gold.gold_dim_subsidiary
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- AP balance = SUM(outstanding_amount)
-- Grouped by subsidiary_name.
-- ------------------------------------------------------------
SELECT
    s.subsidiary_name,
    SUM(i.outstanding_amount) AS ap_balance
FROM gold.gold_fact_invoices i
JOIN gold.gold_dim_subsidiary s ON i.subsidiary_id = s.subsidiary_id
GROUP BY s.subsidiary_name
ORDER BY ap_balance DESC;

-- ------------------------------------------------------------
-- Query Purpose:
-- Show top 20 suppliers by invoice spend.
--
-- Data Source:
-- gold.gold_vw_supplier_spend
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- total_spend is already calculated in the view as SUM(invoice_total).
-- ORDER BY total_spend DESC shows the biggest suppliers first.
-- LIMIT 20 returns only the top 20.
-- ------------------------------------------------------------
SELECT *
FROM gold.gold_vw_supplier_spend
ORDER BY total_spend DESC
LIMIT 20;

-- ------------------------------------------------------------
-- Query Purpose:
-- Summarise overdue invoices by ageing bucket.
--
-- Data Source:
-- gold.gold_vw_overdue_invoices
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- invoice_count = COUNT(*)
-- outstanding_amount = SUM(outstanding_amount)
-- grouped by ageing_bucket.
-- ------------------------------------------------------------
SELECT
    ageing_bucket,
    COUNT(*) AS invoice_count,
    SUM(outstanding_amount) AS outstanding_amount
FROM gold.gold_vw_overdue_invoices
GROUP BY ageing_bucket
ORDER BY ageing_bucket;

-- ------------------------------------------------------------
-- Query Purpose:
-- Show accruals by subsidiary and financial quarter.
--
-- Data Source:
-- gold.gold_vw_accruals_by_quarter
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- accrual_amount is calculated in the view as received amount not yet invoiced.
-- Results are ordered by financial year, quarter and subsidiary.
-- ------------------------------------------------------------
SELECT *
FROM gold.gold_vw_accruals_by_quarter
ORDER BY financial_year, financial_quarter, subsidiary_name;

-- ------------------------------------------------------------
-- Query Purpose:
-- Show 3-way match exceptions by supplier.
--
-- Data Source:
-- gold.gold_vw_3way_match_exceptions
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- exception_count = COUNT(*)
-- total_variance = SUM(ABS(po_invoice_variance))
-- ABS converts negative variances to positive values for total impact.
-- ------------------------------------------------------------
SELECT
    vendor_name,
    match_status,
    COUNT(*) AS exception_count,
    SUM(ABS(po_invoice_variance)) AS total_variance
FROM gold.gold_vw_3way_match_exceptions
GROUP BY vendor_name, match_status
ORDER BY total_variance DESC;
