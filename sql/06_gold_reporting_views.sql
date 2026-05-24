-- 06_gold_reporting_views.sql
-- Layer: GOLD
-- Purpose: Gold reporting views for business analysis.

-- ------------------------------------------------------------
-- Query Purpose:
-- Create overdue invoice reporting view.
--
-- Data Source:
-- gold.gold_fact_invoices, gold.gold_dim_subsidiary, gold.gold_dim_vendor
--
-- Target:
-- gold.gold_vw_overdue_invoices
--
-- Formula / Logic:
-- days_overdue = CURRENT_DATE - due_date
-- includes invoices where outstanding_amount > 0 and due_date is in the past.
-- ageing_bucket is calculated using CASE.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW gold.gold_vw_overdue_invoices AS
SELECT
    i.invoice_id,
    i.invoice_number,
    s.subsidiary_name,
    v.vendor_name,
    i.invoice_date,
    i.due_date,
    i.invoice_total,
    i.paid_amount,
    i.outstanding_amount,
    CURRENT_DATE - i.due_date AS days_overdue,
    CASE
        WHEN CURRENT_DATE - i.due_date BETWEEN 1 AND 30 THEN '1-30 Days'
        WHEN CURRENT_DATE - i.due_date BETWEEN 31 AND 60 THEN '31-60 Days'
        WHEN CURRENT_DATE - i.due_date BETWEEN 61 AND 90 THEN '61-90 Days'
        WHEN CURRENT_DATE - i.due_date > 90 THEN '90+ Days'
        ELSE 'Not Overdue'
    END AS ageing_bucket
FROM gold.gold_fact_invoices i
JOIN gold.gold_dim_subsidiary s ON i.subsidiary_id = s.subsidiary_id
JOIN gold.gold_dim_vendor v ON i.vendor_id = v.vendor_id
WHERE i.outstanding_amount > 0
  AND i.due_date < CURRENT_DATE;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create supplier spend reporting view.
--
-- Data Source:
-- gold.gold_fact_invoices and gold.gold_dim_vendor
--
-- Target:
-- gold.gold_vw_supplier_spend
--
-- Formula / Logic:
-- invoice_count = COUNT(invoice_id)
-- total_spend = SUM(invoice_total)
-- average_invoice_value = AVG(invoice_total)
-- grouped by vendor and category.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW gold.gold_vw_supplier_spend AS
SELECT
    v.vendor_id,
    v.vendor_name,
    v.category,
    COUNT(i.invoice_id) AS invoice_count,
    SUM(i.invoice_total) AS total_spend,
    AVG(i.invoice_total) AS average_invoice_value
FROM gold.gold_fact_invoices i
JOIN gold.gold_dim_vendor v ON i.vendor_id = v.vendor_id
GROUP BY v.vendor_id, v.vendor_name, v.category;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create 3-way match exceptions view.
--
-- Data Source:
-- gold.gold_fact_3way_match, gold.gold_dim_subsidiary, gold.gold_dim_vendor
--
-- Target:
-- gold.gold_vw_3way_match_exceptions
--
-- Formula / Logic:
-- Includes only rows where match_status = 'Variance Exception'.
-- Shows PO, GRN and invoice variance values.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW gold.gold_vw_3way_match_exceptions AS
SELECT
    m.po_id,
    m.po_number,
    s.subsidiary_name,
    v.vendor_name,
    m.po_total,
    m.received_total,
    m.invoice_total,
    m.po_invoice_variance,
    m.grn_invoice_variance,
    m.match_status
FROM gold.gold_fact_3way_match m
JOIN gold.gold_dim_subsidiary s ON m.subsidiary_id = s.subsidiary_id
JOIN gold.gold_dim_vendor v ON m.vendor_id = v.vendor_id
WHERE m.match_status = 'Variance Exception';

-- ------------------------------------------------------------
-- Query Purpose:
-- Create accrual reporting view by financial quarter.
--
-- Data Source:
-- gold.gold_fact_accruals, gold.gold_dim_subsidiary, gold.gold_dim_date
--
-- Target:
-- gold.gold_vw_accruals_by_quarter
--
-- Formula / Logic:
-- Uses September financial year logic for subsidiaries with September year-end.
-- Uses March financial year logic for other subsidiaries.
-- accrual_amount = SUM(accrual_amount).
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW gold.gold_vw_accruals_by_quarter AS
SELECT
    s.subsidiary_name,
    CASE WHEN s.year_end_month = 'September' THEN d.financial_year_sep ELSE d.financial_year_mar END AS financial_year,
    CASE WHEN s.year_end_month = 'September' THEN d.financial_quarter_sep ELSE d.financial_quarter_mar END AS financial_quarter,
    SUM(a.accrual_amount) AS accrual_amount
FROM gold.gold_fact_accruals a
JOIN gold.gold_dim_subsidiary s ON a.subsidiary_id = s.subsidiary_id
JOIN gold.gold_dim_date d ON a.receipt_date = d.date_key
GROUP BY s.subsidiary_name, s.year_end_month, d.financial_year_sep, d.financial_quarter_sep, d.financial_year_mar, d.financial_quarter_mar;

-- ------------------------------------------------------------
-- Query Purpose:
-- Create vendor payment performance view.
--
-- Data Source:
-- gold.gold_fact_invoices, gold.gold_fact_payments, gold.gold_dim_vendor
--
-- Target:
-- gold.gold_vw_payment_performance
--
-- Formula / Logic:
-- average_days_to_pay = AVG(payment_date - invoice_date)
-- invoice_total = SUM(invoice_total)
-- paid_total = SUM(payment_amount)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW gold.gold_vw_payment_performance AS
SELECT
    v.vendor_name,
    COUNT(i.invoice_id) AS invoice_count,
    AVG(p.payment_date - i.invoice_date) AS average_days_to_pay,
    SUM(i.invoice_total) AS invoice_total,
    SUM(COALESCE(p.payment_amount, 0)) AS paid_total
FROM gold.gold_fact_invoices i
JOIN gold.gold_dim_vendor v ON i.vendor_id = v.vendor_id
LEFT JOIN gold.gold_fact_payments p ON i.invoice_id = p.invoice_id
GROUP BY v.vendor_name;
