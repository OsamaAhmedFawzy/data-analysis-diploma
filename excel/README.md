# Car Sales Dashboard (Excel)

`Final_Project.xlsx` is a car sales workbook built in Excel: a raw sales table, two working sheets, pivot tables, and a one-page dashboard driven by slicers.

## Sheets

| Sheet | Rows | Columns | Contents |
| --- | ---: | ---: | --- |
| `Raw Data` | 23,906 | 16 | The sales table as delivered |
| `Car Sales` | 23,906 | 17 | Working sheet |
| `Car Sales Data Final` | 10,309 | 18 | The rows the dashboard counts |
| `Pivot Tabels` | | | Pivot tables behind the dashboard charts (sheet name spelled as it is in the file) |
| `Dashboard` | | | The dashboard page |

Row counts leave out the header row.

## Dashboard

![Car sales dashboard](car-sales-dashboard.png)

Five KPI cards (total sales, cars sold, average sale price, companies, dealers), a monthly sales trend, revenue by company, cars sold by company, the five best-selling models, and two donut charts for body style and colour. Four slicers filter the page by company, month, transmission and body style.

The dashboard counts the `Car Sales Data Final` sheet, so it reports 10,309 cars sold out of the 23,906 rows in `Raw Data`.
