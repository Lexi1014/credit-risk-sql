-- Q1/Q2. Data quality checks, then a de-duplicated view used by every later query.

-- 1a. Duplicate invoices: total rows vs unique invoice IDs
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT invoice_id) AS unique_invoice_ids
FROM invoices;

-- 1b. Which invoices are duplicated?
SELECT invoice_id, COUNT(*) AS n_rows
FROM invoices
GROUP BY invoice_id
HAVING COUNT(*) > 1;

-- 1c. Customers with missing industry
SELECT COUNT(*) AS n_customers, COUNT(industry) AS n_with_industry
FROM customers;

-- Clean view: duplicate rows are exact copies, so keep one of each
DROP VIEW IF EXISTS invoices_clean;
CREATE VIEW invoices_clean AS
SELECT DISTINCT * FROM invoices;
