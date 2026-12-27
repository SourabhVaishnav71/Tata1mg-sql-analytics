# Tata 1mg SQL Analytics Project

SQL analysis of a healthcare commerce dataset: medicine orders, express delivery, lab tests and customers.

> **Note:** The data is simulated for learning. This project is not affiliated with or endorsed by Tata 1mg.

## Tools
MySQL, PowerPoint

## Dataset
Database `tata1mg_db`, January 2025 to October 2026, with 9 tables: `cities`, `customers`, `products`, `orders`, `order_items`, `lab_tests`, `phlebotomists`, `lab_bookings`, `consultations`.

Main numbers: 5,000 customers, 29,998 orders, 64,736 order items, 11,565 lab bookings.

Dataset credit: @analyticswithayushi

## Business questions
1. How did October 2026 perform?
2. Which 10 cities bring the most orders?
3. Where are express deliveries late (over 60 minutes)?
4. How fast did Fever & Cold sales grow year on year?
5. Where did fever panel testing demand spike?
6. Who are the top 3 phlebotomists in each city?
7. Which Fever & Cold products ran out of stock?
8. Are COD orders cancelled more often?
9. Which lab tests are most often missed or rescheduled?
10. Which repeat Diabetes buyers did not order in October 2026?
11. Which acquisition channel has the highest average order value?
12. Which hour is slowest for express delivery in Pune?

## Key findings
- 28.2% of Pune's express orders took over 60 minutes; the next highest city was Delhi at 8.1%.
- Fever & Cold sales grew about 58% (Sep–Oct 2026 vs Sep–Oct 2025). North grew 98.46%.
- Delhi, Bengaluru and Mumbai bring about 44.8% of all orders.
- COD cancellations (4.62%) were close to Card and UPI. Wallet was highest (5.22%).
- 555 repeat Diabetes buyers placed no order in October 2026.

## SQL skills used
Joins, CTEs, subqueries, window functions (`LAG`, `DENSE_RANK`), aggregation, `HAVING` and date functions.

## Files
| File | Content |
|---|---|
| `tata1mg_analysis_queries.sql` | All 12 queries |
| `Tata_1mg_SQL_Project_v4.pdf` | Presentation with queries, outputs and insights |

## How to run
1. Load the `tata1mg_db.sql` dataset in MySQL 8.0 or later.
2. Open `tata1mg_analysis_queries.sql`.
3. Run the queries one at a time.

## Author
Sourabh Vaishnav | [GitHub](https://github.com/SourabhVaishnav71)
