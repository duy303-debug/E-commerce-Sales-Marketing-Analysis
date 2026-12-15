# E-commerce Sales & Marketing Analysis (Fuzzy Factory)

## Project Overview

This project analyzes the transaction and website data of Fuzzy Factory, an online toy store, to understand sales performance, marketing effectiveness, and the customer purchase journey.

Raw CSV files are cleaned in Python, reshaped into a star-schema-style model in SQL Server, analyzed with SQL, and presented in a 3-page Power BI dashboard.

## Business Objectives

- Track revenue, profit, orders, average order value (AOV), and profit margin, including Month-over-Month (MoM) growth.
- Evaluate product performance by revenue, profit, and volume.
- Identify which traffic sources, campaigns, and devices bring the most sessions and the best conversion.
- Compare landing page performance.
- Analyze the purchase funnel from landing page to order confirmation, by device.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| Python (Pandas, Matplotlib) | Data cleaning, EDA, and data reshaping |
| SQLAlchemy & pyodbc | Loading data into SQL Server |
| SQL Server (T-SQL) | Data model, CTEs, window functions, business analysis |
| Power BI & DAX | Data model, measures, and interactive dashboard |
| Git & GitHub | Version control |

## Dataset

**Fuzzy Factory (Toy Store E-Commerce)** from [Maven Analytics](https://mavenanalytics.io/data-playground), covering March 2012 to March 2015.

| Raw table | Rows | Description |
|---|---|---|
| orders | 32,313 | One row per order |
| order_items | 40,025 | One row per item in an order |
| order_item_refunds | 1,731 | One row per refunded item |
| products | 4 | Product catalog |
| website_sessions | 472,871 | One row per website session |
| website_pageviews | 1,188,124 | One row per page view |

Raw CSV files are **not stored in this repository** because of their size. See [How to Reproduce](#how-to-reproduce).

## Data Model

The raw tables were reshaped into six tables in the SQL Server database `fuzzy`:

| Table | Type | Grain |
|---|---|---|
| fact_order | Fact | One row per order |
| fact_order_item | Fact | One row per ordered item |
| fact_refund | Fact | One row per refunded item |
| fact_session | Fact | One row per website session |
| fact_pageview | Fact | One row per page view |
| dim_product | Dimension | One row per product |

A `dim_date` table is added in the Power BI model for time analysis. Tables are linked through shared keys (`order_id`, `website_session_id`, `product_id`, and dates).

<img width="1607" height="987" alt="image" src="https://github.com/user-attachments/assets/a5417dba-b1ee-4046-802c-9ab4faaf69b5" />


## Project Workflow

### 1. Data Cleaning & EDA – Python

Notebook: [`notebook/data_cleaning_eda.ipynb`](notebook/data_cleaning_eda.ipynb)

- Loaded the six raw CSV files and checked duplicates (none found).
- Checked missing values: 83,328 sessions have no UTM data and 39,917 have no referrer.
- Filled missing `utm_source` with `direct/organic` and `utm_campaign` with `no_campaign`.
- Explored monthly revenue, orders, and AOV with line charts.
- Reshaped the raw tables into the six model tables, standardizing column names (for example `created_at` became `order_date`, `session_date`, and so on, and `items_purchased` became `quantity`).

### 2. Database Loading – SQL Server

- Created the `fuzzy` database and tables with [`sql/create_database.sql`](sql/create_database.sql).
- Loaded all tables from Python using SQLAlchemy and pyodbc (about 1.7 million rows in total).

### 3. Business Analysis – SQL

Queries: [`sql/analyst_queries.sql`](sql/analyst_queries.sql)

| Business Question | Technique |
|---|---|
| What are the overall KPIs (revenue, orders, sessions, AOV, margin)? | Aggregation with joins |
| How does revenue change month over month? | `LAG()` window function |
| Which products generate the most revenue and profit? | Join and aggregation |
| Where do visitors drop off in the purchase funnel? | Session-level flags with `MAX(CASE WHEN)` |
| Which traffic sources and campaigns generate the most sessions? | Aggregation |
| Which sources, campaigns, and devices convert best? | Conversion rate with `LEFT JOIN` |
| How do the landing pages perform? | `ROW_NUMBER()` to find each session's first page |

### 4. Dashboard – Power BI

Built a 3-page interactive dashboard ([`powerbi/dashboard.pbix`](powerbi/dashboard.pbix)) with DAX measures for Revenue, Profit, Profit Margin, Orders, AOV, Conversion Rate, Cancellation Rate, and Total Sessions.

## Dashboard Preview

### 1. Overview

KPI cards, monthly revenue and profit trends, monthly order trends, and revenue and orders by product, with date slicers.

<img width="1782" height="986" alt="image" src="https://github.com/user-attachments/assets/25bf159a-4c0c-4bb8-bd1b-d5ef47b3c461" />


### 2. Marketing Analysis

Sessions by traffic source, conversion rate by campaign, landing page performance, and a campaign performance summary.

<img width="1782" height="995" alt="image" src="https://github.com/user-attachments/assets/0fc88ebc-d0c6-45ca-aadb-4afd684bc257" />


### 3. Website & Funnel Analysis

Mobile and desktop purchase funnels and revenue by device.

<img width="1812" height="1012" alt="image" src="https://github.com/user-attachments/assets/05963600-18af-4333-b269-aa399cc25e9f" />


## Key Findings

### 1. Growth and Seasonality
* Monthly revenue grew from roughly $3K in March 2012 to a peak of about $145K in December 2014, more than a 40-fold increase.
* Revenue peaks every November and December, showing strong holiday seasonality.
* The drop in the final month (March 2015) appears to reflect an incomplete month rather than a real decline.

### 2. Product Performance
* **The Original Mr. Fuzzy** generates the highest revenue (just over $1.2M out of ~$1.94M total, or ~62% of total revenue) and leads in orders (~24.6K out of 32K total).
* Highest profit and profit margin by product.

### 3. Marketing
* **gsearch** is the traffic source with the most sessions (~313K sessions, accounting for the vast majority of traffic ahead of `direct/organic` ~82K, `bsearch` ~61K, and `socialbook` ~11K.
* **brand** has the highest conversion rate among campaigns at **7.8%** (followed by `no_campaign` at **7.3%** and `nonbrand` at **6.7%**), while **nonbrand** drives the highest volume with **22,640 orders** and **$1,349,977.69** in revenue.
* Mobile vs. desktop conversion rate: Desktop achieves a **8.5%** funnel completion rate (`home_page` to `purchase`) compared to **3.1%** on Mobile.

### 4. Funnel and Landing Pages
* The largest drop-off in both funnels occurs between **`product_detail` and `cart`**: Mobile drops from **32.23%** to **13.57%** (a **-18.66 percentage point** drop), while Desktop drops from **49.91%** to **22.98%** (a **-26.93 percentage point** drop); overall, Mobile trails Desktop across every step from `products_page` (47.25% vs. 58.81%) down to `purchase` (3.09% vs. 8.50%).
* Among tracked landing pages, **`/lander-5`** has the highest conversion rate at **10.20%** (6,930 orders / 68,166 sessions), while **`/lander-2`** leads in total orders with **10,128 orders** at a **7.70%** conversion rate.

## Business Recommendations

1. **Prepare for the holiday peak.** Build inventory and campaigns ahead of November and December every year.
2. **Shift budget toward high-converting sources and campaigns.** Prioritize **brand** (7.8% conversion rate) and **nonbrand** (largest revenue and order driver at $1.35M and 22,640 orders), while auditing lower-performing segments such as **pilot** (1.1% conversion rate) and **`/lander-3`** (3.40% conversion rate).
3. **Fix the biggest funnel drop-off.** Focus on the **`product_detail` to `cart`** step and **`cart` to `shipping`** step, and close the conversion gap between **mobile** (3.1% purchase rate; $0.27M / 14.07% revenue) and **desktop** (8.5% purchase rate; $1.67M / 85.93% revenue).
4. **Roll out the best landing page and keep testing.** Scale winning landing page patterns like **`/lander-5`** (10.20% conversion rate) and compare new pages over the same time window as the control.
```[cite: 1, 2, 3, 4]


## Repository Structure

```text
E-commerce-Sales-Marketing-Analysis/
│
├── dataset/             # raw CSV files (download separately, not tracked)
│
├── notebook/
│   └── data_cleaning_eda.ipynb
│
├── sql/
│   ├── create_database.sql
│   └── analyst_queries.sql
│
├── powerbi/
│   └── dashboard.pbix
│
│
└── README.md
```

## How to Reproduce

**Requirements:** Python 3.9+ with `pandas`, `matplotlib`, `sqlalchemy`, `pyodbc`; SQL Server (the notebook uses `localhost\SQLEXPRESS` with ODBC Driver 17, so adjust the connection string to your setup); Power BI Desktop.

1. Download the dataset and place the six CSV files in `dataset/`.
2. Run `sql/create_database.sql` in SQL Server.
3. Run `notebook/data_cleaning_eda.ipynb` from inside the `notebook/` folder to clean the data and load the tables.
4. Run the queries in `sql/analyst_queries.sql`.
5. Open `powerbi/dashboard.pbix` in Power BI Desktop (the data is embedded).
