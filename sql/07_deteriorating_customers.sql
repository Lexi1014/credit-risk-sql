-- Q8. Early warning: customers whose bad rate rose by >20 points from 2025 H1 to H2
WITH flagged AS (
  -- one row per paid 2025 invoice, flagged bad = 1 / 0
  SELECT i.customer_id,
         i.invoice_date,
         CASE WHEN julianday(p.payment_date) - julianday(i.due_date) > 30 THEN 1 ELSE 0 END AS bad
  FROM invoices_clean i
  JOIN payments p ON p.invoice_id = i.invoice_id
  WHERE i.invoice_date >= '2025-01-01'
)
SELECT customer_id,
       ROUND(AVG(CASE WHEN invoice_date <  '2025-07-01' THEN bad END), 2) AS h1_bad_rate,
       ROUND(AVG(CASE WHEN invoice_date >= '2025-07-01' THEN bad END), 2) AS h2_bad_rate,
       COUNT(CASE WHEN invoice_date <  '2025-07-01' THEN bad END) AS h1_n,
       COUNT(CASE WHEN invoice_date >= '2025-07-01' THEN bad END) AS h2_n
FROM flagged
GROUP BY customer_id
HAVING h1_n >= 3 AND h2_n >= 3
   AND h2_bad_rate - h1_bad_rate > 0.2
ORDER BY h2_bad_rate - h1_bad_rate DESC;
