# UK Housing Market — SQL Analysis

End-to-end SQL project analysing HM Land Registry Price Paid Data to uncover
regional housing market trends across four major UK counties.

## Data Source
HM Land Registry Price Paid Data (gov.uk/government/statistical-data-sets/price-paid-data-downloads)
- Years: 2023, 2024, 2025
- Counties: Greater London, Greater Manchester, West Midlands, West Yorkshire
- 634,801 cleaned property transactions after filtering

## What This Project Covers
- Data cleaning and preparation (Excel + SQL)
- MySQL database design and bulk import via `LOAD DATA INFILE`
- Regional price trend analysis by county and year
- Year-on-year % price change using CTEs and window functions (`LAG`)
- Property type price breakdown (Detached, Semi-Detached, Terraced, Flat, Other)
- Top/bottom performing postcode districts by growth
- New-build vs. established property price comparison

## Key Findings
- Greater London average prices declined **-2.1% YoY** (2024→2025), while
  regional cities like **Bury (+10.7%)** and **Calderdale (+10.4%)** saw strong growth
- New-build properties command a consistent **~10-12% price premium** over
  established properties across all four counties
- Detached homes in Greater London average **£1.12M** vs. **£539K** for flats —
  the widest property-type price gap of any county

## Files
- `houseproject.sql` — full SQL script (schema, imports, analysis queries)
- `UK_Housing_Project_Notes.md` — data cleaning decisions, methodology, and findings log

## Tools
MySQL Workbench, Excel (data cleaning)

## Related
See the companion [Power BI Dashboard](https://github.com/DanPrangate/uk-housing-powerbi-dashboard)
built on top of this analysis.
