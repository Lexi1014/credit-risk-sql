-- Q4. Bad rate by industry. Bad = paid more than 30 days after due date.
SELECT IFNULL(c.industry, 'Unknown') AS industry,
       COUNT(*) AS n_paid,
       SUM(CASE WHEN julianday(p.payment_date) - julianday(i.due_date) > 30 THEN 1 ELSE 0 END) AS n_bad,
       ROUND(100.0 * AVG(CASE WHEN julianday(p.payment_date) - julianday(i.due_date) > 30 THEN 1 ELSE 0 END), 1) AS bad_rate_pct
FROM customers c
JOIN invoices_clean i ON i.customer_id = c.customer_id
JOIN payments p ON p.invoice_id = i.invoice_id
GROUP BY c.industry
ORDER BY bad_rate_pct DESC;
