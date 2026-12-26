# Olist E-Commerce: Sales and Delivery Analysis (SQL Server + Power BI)

**Question:** Does late delivery hurt customer review scores?

**Short answer:** Late delivery is strongly associated with lower scores. Late orders average **2.27** out of 5, compared with **4.29** for on-time orders.

![Sales Overview](screenshots/sales_overview.png)
![Delivery and Reviews](screenshots/delivery_reviews.png)

## Key findings

| Area | Finding |
|---|---|
| Sales | Revenue of 13.22M BRL from 96,478 delivered orders (average order value 137.04) |
| Growth | Jan-Aug 2018 revenue was 141% higher than Jan-Aug 2017 |
| Customers | SP state brings about 39% of revenue; only 3.0% of customers ordered more than once |
| Delivery | 6.8% of orders arrived late (6,534 orders), peaking at 19% in March 2018 |
| Reviews | Average score by delay: on time 4.29, 1-3 days 3.29, 4-7 days 2.10, 8-14 days 1.67, 15+ days 1.72 |
| Time lost | Late orders: 5.5 seller days + 27.9 carrier days. On-time orders: 2.6 + 8.0 |
| States | Highest late rates: MA 17.4%, CE 13.8%, BA 12.2%, RJ 12.1% |

## Recommendation
Fix carrier delays first, starting with **RJ** (about 13% of orders but 23% of late orders), and act before an order is 4 days late.

These results show correlation, not proof of cause.

## Data
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), 9 CSV files. The raw data is not included in this repository.

## Data quality checks
- 547 orders had more than one review: only the latest review is used.
- 8 delivered orders had no delivery date: excluded from delivery analysis.
- 646 delivered orders had no review: excluded from review averages.
- 2016 and Sep-Oct 2018 are partial: monthly trends use Jan 2017 to Aug 2018.
- `order_reviews` needed `ROWTERMINATOR = '0x0d0a'` in `BULK INSERT`, unlike the `'0x0a'` used elsewhere.

## Method
1. Loaded the CSV files into SQL Server Express with `BULK INSERT`.
2. Checked data quality in SQL.
3. Analysed with JOINs, CTEs and window functions (`ROW_NUMBER`, `RANK`, `LAG`, running totals).
4. Built views as a star schema for Power BI.
5. Added a date table, DAX measures and a two-page dashboard.

## Repository structure
| Path | Content |
|---|---|
| `sql/01_create_and_load.sql`, `sql/02_load_remaining.sql` | Tables and data loading |
| `sql/03_data_quality.sql` | Quality checks |
| `sql/04_views.sql` | Delivery and review view |
| `sql/05_analysis.sql` | Delivery analysis |
| `sql/06_sales.sql` | Sales analysis |
| `sql/07_powerbi_views.sql` | Fact and dimension views |
| `olist_sales_dashboard.pbix` | Power BI dashboard |
| `screenshots/` | Dashboard pages |

## How to run
1. Download the dataset and extract it to `C:\olist`.
2. Create a database named `OlistDB`.
3. Run the SQL scripts in order (01 to 07).
4. Open the `.pbix` file and point the data source to your SQL Server instance.

## Author
Bader Albursan, Computer Science graduate. [LinkedIn](https://www.linkedin.com/in/bader-albursan)
