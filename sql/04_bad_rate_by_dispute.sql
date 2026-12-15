-- Q5. Bad rate for disputed vs undisputed invoices
SELECT i.disputed,
       COUNT(*) AS n_paid,
       ROUND(100.0 * AVG(CASE WHEN julianday(p.payment_date) - julianday(i.due_date) > 30 THEN 1 ELSE 0 END), 1) AS bad_rate_pct
FROM invoices_clean i
JOIN payments p ON p.invoice_id = i.invoice_id
GROUP BY i.disputed;
