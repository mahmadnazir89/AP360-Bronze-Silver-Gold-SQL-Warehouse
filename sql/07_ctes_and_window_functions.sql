-- 07_ctes_and_window_functions.sql
-- Layer: GOLD
-- Purpose: Demonstrate CTEs and window functions.

-- ------------------------------------------------------------
-- Query Purpose:
-- Analyse AP ageing using CTEs.
--
-- Data Source:
-- gold.gold_fact_invoices
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- days_overdue = CURRENT_DATE - due_date
-- ageing bucket created using CASE.
-- final result groups by bucket and sums outstanding_amount.
-- ------------------------------------------------------------
WITH overdue_base AS (
    SELECT invoice_id, outstanding_amount, CURRENT_DATE - due_date AS days_overdue
    FROM gold.gold_fact_invoices
    WHERE outstanding_amount > 0
),
ageing_bucket AS (
    SELECT
        invoice_id,
        outstanding_amount,
        CASE
            WHEN days_overdue <= 0 THEN 'Not Overdue'
            WHEN days_overdue BETWEEN 1 AND 30 THEN '1-30 Days'
            WHEN days_overdue BETWEEN 31 AND 60 THEN '31-60 Days'
            WHEN days_overdue BETWEEN 61 AND 90 THEN '61-90 Days'
            ELSE '90+ Days'
        END AS bucket
    FROM overdue_base
)
SELECT bucket, COUNT(*) AS invoice_count, SUM(outstanding_amount) AS outstanding_amount
FROM ageing_bucket
GROUP BY bucket
ORDER BY bucket;

-- ------------------------------------------------------------
-- Query Purpose:
-- Calculate running vendor spend using a window function.
--
-- Data Source:
-- gold.gold_fact_invoices and gold.gold_dim_vendor
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- running_vendor_spend = cumulative SUM(invoice_total)
-- partitioned by vendor and ordered by invoice date.
-- ------------------------------------------------------------
SELECT
    v.vendor_name,
    i.invoice_number,
    i.invoice_date,
    i.invoice_total,
    SUM(i.invoice_total) OVER (
        PARTITION BY i.vendor_id
        ORDER BY i.invoice_date, i.invoice_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_vendor_spend
FROM gold.gold_fact_invoices i
JOIN gold.gold_dim_vendor v ON i.vendor_id = v.vendor_id;

-- ------------------------------------------------------------
-- Query Purpose:
-- Rank suppliers by spend within each category.
--
-- Data Source:
-- gold.gold_vw_supplier_spend
--
-- Target:
-- Query output only; no table is created.
--
-- Formula / Logic:
-- RANK() assigns supplier ranking within each category
-- based on total_spend descending.
-- ------------------------------------------------------------
SELECT
    vendor_name,
    category,
    total_spend,
    RANK() OVER (
        PARTITION BY category
        ORDER BY total_spend DESC
    ) AS category_spend_rank
FROM gold.gold_vw_supplier_spend;
