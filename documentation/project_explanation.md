# Project Explanation

## Business Problem

A multi-subsidiary organisation needs better visibility across Accounts Payable, including supplier spend, unpaid invoices, payments, 3-way match exceptions, goods received not invoiced and quarter-end accruals.

## Warehouse Design

This project uses a Bronze, Silver and Gold architecture.

## Bronze Layer

The bronze layer stores raw CSV data.

Purpose:

- keep source data unchanged
- load files quickly
- support reprocessing
- avoid losing original records

Bronze tables do not have primary keys or foreign keys because they represent raw data.

## Silver Layer

The silver layer stores cleaned relational data.

Purpose:

- remove invalid records
- apply data quality rules
- create primary keys
- create foreign keys
- create unique constraints
- create check constraints

This is the trusted operational layer.

## Gold Layer

The gold layer stores analytics-ready tables.

Purpose:

- star schema modelling
- fact tables
- dimension tables
- reporting views
- business analysis
- dashboard-ready queries

## Key SQL Skills Demonstrated

- schema design
- SQL ETL
- primary keys
- foreign keys
- check constraints
- star schema
- fact tables
- dimension tables
- reporting views
- CTEs
- window functions
- stored procedures
- indexes
- composite indexes
- ANALYZE statistics
- EXPLAIN ANALYZE performance testing
