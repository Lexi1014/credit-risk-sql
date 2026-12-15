# B2B Receivables Credit Risk Analysis (SQL)

A credit-risk review of a manufacturer's accounts receivable, written in SQL (SQLite).
The question I set out to answer: **which customers pay late, where is the risk concentrated, and who is getting worse?**

> **Data note:** the dataset is synthetic. I generated it to mirror the structure of real B2B receivables data (customers, invoices, payments) for a mid-sized chemical manufacturer: 160 customers, 3,600 invoices, 2024–2025, as-of date 31 Dec 2025. The generator is in `data/generate_data.py`.

## Data

| Table | Key columns |
|---|---|
| `customers` | customer_id, industry, region, customer_since, credit_limit, payment_terms_days |
| `invoices` | invoice_id, customer_id, invoice_date, due_date, amount, product_line, disputed |
| `payments` | payment_id, invoice_id, payment_date, amount_paid |

**Definition used throughout:** an invoice is **bad** if it was paid more than 30 days after its due date.

## Key findings

**1. Data quality comes first.** 5 invoices were duplicated (3,605 rows, but only 3,600 unique IDs). 5 customers, holding the highest average credit limits, had no industry recorded. I removed the duplicates through a clean view (`invoices_clean`) and kept the missing-industry customers as "Unknown" rather than dropping them. → `00_data_quality.sql`

**2. Risk varies about 4x by industry.** Agriculture has the highest bad rate at 20.9%, followed by Textiles at 17.1%. Pharma (5.0%) and Automotive (5.8%) have the lowest. → `03_bad_rate_by_industry.sql`

| Industry | Paid invoices | Bad rate |
|---|---|---|
| Agriculture | 349 | 20.9% |
| Textiles | 549 | 17.1% |
| Construction | 501 | 16.2% |
| Plastics | 529 | 15.9% |
| Unknown | 104 | 11.5% |
| Electronics | 400 | 9.3% |
| Automotive | 445 | 5.8% |
| Pharma | 440 | 5.0% |

Ranking by the *count* of bad invoices would have put Textiles first, only because it has the most invoices. Comparing rates gives a different and more accurate picture.

**3. Disputed invoices are 2.5x more likely to go bad** (29.6% vs 11.9%). Customers often withhold payment until a dispute about quality, quantity or pricing is resolved, so a dispute is an operational early-warning signal rather than proof of weak credit. Recommendation: route disputed invoices to a resolution owner straight away, and track dispute frequency per customer as a scorecard feature. → `04_bad_rate_by_dispute.sql`

**4. 63% of overdue balances are more than 30 days late.** Of 5.2m in overdue receivables, 1.7m is over 90 days past due. Under IFRS 9 this would be presumed in default, which would require provisioning. → `05_aging_report.sql`

| Aging bucket | Invoices | Overdue amount |
|---|---|---|
| 1–30 days | 36 | 1,943,820 |
| 31–60 days | 23 | 919,125 |
| 61–90 days | 16 | 638,384 |
| 90+ days | 40 | 1,706,910 |

**5. 5 customers owe more than their credit limit.** 11 customers use over 80% of their limit, and 5 of them exceed 100% (the highest is 172.5%). These are candidates for an order hold or a limit review. → `06_credit_utilisation.sql`

**6. Early warning: 5 customers are deteriorating.** Their bad rate rose by more than 20 percentage points from 2025 H1 to H2 (each half needed at least 3 invoices to count). For example, customer C006 went from 18% to 67%. → `07_deteriorating_customers.sql`

## SQL techniques used
JOINs across three tables · LEFT JOIN + `IS NULL` to find unpaid invoices · `CASE WHEN` for flags and buckets · aggregation with `GROUP BY` / `HAVING` · date arithmetic · CTEs · conditional aggregation (pivoting H1/H2 into columns) · data-quality checks and de-duplication

## How to run
1. Open `data/credit_practice.db` in [sqliteonline.com](https://sqliteonline.com) (File → Open DB) or in DB Browser for SQLite.
2. Run `sql/00_data_quality.sql` first. It creates the `invoices_clean` view that the other queries use.
3. Run the other files in order.

## Next steps
- Rebuild the early-warning analysis in Python (pandas) and add charts
- Use these features (industry, dispute history, utilisation, past late payments) to build a simple credit scorecard (logistic regression)
- Apply the same queries to real anonymised receivables data
