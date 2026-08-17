# UK Housing Market — Project Notes

**Project by:** Dan Prangate
**Started:** July 2026
**Goal:** SQL + Power BI portfolio project demonstrating regional housing market analysis, aimed at finance-sector roles (fintech, insurance, wealth management).

---

## Data Source

- **HM Land Registry Price Paid Data**
  gov.uk/government/statistical-data-sets/price-paid-data-downloads
- Downloaded **yearly files** for **2023, 2024, 2025** (not the full 1995–present file, to keep scope manageable)

## Scope Decisions

- **Counties selected:** Greater London, Greater Manchester, West Midlands, West Yorkshire
  - Chosen for regional variety (South/North, capital vs. major regional cities) while keeping total row count manageable for a portfolio project
- **Why not all of England & Wales:** full yearly files are 800k–1M+ rows each; filtering to 4 counties keeps the dataset realistic in size (~635k rows across 3 years) without losing analytical value

## Data Cleaning Steps

1. Downloaded 3 yearly CSVs (2023, 2024, 2025), no header row by default
2. Filtered each file to the 4 target counties in Excel (Data → Filter on `county` column)
3. Pasted filtered results as values into a new sheet (removes hidden/filtered rows, keeps only what's needed)
4. Checked `record_status` column — all rows were status `A` (Addition), so no corrections/deletions to remove
5. Added the 16 standard Price Paid Data column headers manually (see schema below)
6. Found and removed 1 stray out-of-scope row in each of the 2024 file (Norfolk) and 2025 file (Oxfordshire) — leftover from the Excel filter step
7. Verified: no duplicate `transaction_id` values, consistent date formatting, consistent field count across all rows in each file

## Row Counts (post-cleaning)

| County | 2023 | 2024 | 2025 |
|---|---|---|---|
| Greater London | 96,411 | 106,341 | 100,841 |
| Greater Manchester | 39,835 | 43,239 | 42,248 |
| West Midlands | 31,828 | 34,438 | 34,287 |
| West Yorkshire | 33,492 | 36,419 | 35,422 |
| **Total** | **201,566** | **220,437** | **212,798** |

**Grand total: 634,801 rows**

## MySQL Setup

- Database: `uk_housing` (kept fully separate from `fc26_project`)
- Table: `price_paid`, with `transaction_id` as `PRIMARY KEY` (protects against accidental duplicate imports)
- Data loaded using `LOAD DATA INFILE` (much faster than the Table Data Import Wizard for 200k+ row files — wizard was also creating a wrongly-typed new table instead of inserting into the existing one)
- Files placed in MySQL's `secure_file_priv` directory (`C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/`) before loading
- Dates converted from text (`M/D/YYYY H:MM`) to proper `DATETIME` using `STR_TO_DATE` during import

## Analysis Decisions

- **Price filter applied for analysis:** `WHERE price BETWEEN 10000 AND 5000000`
  - **Floor (£10k):** excludes nominal/gift transfers between family members or corporate restructuring (raw data had sales as low as £1)
  - **Ceiling (£5m):** excludes ultra-luxury outliers and likely data errors (raw data had a max of £793m in one row, which is clearly not a genuine single-property sale) that would distort averages and break Power BI chart scaling

## Findings So Far

- *(to fill in as analysis develops)*

## Still To Do

- YoY % price change by county
- Property type breakdown (detached/semi/terraced/flat/other)
- Top/bottom performing postcode districts
- New build vs. established property price comparison
- Power BI dashboard build
