# Data

The raw data is **not** stored in this repository.

## Download

1. Open the dataset page: https://catalog.data.gov/dataset/electric-vehicle-title-and-registration-activity
2. Download the **CSV** resource.
3. Save it locally (for example `data/raw/ev_registrations.csv`). The `data/raw/` folder is git-ignored.
4. Check the dataset page for its license and update frequency before reusing the data.

## Expected columns (20)

`ID`, `Plate Type`, `Primary Customer City`, `Primary Customer State`, `Registration Start Date`,
`Registration Expiration Date`, `Registration Usage`, `Vehicle Type`, `Vehicle Weight`, `Vehicle Year`,
`Vehicle Make`, `Vehicle Model`, `Vehicle Body`, `Primary Color`, `Vehicle Declared Gross Weight`,
`Fuel Code`, `Vehicle Recorded GVWR`, `Vehicle Name`, `Type`, `Vehicle Category`

If the published file has a different layout, the Power Query scripts select columns by **name**, so
only renamed or missing columns need attention.

## Notes on the file used in this project

- Retrieved: [month year — fill in]
- The `.pbix` was built from an Excel (`.xlsx`) export of the CSV to keep the file small.
  For new work, use the CSV: it is lighter to read and does not auto-convert values
  (in the Excel export, Polestar models "2", "3", "4" had become numbers).
- The dataset is a snapshot of **active registrations as of 30 June 2026**:
  start dates run from 2023-07-07 to 2026-06-30 and every expiration date is after 2026-06-30.

## Mapping tables (included)

| File | Purpose | Rows |
|---|---|---|
| `mappings/Map_Make.csv` | Standardizes brand-name variants (`KIA → Kia`, `BMW. → BMW`, ...) | 13 |
| `mappings/Map_ModelFamily.csv` | Groups trim-level vehicle names into model families (match on make + text pattern, first match by `Priority` wins) | 84 |
