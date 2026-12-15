-- Q2. Customer profile by industry (missing industry shown as 'Unknown')
SELECT IFNULL(industry, 'Unknown') AS industry,
       COUNT(*) AS n_customers,
       ROUND(AVG(credit_limit), 0) AS avg_credit_limit
FROM customers
GROUP BY industry
ORDER BY n_customers DESC;
