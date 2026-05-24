-- 10_performance_tuning_examples.sql
-- Purpose: Demonstrate query optimisation using EXPLAIN ANALYZE.

-- ------------------------------------------------------------
-- Query Purpose:
-- Test performance of overdue invoice filter.
--
-- Data Source:
-- gold.gold_fact_invoices
--
-- Target:
-- Query execution plan output.
--
-- Formula / Logic:
-- Filters outstanding invoices where due_date is before today.
-- EXPLAIN ANALYZE shows execution time and whether indexes are used.
-- ------------------------------------------------------------
EXPLAIN ANALYZE
SELECT invoice_id, invoice_number, due_date, outstanding_amount
FROM gold.gold_fact_invoices
WHERE outstanding_amount > 0
  AND due_date < CURRENT_DATE;

-- ------------------------------------------------------------
-- Query Purpose:
-- Test performance of vendor/date filtering.
--
-- Data Source:
-- silver.s_invoices
--
-- Target:
-- Query execution plan output.
--
-- Formula / Logic:
-- Filters invoices for vendor_id 25 from 2025 onwards.
-- Expected to use vendor/date index.
-- ------------------------------------------------------------
EXPLAIN ANALYZE
SELECT vendor_id, invoice_date, invoice_total
FROM silver.s_invoices
WHERE vendor_id = 25
  AND invoice_date >= '2025-01-01';

-- ------------------------------------------------------------
-- Query Purpose:
-- Test performance of 3-way match exception filter.
--
-- Data Source:
-- gold.gold_fact_3way_match
--
-- Target:
-- Query execution plan output.
--
-- Formula / Logic:
-- Filters rows where match_status is not Matched.
-- Expected to benefit from match_status index.
-- ------------------------------------------------------------
EXPLAIN ANALYZE
SELECT *
FROM gold.gold_fact_3way_match
WHERE match_status = 'Variance Exception';

EXPLAIN ANALYZE
SELECT subsidiary_id, SUM(outstanding_amount) AS ap_balance
FROM gold.gold_fact_invoices
GROUP BY subsidiary_id
ORDER BY ap_balance DESC;
