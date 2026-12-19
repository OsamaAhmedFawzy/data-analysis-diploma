# Amazon Sales Analysis (SQL Server)

A flat sales file taken through cleaning, validation and normalisation into three related tables, then a reporting view and an analysis script. Written for SQL Server and run in SQL Server Management Studio.

## Files

| File | What it does |
| --- | --- |
| `amazon.csv` | Working set: 101,500 rows, 20 columns, 100,000 distinct orders. Holds the data problems the scripts fix. |
| `amazon_clean.csv` | Cleaned output: 100,000 rows, one row per order, categories and payment methods normalised, no negative quantities. |
| `01-data-cleaning.sql` | Cleans the `Amazon_Data` table: trims text and upper-cases `Category` and `PaymentMethod`, turns negative quantities positive, replaces unparseable dates with a default date, fills missing values, replaces missing unit prices with the column average, removes duplicate rows, divides unit prices above 5,000 by 100 as an outlier fix, and rounds the money columns. |
| `02-data-validation.sql` | Checks after cleaning: row count, duplicate `OrderID`s, quantities and prices at or below zero, discounts outside 0 to 1, NULLs in key columns, and counts by order status. |
| `03-data-normalization.sql` | Creates `Customers`, `Products` and `Orders` with primary keys, fills them from `Amazon_Data`, and adds the two foreign keys. |
| `04-orders-view.sql` | Creates `vw_Amazon_Sales_Dashboard`, joining orders to customers and products. |
| `05-data-analysis.sql` | KPIs, revenue and orders by year and by month, the best month of each year with `ROW_NUMBER`, revenue by category and by category and year, the top product in each category with `ROW_NUMBER`, the top ten products by units and by revenue, a `RANK` of products by revenue, top brands, top customers, customers spending above the average customer, revenue by country, city, state and seller, order status rates, and payment methods. |
| `06-data-display.sql` | Shows the table and its row count. |
| `erd.png` | Entity relationship diagram for the three tables. |
| `amazon-sales-dashboard.jpg` | The Power BI dashboard built on the result. |

## Schema

![Entity relationship diagram](erd.png)

`Customers` (CustomerID primary key, CustomerName), `Products` (ProductID primary key, ProductName, Category, Brand) and `Orders` (OrderID primary key, CustomerID and ProductID as foreign keys, order date, quantity, price, discount, tax, shipping, total, payment method, status, city, state, country, seller).

## Correction made to the normalisation script

`03-data-normalization.sql` declared `ProductID` as `MONEY` in both `Products` and `Orders`, but the product IDs in the data are text (`P00014`). Both declarations are now `NVARCHAR(50)`, so the foreign key matches and the IDs load. Those two lines are the only change to that file.

## Running it

Import `amazon.csv` into SQL Server as `dbo.Amazon_Data`. The CSV header matches the column names the scripts use. Then run the scripts in numbered order.
