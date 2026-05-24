# Data Dictionary

## Project Overview

This project is a PostgreSQL-based Accounts Payable Data Warehouse designed using Bronze, Silver and Gold architecture.

The project simulates real-world ERP and Accounts Payable workflows including:

- Purchase Orders
- Goods Receipts
- Supplier Invoices
- Supplier Payments
- 3-Way Matching
- Accrual Calculations
- Overdue Invoice Analysis
- Quarter-End Reporting

The dataset was designed to represent realistic business scenarios commonly found in multi-subsidiary finance and ERP environments.

---

# Bronze Layer

The Bronze layer stores raw source data before validation or transformation.

Naming convention:

```sql
b_
```

Examples:

```sql
bronze.b_invoices
bronze.b_purchase_orders
bronze.b_payments
```

## Bronze Tables

### bronze.b_subsidiaries

Stores subsidiary/company master data.

| Column Name | Description |
|---|---|
| subsidiary_id | Unique subsidiary identifier |
| subsidiary_name | Subsidiary/company name |
| region | Operating region |
| currency | Subsidiary currency |
| year_end_month | Financial year-end month |

---

### bronze.b_vendors

Stores supplier/vendor master data.

| Column Name | Description |
|---|---|
| vendor_id | Unique vendor identifier |
| vendor_code | ERP vendor code |
| vendor_name | Supplier name |
| category | Supplier category |
| payment_terms_days | Payment terms in days |
| vendor_status | Vendor status |

---

### bronze.b_accounts

Stores chart of accounts data.

| Column Name | Description |
|---|---|
| account_id | Unique account identifier |
| account_code | General ledger account code |
| account_name | General ledger account name |
| account_type | Account type |

---

### bronze.b_projects

Stores project/class information.

| Column Name | Description |
|---|---|
| project_id | Unique project identifier |
| project_code | Project code |
| project_name | Project description |

---

### bronze.b_purchase_orders

Stores purchase order header data.

| Column Name | Description |
|---|---|
| po_id | Unique purchase order identifier |
| po_number | Purchase order number |
| subsidiary_id | Related subsidiary |
| vendor_id | Related supplier |
| po_date | Purchase order date |
| status | Purchase order status |
| project_id | Related project |
| po_total | Total PO amount |
| po_year | PO year |
| po_month | PO month |

---

### bronze.b_po_lines

Stores purchase order line-level detail.

| Column Name | Description |
|---|---|
| po_line_id | Unique PO line identifier |
| po_id | Related purchase order |
| item_description | Product/service description |
| account_id | Related GL account |
| quantity | Ordered quantity |
| unit_price | Price per unit |
| line_amount | Total line amount |

---

### bronze.b_goods_receipts

Stores goods receipt transactions.

| Column Name | Description |
|---|---|
| grn_id | Unique GRN identifier |
| grn_number | Goods receipt number |
| po_id | Related purchase order |
| subsidiary_id | Related subsidiary |
| receipt_date | Receipt date |
| received_total | Total received amount |

---

### bronze.b_invoices

Stores supplier invoice header data.

| Column Name | Description |
|---|---|
| invoice_id | Unique invoice identifier |
| invoice_number | Supplier invoice number |
| subsidiary_id | Related subsidiary |
| vendor_id | Related supplier |
| po_id | Related purchase order |
| invoice_date | Invoice date |
| due_date | Invoice due date |
| invoice_total | Total invoice amount |
| payment_status | Invoice payment status |
| project_id | Related project |
| invoice_year | Invoice year |
| invoice_month | Invoice month |

---

### bronze.b_invoice_lines

Stores supplier invoice line-level detail.

| Column Name | Description |
|---|---|
| invoice_line_id | Unique invoice line identifier |
| invoice_id | Related invoice |
| item_description | Product/service description |
| account_id | Related GL account |
| quantity | Invoice quantity |
| unit_price | Price per unit |
| line_amount | Total line amount |

---

### bronze.b_payments

Stores supplier payment transactions.

| Column Name | Description |
|---|---|
| payment_id | Unique payment identifier |
| payment_number | Payment reference number |
| invoice_id | Related invoice |
| subsidiary_id | Related subsidiary |
| vendor_id | Related supplier |
| payment_date | Payment date |
| payment_amount | Payment amount |
| payment_method | Payment method |

---

# Silver Layer

The Silver layer stores cleaned and validated relational data.

The Silver layer includes:

- Primary Keys
- Foreign Keys
- Check Constraints
- Data Validation
- Duplicate Removal
- Standardised Formatting

Naming convention:

```sql
s_
```

Examples:

```sql
silver.s_invoices
silver.s_purchase_orders
silver.s_payments
```

---

# Gold Layer

The Gold layer stores reporting-ready warehouse tables using star schema design.

The Gold layer includes:

- Dimension Tables
- Fact Tables
- Reporting Views
- Business Metrics
- Analytical Calculations

Naming convention:

```sql
gold_
```

Examples:

```sql
gold.gold_fact_invoices
gold.gold_dim_vendor
gold.gold_vw_supplier_spend
```

---

# Gold Dimension Tables

## gold.gold_dim_date

Stores calendar and financial reporting dates.

## gold.gold_dim_subsidiary

Stores subsidiary reporting attributes.

## gold.gold_dim_vendor

Stores supplier reporting attributes.

## gold.gold_dim_account

Stores account reporting attributes.

## gold.gold_dim_project

Stores project reporting attributes.

---

# Gold Fact Tables

## gold.gold_fact_purchase_orders

Stores purchase order reporting transactions.

## gold.gold_fact_invoices

Stores supplier invoice reporting transactions including:

- Invoice Total
- Paid Amount
- Outstanding Amount
- Payment Status

## gold.gold_fact_payments

Stores supplier payment reporting transactions.

## gold.gold_fact_3way_match

Stores 3-way match results between:

1. Purchase Orders
2. Goods Receipts
3. Supplier Invoices

Includes:

- PO Variance
- GRN Variance
- Match Status

## gold.gold_fact_accruals

Stores accrual calculations for received but not yet invoiced transactions.

---

# Gold Reporting Views

## gold.gold_vw_overdue_invoices

Provides overdue invoice ageing analysis.

## gold.gold_vw_supplier_spend

Provides supplier spend analysis.

## gold.gold_vw_3way_match_exceptions

Provides 3-way match variance reporting.

## gold.gold_vw_accruals_by_quarter

Provides accrual reporting by financial quarter.

## gold.gold_vw_payment_performance

Provides supplier payment performance analysis.

---

# Business Logic

## 3-Way Matching

The 3-way match process compares:

1. Purchase Order
2. Goods Receipt
3. Supplier Invoice

Variance calculations:

```sql
po_invoice_variance =
    po_total - invoice_total
```

```sql
grn_invoice_variance =
    received_total - invoice_total
```

Transactions are marked as:

- `Matched`
- `Variance Exception`

based on configured tolerance rules.

---

# Accrual Logic

Accruals represent goods or services received but not yet invoiced.

Formula:

```sql
accrual_amount =
    received_amount - invoiced_amount
```

---

# Performance Optimisation

The project includes:

- Single-column indexes
- Composite indexes
- Query optimisation
- EXPLAIN ANALYZE testing
- Reporting tables
- Stored procedures

---

# Reporting Capabilities

The warehouse supports reporting for:

- Accounts Payable Ageing
- Supplier Spend Analysis
- Quarter-End Accruals
- 3-Way