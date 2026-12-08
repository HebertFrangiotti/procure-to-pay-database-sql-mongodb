# Procure-to-Pay Database: MySQL and MongoDB

**Pharma Global Ltd.** is a fictional pharmaceutical company. This project models its Accounts Payable process, from purchase order to supplier payment, and builds it twice: first as a relational database in **MySQL**, then as a document database in **MongoDB Atlas**. The last part compares the two models.

> Coursework for the *Data Management for Business Analytics* module, Postgraduate Diploma in Business Analytics, Atlantic Technological University (ATU), 2026. All companies, people and transactions in the data are invented.

![Entity relationship diagram](images/erd.png)

## Business problem

Accounts Payable teams want invoices to flow from receipt to payment with no manual work. This is called **Straight-Through Processing (STP)**. In practice, invoices stop on exceptions such as a missing purchase order, a price or quantity mismatch, a duplicate invoice or missing goods receipt.

The database follows the full procure-to-pay cycle so that the business can answer questions such as:

- What share of invoices is processed straight through, and which exceptions stop the rest?
- How much do we owe each supplier, and which invoices are still pending?
- Which departments raise the most purchase orders?

## Data model

There are eight entities: `DEPARTMENT`, `EMPLOYEE`, `SUPPLIER`, `PURCHASE_ORDER`, `INVOICE`, `INVOICE_EXCEPTION`, `PAYMENT` and `PAYMENT_ALLOCATION`.

- One supplier receives many purchase orders and sends many invoices.
- An invoice may or may not be linked to a purchase order (`PONumber` is `NULL` for non-PO invoices).
- One invoice can have several exceptions.
- `PAYMENT_ALLOCATION` resolves the many-to-many link between payments and invoices, because partial payments are allowed.

## What is in this repository

| Part | What I did | Files |
|---|---|---|
| 1. Scenario | Described the business process and the proposed entities | [`docs/part1_business_scenario_and_entities.pdf`](docs/part1_business_scenario_and_entities.pdf) |
| 2. Relational model (MySQL) | Designed the schema and ERD, with primary keys, 9 foreign keys, `UNIQUE` and `CHECK` constraints, and referential actions (`CASCADE` / `RESTRICT`) | [`sql/01_create_schema.sql`](sql/01_create_schema.sql), [`docs/part2_relational_schema_and_erd.pdf`](docs/part2_relational_schema_and_erd.pdf) |
| | Loaded realistic test data for all eight tables | [`sql/02_insert_test_data.sql`](sql/02_insert_test_data.sql) |
| | Wrote CRUD and analytical queries, including an STP view, the STP rate KPI, supplier spend, PO activity by department and outstanding supplier exposure | [`sql/03_queries_views_stp_analysis.sql`](sql/03_queries_views_stp_analysis.sql) |
| | Showed how the database meets Codd's 12 relational rules, with one SQL example per rule | [`docs/part2_codd_12_rules_in_sql.pdf`](docs/part2_codd_12_rules_in_sql.pdf) |
| 3. Document model (MongoDB) | Rebuilt the database in MongoDB Atlas: 8 collections, 9 unique indexes (one compound), inserts in parent-first order, then find, update, delete and an aggregation pipeline | [`docs/part3_mongodb_implementation.pdf`](docs/part3_mongodb_implementation.pdf), [`mongodb/collections/`](mongodb/collections) |
| 4. Comparison | Compared both models on data integrity, data structures, queries, constraints and scalability | [`docs/part4_relational_vs_document_model.pdf`](docs/part4_relational_vs_document_model.pdf) |

### Example: STP view (MySQL)

```sql
CREATE VIEW vw_invoice_stp_status AS
SELECT i.InvoiceNumber, i.InvoiceDate, i.Amount, i.ProcessingStatus,
       CASE WHEN ie.ExceptionID IS NULL THEN 'STP' ELSE 'Non-STP' END AS STP_Category,
       ie.ExceptionType
FROM INVOICE i
LEFT JOIN INVOICE_EXCEPTION ie ON i.InvoiceNumber = ie.InvoiceNumber;
```

## Key findings

- **The relational model is the better fit for the core procure-to-pay process.** Purchase orders, invoices, payments and allocations are tightly linked and involve money. MySQL's foreign keys, `CHECK` constraints, exact `DECIMAL` amounts and ACID transactions protect that data without extra application code.
- **MongoDB did not enforce the links between collections.** Integrity depended on loading the data in the right order. Amounts stored as `double` also lost precision (8200.50 became 8200.5).
- **MongoDB is stronger where flexibility and growth matter.** New fields need no `ALTER TABLE`, and data can be sharded across servers.
- **A practical solution would use both:** MySQL for the financial transactions, and MongoDB for fast-changing data such as supplier documents, invoice scans and STP analytics history.

## How to run

1. Install MySQL 8 (or use MySQL Workbench).
2. Run the scripts in order:
   ```
   sql/01_create_schema.sql
   sql/02_insert_test_data.sql
   sql/03_queries_views_stp_analysis.sql
   ```
3. For MongoDB, import the CSV files in `mongodb/collections/` with MongoDB Compass. Load the parent collections first: `DEPARTMENT` → `EMPLOYEE` → `SUPPLIER` → `PURCHASE_ORDER` → `INVOICE` → `INVOICE_EXCEPTION` → `PAYMENT` → `PAYMENT_ALLOCATION`.

## Skills shown

SQL (DDL, DML, joins, views, `CASE`, aggregation, transactions) · relational data modelling and ERD · normalisation and integrity constraints · MongoDB (CRUD, indexes, aggregation pipeline, Compass, Atlas) · Accounts Payable and procure-to-pay process knowledge

---
**Author:** Hebert Frangiotti, Business & Data Analyst, Cork, Ireland
