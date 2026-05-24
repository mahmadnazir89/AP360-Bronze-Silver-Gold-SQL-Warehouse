# AP360 Bronze/Silver/Gold SQL Data Warehouse

AP360 is an advanced **SQL-only** data warehouse portfolio project based on Accounts Payable analytics.

It uses fake ERP-style AP data and builds a PostgreSQL warehouse using the **Bronze, Silver and Gold** architecture.

## Important

All data is fake, anonymised and generated for learning and portfolio purposes only.  
No real company, supplier, invoice, PO or payment data is included.

## Architecture

```text
CSV Source Data
      ↓
Bronze Layer
Imported source data, no constraints
      ↓
Silver Layer
Clean relational model with primary keys, foreign keys and checks
      ↓
Gold Layer
Star schema, fact tables, dimension tables, reporting views and analytics
```

## Project Includes

- SQL schema design
- Bronze, Silver and Gold warehouse layers
- SQL-based ETL
- Primary keys
- Foreign keys
- Check constraints
- Data warehouse
- Star schema
- Reporting layer
- CTEs
- Window functions
- Stored procedures
- Views
- Query optimization
- Indexing
- Performance tuning with `EXPLAIN ANALYZE`

## Data Size

The fake dataset includes:

- 24 subsidiaries
- 120 vendors
- 25,000 purchase orders
- 68,816 purchase order lines
- 22,727 goods receipts
- 19,614 invoices
- 54,004 invoice lines
- 14,843 payments

## Layer Explanation

### Bronze Layer

Schema: `bronze`

Bronze contains raw CSV data.

Examples:

```sql
bronze.b_invoices
bronze.b_purchase_orders
bronze.b_payments
```

No primary keys or foreign keys are applied here because this layer represents raw incoming data.

### Silver Layer

Schema: `silver`

Silver contains cleaned and validated AP data.

Examples:

```sql
silver.s_invoices
silver.s_purchase_orders
silver.s_vendors
silver.s_payments
```

This layer includes:

- inline primary keys
- inline foreign keys
- unique constraints
- check constraints
- cleaned values

### Gold Layer

Schema: `gold`

Gold contains the analytics-ready warehouse.

Examples:

```sql
gold.gold_dim_vendor
gold.gold_dim_subsidiary
gold.gold_fact_invoices
gold.gold_fact_3way_match
gold.gold_vw_overdue_invoices
```

This layer is designed for reporting and dashboard tools.

## How to Run

Create a PostgreSQL database:

```sql
CREATE DATABASE ap360_data_warehouse;
```

Run scripts in this order:

```text
01_create_bronze_tables.sql
02_load_csv_to_bronze.sql
03_create_silver_clean_tables_with_keys.sql
04_etl_bronze_to_silver.sql
05_create_gold_star_schema.sql
06_gold_reporting_views.sql
07_ctes_and_window_functions.sql
08_gold_stored_procedures.sql
09_indexes_and_optimization.sql
10_performance_tuning_examples.sql
11_business_analysis_queries.sql
```

Before running `02_load_csv_to_bronze.sql`, update the CSV file paths.

## Example Business Questions

- Which subsidiaries have the highest AP balance?
- Which suppliers have the highest spend?
- Which invoices are overdue?
- Which POs failed 3-way match?
- What accrual is required for received but not invoiced goods?
- Which suppliers are paid late?
- Which indexes improve reporting performance?

## Portfolio Summary

Built an advanced SQL-only Accounts Payable Data Warehouse in PostgreSQL using a Bronze, Silver and Gold architecture. The project includes fake ERP-style AP data, SQL ETL, primary keys, foreign keys, check constraints, star schema modelling, fact and dimension tables, reporting views, CTEs, window functions, stored procedures, indexing and query optimisation with `EXPLAIN ANALYZE`.


## 3-Way Matching Logic

The 3-way match fact table only compares purchase orders where all three documents exist:

1. Purchase Order
2. Goods Receipt
3. Supplier Invoice

Open POs or POs not yet invoiced are not treated as 3-way match exceptions.  
This prevents the project from showing too many artificial exceptions.

The matching formula is:

```sql
po_invoice_variance = po_total - invoice_total
grn_invoice_variance = received_total - invoice_total
```

A transaction is marked as `Matched` when both variances are within £10 tolerance.  
Otherwise it is marked as `Variance Exception`.


## Naming Convention

### Bronze Layer
Bronze/raw tables use:

```sql
b_
```

Examples:

```sql
bronze.b_invoices
bronze.b_purchase_orders
bronze.b_payments
```

### Silver Layer
Silver/cleaned tables use:

```sql
s_
```

Examples:

```sql
silver.s_invoices
silver.s_purchase_orders
silver.s_payments
```

### Gold Layer
Reporting/data warehouse tables use:

```sql
gold_
```

Examples:

```sql
gold.gold_fact_invoices
gold.gold_dim_vendor
gold.gold_vw_supplier_spend
```

This makes it immediately clear which layer a table belongs to.
