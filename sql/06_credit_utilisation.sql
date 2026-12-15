-- Q7. Credit limit utilisation: unpaid balance / credit limit, customers above 80%
SELECT c.customer_id,
       c.credit_limit,
       ROUND(SUM(i.amount), 0) AS unpaid_balance,
       ROUND(100.0 * SUM(i.amount) / c.credit_limit, 1) AS utilisation_pct
FROM customers c
JOIN invoices_clean i ON i.customer_id = c.customer_id
LEFT JOIN payments p ON p.invoice_id = i.invoice_id
WHERE p.invoice_id IS NULL          -- row filter: unpaid invoices only
GROUP BY c.customer_id
HAVING utilisation_pct > 80         -- group filter: high-utilisation customers
ORDER BY utilisation_pct DESC;
