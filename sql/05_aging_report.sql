-- Q6. AR aging report: unpaid invoices past due as of 2025-12-31
SELECT CASE
         WHEN julianday('2025-12-31') - julianday(i.due_date) BETWEEN 1 AND 30 THEN '1-30'
         WHEN julianday('2025-12-31') - julianday(i.due_date) BETWEEN 31 AND 60 THEN '31-60'
         WHEN julianday('2025-12-31') - julianday(i.due_date) BETWEEN 61 AND 90 THEN '61-90'
         ELSE '90+'
       END AS aging_bucket,
       COUNT(*) AS n_invoices,
       ROUND(SUM(i.amount), 0) AS total_overdue
FROM invoices_clean i
LEFT JOIN payments p ON p.invoice_id = i.invoice_id
WHERE p.invoice_id IS NULL
  AND julianday('2025-12-31') - julianday(i.due_date) > 0
GROUP BY aging_bucket
ORDER BY aging_bucket;
