# Sales 2.0 – Customer Retention, Churn & Revenue Loss Analysis

An end-to-end data analytics project that moves beyond "what sold" to **"which customers stopped buying, and how much money did they bring in?"**

**Tools:** Excel · SQL (SQLite) · Python (pandas) · Power BI

![Executive Overview](screenshots/page1_executive_overview.png)

---

## Why I built this

This project is the next version of my earlier [Sales & Profit Analysis Dashboard](https://github.com/sumayyaarif27/Sales-Profit-Analysis-Dashboard). That dashboard described sales and profit well, but it could not say who had stopped buying.

Two pieces of feedback from LinkedIn professionals shaped Sales 2.0:

1. **"Also show the sales value of the customers who stopped buying. A count of lost customers is a number, but the money they used to bring in is what gets a manager's attention."**
   → Built as the *Revenue Loss Analysis* page: lost customers, their historical sales, share of revenue, top 10, and breakdown by region and category.
2. **"Add a view of which customers bought last year but not this year. In real sales teams, that list is often worth more than the total."**
   → Built as the *Lost Customer List* page: a named, sortable list with 2016 sales, 2017 sales, last purchase date, status and revenue difference.

Thank you to everyone who took the time to comment.

---

## Business questions

1. How many customers stopped purchasing?
2. Which customers bought last year but not this year?
3. How much historical revenue did they generate?
4. Which lost customers contributed the most?
5. Which regions and categories lose the most customers?
6. How many customers were retained, and how many are new?
7. Which customers are showing declining activity?
8. What can management do to retain customers and recover revenue?

---

## Dataset

[Sample – Superstore](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) (Kaggle, author: vivek468): 9,994 order lines, 793 customers, orders from **3 Jan 2014 to 30 Dec 2017**.

It is a public practice dataset, so the findings are practice insights, not results of a real company. It was chosen because it has consistent Customer IDs and four full years of history, which supports a year-over-year customer comparison.

---

## How customers were classified

Previous period = **2016**, current period = **2017**.

| Status | Rule | Customers |
|---|---|---|
| Retained | Bought in 2016 and 2017 | 558 |
| Lost | Bought in 2016, not in 2017 | 80 |
| Returning | Bought before 2016, skipped 2016, bought in 2017 | 124 |
| New | First-ever purchase in 2017 | 11 |
| Inactive before 2016 | No purchase in 2016 or 2017 | 20 |

- **Retention Rate** = Retained ÷ 2016 customers = 558 ÷ 638 = **87.46%**
- **Churn Rate** = Lost ÷ 2016 customers = 80 ÷ 638 = **12.54%**

"Lost" means *no purchase in 2017*. It does not prove the customer has left for good (124 customers returned after skipping 2016).

---

## Workflow

| Step | Tool | What was done |
|---|---|---|
| 1 | Excel | Data inspection, quality checks, pivot tables (year, region, category, segment) |
| 2 | SQL (SQLite) | KPIs, year-wise customers, retained/lost/new, top 10 lost customers, lost sales by region/category/segment, purchase frequency, customer-level comparison table |
| 3 | Python | Cleaning and validation, customer comparison, RFM segmentation, risk levels, export for Power BI |
| 4 | Power BI | Data model, DAX measures, 4-page dark-theme dashboard |

**Validation:** key numbers (793 customers, 5,009 orders, 558 retained, 80 lost, $104,203.61 lost-customer sales) were reproduced independently in SQL, Python and Power BI.

**Data-quality note:** no missing values or duplicate rows; 32 Product IDs map to more than one product name (does not affect customer analysis). Dates are stored as US `M/D/YYYY`, so they are parsed with an explicit format.

---

## Key findings

- Sales grew from **$609K (2016) to $733K (2017), +20.4%**, almost entirely from existing customers: Retained customers made 80.1% of 2017 sales and Returning customers 18.9%. Only **11** customers were genuinely new.
- The 80 lost customers generated **$104,203.61 in 2016 (17.1% of that year's sales)**.
- The **top 10 lost customers hold about $63.2K (~61%)** of that, and one customer, Tamara Chand, about $18.3K.
- 7 of the top 10 lost customers last bought in **Nov–Dec 2016**.
- **Central** has the highest churn (14.6%) and the highest lost sales ($33.8K); **West** has the lowest churn (8.8%).
- **Technology** accounts for about 54% of lost sales ($56.0K) from only 38 lost customers.
- **178 customers** bought in both years but spent less than half as much in 2017 ($319.2K → $51.3K). **102 Medium Risk** customers made $66.9K in 2017 sales (estimated revenue at risk).

### Recommendations

1. Run a personal win-back for the top 10 lost customers.
2. Protect Technology accounts.
3. Investigate Central first and compare it with West.
4. Contact Medium Risk and declining customers before they lapse.
5. Test reactivation offers for lost and long-inactive customers.
6. Invest in customer acquisition; growth currently depends on the existing base.

---

## Dashboard pages

| Page | Focus |
|---|---|
| 1. Executive Overview | Revenue, profit, customers, orders, lost customers, monthly 2016 vs 2017 sales, region and category sales |
| 2. Retention & Churn | Retention and churn rate, status distribution, 2016 vs 2017 customers, churn by region |
| 3. Revenue Loss | Lost-customer sales, estimated revenue at risk, top 10 lost customers, lost sales by region and category |
| 4. Lost Customer List | Named list of customers who bought in 2016 but not in 2017 |

![Retention & Churn](screenshots/page2_retention_churn.png)
![Revenue Loss](screenshots/page3_revenue_loss.png)
![Lost Customer List](screenshots/page4_lost_customer_list.png)

---

## Repository structure

```
Sales-2.0-Customer-Retention-Analysis/
├── README.md
├── data/               cleaned CSVs used by Power BI
├── excel/              Sales2_Excel_Exploration.xlsx
├── sql/                sales2_queries.sql, customer_comparison.csv
├── python/             Sales2_Analysis.ipynb
├── powerbi/            Sales 2.0.pbix, Sales2_Dark_Theme.json
├── screenshots/        dashboard screenshots
└── docs/               Business Insights & Recommendations report
```

---

## Limitations

- Practice dataset, not a real company's records.
- Historical contribution of lost customers is **not** the same as realized loss.
- Estimated revenue at risk is an assumption (2017 sales of Medium Risk customers), not a forecast.
- Risk levels and RFM segments are explainable rules, **not a predictive model**.
- Customers buy in several regions and categories, so customer counts by region or category overlap; lost sales add up exactly.

---

## Author

**Sumayya Mahammad Arif**, MCA student building a career in data analytics.
[LinkedIn](https://www.linkedin.com/in/sumayya-mahammad-arif-8b2458308/) · [GitHub](https://github.com/sumayyaarif27)
