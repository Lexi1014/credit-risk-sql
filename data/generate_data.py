import sqlite3, random, csv, os, math
from datetime import date, timedelta

random.seed(2027)
OUT = "./"  
AS_OF = date(2025, 12, 31)

industries = {  # base logit of paying >30 days late
    "Automotive": -2.6, "Electronics": -2.2, "Construction": -1.2,
    "Textiles": -1.0, "Pharma": -2.4, "Plastics": -1.6, "Agriculture": -0.8,
}
regions = ["East China", "South China", "North China", "Central China", "Export"]
products = ["Solvents", "Resins", "Coatings", "Additives"]

customers = []
for i in range(1, 161):
    ind = random.choice(list(industries))
    if random.random() < 0.03:
        ind_val = None  # data quality issue
    else:
        ind_val = ind
    since = date(2012, 1, 1) + timedelta(days=random.randint(0, 365 * 13))
    size = random.lognormvariate(0, 0.8)
    limit = int(round(200000 * size, -4)) or 10000
    terms = random.choice([30, 30, 30, 45, 60, 60, 90])
    quirk = random.gauss(0, 0.7)  # customer-specific behaviour
    trend = 0.0
    if random.random() < 0.1:
        trend = random.uniform(0.8, 2.0)  # deteriorating in 2025 H2
    customers.append(dict(customer_id=f"C{i:03d}", industry=ind_val, region=random.choice(regions),
                          customer_since=since.isoformat(), credit_limit=limit,
                          payment_terms_days=terms, _ind=ind, _quirk=quirk, _trend=trend,
                          _size=size, _since=since))

invoices, payments = [], []
inv_no = 100000
for c in customers:
    n = max(3, int(random.gauss(22, 9) * math.sqrt(c["_size"])))
    start = max(date(2024, 1, 1), c["_since"])
    span = (date(2025, 12, 20) - start).days
    if span < 30:
        continue
    for _ in range(n):
        d = start + timedelta(days=random.randint(0, span))
        inv_no += 1
        amt = round(random.lognormvariate(math.log(25000 * c["_size"] ** 0.5), 0.7), 2)
        due = d + timedelta(days=c["payment_terms_days"])
        disputed = 1 if random.random() < 0.06 else 0
        tenure_yrs = (d - c["_since"]).days / 365
        logit = (industries[c["_ind"]] + c["_quirk"] + 1.6 * disputed
                 - 0.08 * min(tenure_yrs, 10) + 0.25 * math.log(amt / 25000 + 1e-9) * 0.5)
        if d >= date(2025, 7, 1):
            logit += c["_trend"]
        p_late = 1 / (1 + math.exp(-logit))
        r = random.random()
        if r < p_late:
            days_late = random.randint(31, 150)
        elif r < p_late + 0.25:
            days_late = random.randint(1, 30)
        else:
            days_late = random.randint(-10, 0)
        pay_date = due + timedelta(days=days_late)
        invoices.append(dict(invoice_id=f"INV{inv_no}", customer_id=c["customer_id"],
                             invoice_date=d.isoformat(), due_date=due.isoformat(),
                             amount=amt, product_line=random.choice(products), disputed=disputed))
        if pay_date <= AS_OF and not (random.random() < 0.01):
            payments.append(dict(payment_id=f"P{len(payments)+1:05d}", invoice_id=f"INV{inv_no}",
                                 payment_date=pay_date.isoformat(), amount_paid=amt))

invoices.sort(key=lambda x: x["invoice_date"])
# a few duplicate invoice rows (data quality issue)
for row in random.sample(invoices, 5):
    invoices.append(dict(row))

db = OUT + "credit_practice.db"
if os.path.exists(db):
    os.remove(db)
con = sqlite3.connect(db)
con.executescript("""
CREATE TABLE customers(customer_id TEXT, industry TEXT, region TEXT, customer_since TEXT,
  credit_limit INTEGER, payment_terms_days INTEGER);
CREATE TABLE invoices(invoice_id TEXT, customer_id TEXT, invoice_date TEXT, due_date TEXT,
  amount REAL, product_line TEXT, disputed INTEGER);
CREATE TABLE payments(payment_id TEXT, invoice_id TEXT, payment_date TEXT, amount_paid REAL);
""")
ccols = ["customer_id", "industry", "region", "customer_since", "credit_limit", "payment_terms_days"]
icols = ["invoice_id", "customer_id", "invoice_date", "due_date", "amount", "product_line", "disputed"]
pcols = ["payment_id", "invoice_id", "payment_date", "amount_paid"]
con.executemany("INSERT INTO customers VALUES (?,?,?,?,?,?)", [[c[k] for k in ccols] for c in customers])
con.executemany("INSERT INTO invoices VALUES (?,?,?,?,?,?,?)", [[r[k] for k in icols] for r in invoices])
con.executemany("INSERT INTO payments VALUES (?,?,?,?)", [[r[k] for k in pcols] for r in payments])
con.commit()
for name, cols, rows in [("customers", ccols, customers), ("invoices", icols, invoices), ("payments", pcols, payments)]:
    with open(OUT + f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f); w.writerow(cols); w.writerows([[r[k] for k in cols] for r in rows])
print(len(customers), len(invoices), len(payments))
