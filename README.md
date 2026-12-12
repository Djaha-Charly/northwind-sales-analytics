# Northwind Traders | Sales Analytics

**Q1 1997 vs Q1 1998 — PostgreSQL · Python · Power BI**

Portfolio project by Charly William DJAHA YANKEP.

## Business objective

Explain the year-over-year change in net sales revenue, identify the categories and products contributing to growth, and separate price, pure volume, product mix, sales presence and discount effects. The analysis compares two equivalent calendar quarters (January–March), not full years.

## Key findings

| KPI | Q1 1997 | Q1 1998 | YoY |
| --- | ---: | ---: | ---: |
| Net revenue | 138,288.93 | 298,491.55 | +115.85% |
| Orders | 92 | 182 | +97.83% |
| Average order value | 1,503.14 | 1,640.06 | +9.11% |
| Units sold | 6,303 | 10,646 | +68.90% |
| Distinct products sold | 69 | 74 | +5 products |

Net revenue grew by **160,202.63**. All eight categories grew. Beverages contributed 33.84% of the increase, and Seafood had the highest relative growth (+370.78%). Together they accounted for 50.75% of net revenue growth. Pure volume and price were the largest positive accounting effects; higher absolute discounts reduced net growth.

## Data provenance and Microsoft reference validation

The original source is Microsoft's [Northwind sample database](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs). The official [`instnwnd.sql` script](https://github.com/microsoft/sql-server-samples/blob/master/samples/databases/northwind-pubs/instnwnd.sql) is published in Microsoft's SQL Server Samples repository, which provides a [MIT license](https://github.com/microsoft/sql-server-samples/blob/master/license.txt).

On 12 December 2026, a Python comparison matched all four CSVs against the downloaded Microsoft script by primary key, normalizing date and numeric formats.

| Table | Matched rows | Differences |
| --- | ---: | --- |
| orders | 830 | Commas omitted in 176 shipping addresses |
| order_details | 2,155 | None |
| products | 77 | None |
| categories | 8 | Commas omitted in 4 descriptions; 8 image fields truncated |

There were no missing, extra or duplicate keys. Transaction prices, quantities, discounts, order dates, product and category keys, and the quarterly revenue calculations matched. The identified differences do not affect the sales KPIs. The CSVs are a verified derivative of the original Northwind data, not a byte-for-byte official export; their immediate download source is not documented here. The Microsoft copyright and MIT license notices are retained in [01_Data_raw/MICROSOFT_LICENSE.txt](01_Data_raw/MICROSOFT_LICENSE.txt).

The Microsoft SQL script is linked above as a separate reference and is not required to run the PostgreSQL analysis. It must not be executed against the project's PostgreSQL database.

## Analytical workflow

```mermaid
flowchart LR
  A[Four source CSVs] --> B[PostgreSQL raw schema]
  B --> C[Typed clean schema]
  C --> D[analytics.sales view]
  C --> E[Python quality checks]
  D --> F[SQL KPI analysis]
  D --> G[Power BI dashboard]
```

The raw layer preserves all 3,070 source records. The clean layer selects 12 mission-relevant fields from 33 source fields, with typed keys and referential integrity constraints. The sales view has 2,155 rows at order-line grain (order ID, product ID). Transaction prices come from order details, not the current catalog price.

| Source | Rows |
| --- | ---: |
| categories.csv | 8 |
| products.csv | 77 |
| orders.csv | 830 |
| order_details.csv | 2,155 |

## Project layout

| Folder | Contents |
| --- | --- |
| 01_Data_raw | Four source CSVs and Microsoft data attribution/license |
| 03_SQL_PostgreSQL | Five SQL scripts: raw tables, quality, cleaning, modeling, KPIs |
| 04_Python | Statistical data quality notebook |
| 05_PowerBI | Power BI report and three dashboard screenshots |
| 06_Report_et_livrables | [Italian PDF](06_Report_et_livrables/Northwind_Management_Report_Q1_1997_vs_Q1_1998_IT.pdf) and [English PDF](06_Report_et_livrables/Northwind_Management_Report_Q1_1997_vs_Q1_1998_EN.pdf) |

## Dashboard

![Executive overview](05_PowerBI/01_Executive_Overview.png)

[Product and category dashboard](05_PowerBI/02_Product_Category_Performance.webp) · [Revenue growth bridge](05_PowerBI/03_Revenue_Growth_Analysis.webp)

1. **Executive Overview:** net revenue, orders, average order value, units and category growth.
2. **Product & Category Performance:** period comparison, revenue share, growth contribution, product/category filters and expandable matrix. Shares and contribution use overall totals as the denominator, even when a category is selected.
3. **Revenue Growth Analysis:** waterfall bridge, reconciliation and the distribution of catalog products by sales presence.

The Power BI report is a fixed Q1 1997 vs Q1 1998 analytical case study.

## Methodology

Gross revenue = transaction unit price × quantity. Discount amount = gross revenue × discount fraction. Net revenue = gross revenue − discount amount. Orders are distinct order IDs; average order value is net revenue divided by distinct orders. YoY growth = change / prior-period value; category contribution = category net revenue change / total net revenue change. Revenue share = category net revenue / total net revenue for that quarter. A zero denominator is undefined.

For each product sold in both periods, let q0, q1 be units and p0, p1 be quantity-weighted transaction prices (gross revenue / units). The gross revenue bridge uses:

- Price: sum of (p1 − p0) × q1.
- Combined volume: sum of (q1 − q0) × p0.
- Pure volume: change in total comparable-product units × prior comparable-product aggregate weighted price.
- Mix: combined volume minus pure volume.
- Entry: current-period gross revenue for products sold only in the current quarter.
- Exit: negative prior-period gross revenue for products sold only in the prior quarter.
- Discount: prior-period total discount amount minus current-period total discount amount, across all products.

| Bridge component | Amount |
| --- | ---: |
| Price | +58,894.12 |
| Pure volume | +91,316.71 |
| Mix | −964.21 |
| Entry | +21,217.00 |
| Exit | −3,101.40 |
| Gross growth | +167,362.22 |
| Discount | −7,159.59 |
| **Net growth** | **+160,202.63** |

The 77 catalog products comprise 67 comparable, 7 entry, 2 exit, and 1 not sold in either quarter. Entry/exit refer to sales presence, not necessarily catalog launches/discontinuations. Effects are accounting allocations, not causal estimates. Calculate at full precision before rounding; subtracting displayed period totals can differ from the displayed growth by 0.01.

## Reproduce the analysis locally

Prerequisites: PostgreSQL 16 or later with psql, Python with Jupyter, and Power BI Desktop (Windows). The SQL scripts were successfully tested on PostgreSQL 16.16 and 17.12. Use a new empty database to avoid duplicate inserts. The commands below assume a terminal at the project root and PostgreSQL on port 5433 (adjust if your installation differs). Do not commit credentials.

```bash
createdb -h localhost -p 5433 -U postgres northwind_analytics
psql -h localhost -p 5433 -U postgres -d northwind_analytics -v ON_ERROR_STOP=1 -f 03_SQL_PostgreSQL/01_create_raw_tables.sql
```

Connect to that database with `psql -h localhost -p 5433 -U postgres -d northwind_analytics -v ON_ERROR_STOP=1` and run the following client-side imports. CSV headers match the raw table column order. Keep the original text values, including literal NULL markers, for the quality checks.

```sql
\copy raw.categories FROM '01_Data_raw/categories.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.products FROM '01_Data_raw/products.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.orders FROM '01_Data_raw/orders.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.order_details FROM '01_Data_raw/order_details.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\i 03_SQL_PostgreSQL/02_data_quality.sql
\i 03_SQL_PostgreSQL/03_data_cleaning.sql
\i 03_SQL_PostgreSQL/04_data_modeling.sql
\i 03_SQL_PostgreSQL/05_kpi_analysis.sql
```

Review the diagnostic queries before proceeding; they are part of the analysis rather than an automated test suite. For reruns use a separate empty database rather than re-importing into existing tables.

For the notebook, install dependencies in a virtual environment:

```bash
python -m pip install pandas numpy matplotlib seaborn sqlalchemy psycopg2-binary jupyter
jupyter notebook 04_Python/01_statistical_data_quality.ipynb
```

Adjust the notebook's local database connection parameters if required. Enter the password when prompted and run all cells. For Power BI, open the PBIX, inspect its data source settings, update paths/server/database or credentials if required, refresh and check the dashboard against the reference KPIs.

## Validation and limitations

The original SQL comments document quality and reconciliation checks; the notebook contains saved outputs. A separate decimal-arithmetic calculation from the four CSVs confirmed the headline periods, order and unit counts, product coverage, eight category movements and all six bridge effects. Full PostgreSQL execution, fresh notebook execution and Power BI refresh on a new installation remain to be tested before claiming full end-to-end reproducibility.

The Northwind sample dataset is an illustrative business case, not evidence about a current company. Only two quarters are compared; costs, margins and customer behavior are outside the scope. Monetary amounts are displayed without asserting a currency because the project does not establish one. The original Microsoft source has been verified as described above; retain applicable license and copyright notices before publishing source material.


