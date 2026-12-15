-- Q3. Days late for each paid invoice: 10 latest payments
SELECT i.invoice_id,
       i.customer_id,
       i.amount,
       i.due_date,
       p.payment_date,
       julianday(p.payment_date) - julianday(i.due_date) AS days_late
FROM invoices_clean i
JOIN payments p ON p.invoice_id = i.invoice_id
ORDER BY days_late DESC
LIMIT 10;
