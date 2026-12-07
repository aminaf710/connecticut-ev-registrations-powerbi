# ⚡ Connecticut EV Registrations — Power BI Report

![Power BI](https://img.shields.io/badge/Power%20BI-Report-F2C811?logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Measures-0F172A)
![Power Query](https://img.shields.io/badge/Power%20Query-M-2DD4BF)
![Data](https://img.shields.io/badge/Data-data.gov-blue)
![License](https://img.shields.io/badge/Code-MIT-green)

An end-to-end Power BI project built on **75,209 real, active electric-vehicle registrations** from the U.S. government's open data portal. It covers data cleaning in Power Query, a star-schema data model, DAX measures, and a six-page report designed to answer questions a manager would actually ask.

> **Data:** *Electric Vehicle Title and Registration Activity* — [data.gov](https://catalog.data.gov/dataset/electric-vehicle-title-and-registration-activity)
> **Snapshot:** active registrations as of **30 June 2026**; 97.7% of records have a Connecticut address.

![Overview page](docs/images/01_overview.png)

---

## Key findings

- **One model is 18% of the fleet.** The Tesla Model Y is 17.9% of all active registrations (13,450); Model Y + Model 3 together are 29.9%.
- **Plug-in hybrids are a third of the market.** BEV is 65.7% and PHEV 33.9%. Brands #2 and #3 are Toyota (9.0%) and Jeep (7.5%), driven by the RAV4 Prime and Wrangler 4xe. Four of the top 10 models are PHEVs.
- **The market is diversifying.** Tesla's share of each model-year cohort fell from ~49% (MY2018) to ~25% (MY2024–25), and the number of brands with active battery-electric registrations rose from 14 (MY2021) to 37 (MY2024).
- **Business plates are almost fully electric.** 99.0% of commercial-plate and 88.4% of combination-plate registrations are BEV, versus 64.8% for passenger plates. Electric trucks and vans went from 1.2% to 6.1% of a model year between MY2021 and MY2022.
- **Towns differ.** Across the 72 Connecticut towns with 300+ registrations, BEV share ranges from about 55% to 75%, and Tesla's share from about 25% to 49%.
- **Where the brands come from.** U.S. brands are 57.2% of registrations (81% BEV); Japanese 15.9% (35% BEV); German 11.3% (54%); Korean 8.8% (63%); Swedish 5.1% (29%).
- **A young fleet.** 78.8% of registrations are model year 2022 or newer; average age is about 3.1 years.

---

## Report pages

| # | Page | Question it answers |
|---|------|---------------------|
| 1 | **Overview** | How big is the market, who leads, and how electrified is it? |
| 2 | **Brands & Models** | Which brands and models lead, and is the market moving beyond Tesla? |
| 3 | **Geography** | How do towns differ, and what do out-of-state records represent? |
| 4 | **Fleet Profile** | What vehicle classes are on the road, how old are they, and who uses business plates? |
| 5 | **EV Spotlight** | What is the "typical" EV, and how do BEV and PHEV compare head to head? |
| 6 | **About the Data** | Where does the data come from, how was it prepared, and how should the numbers be read? |

| | | |
|---|---|---|
| ![Brands and models](docs/images/02_brands_models.png) | ![Geography](docs/images/03_geography.png) | ![Fleet profile](docs/images/04_fleet_profile.png) |
| ![EV Spotlight](docs/images/05_ev_spotlight.png) | ![About the data](docs/images/06_model.png) | |

---

## Data

| | |
|---|---|
| **Source** | [Electric Vehicle Title and Registration Activity — data.gov](https://catalog.data.gov/dataset/electric-vehicle-title-and-registration-activity) |
| **Rows × columns** | 75,211 × 20 raw → **75,209** after removing 2 exact duplicate records |
| **Grain** | One row = one active registration |
| **Registration start dates** | 7 Jul 2023 – 30 Jun 2026 |
| **Registration expiration dates** | 6 Jul 2026 – 29 Jun 2029 (all after the snapshot date) |
| **Geography** | City and state only; no owner names, no VIN |
| **Retrieved** | [month year — fill in] |

The raw file is **not** committed to this repository. See [`data/README.md`](data/README.md) for download instructions. The `.pbix` was built from an Excel export of the CSV (smaller file); the Power Query scripts here read the CSV, which is the recommended source.

---

## Data model

A star schema: **1 fact table + 6 dimensions**, all relationships one-to-many with single-direction filtering.

```mermaid
erDiagram
    DimDate ||--o{ FactRegistrations : "start date (active)"
    DimDate ||--o{ FactRegistrations : "expiration date (inactive)"
    DimVehicle ||--o{ FactRegistrations : VehicleKey
    DimVehicleType ||--o{ FactRegistrations : VehicleTypeKey
    DimRegistration ||--o{ FactRegistrations : RegistrationKey
    DimGeography ||--o{ FactRegistrations : GeographyKey
    DimColor ||--o{ FactRegistrations : ColorKey

    FactRegistrations {
        text ID
        date Registration_Start_Date
        date Registration_Expiration_Date
        int Vehicle_Year
        int VehicleKey FK
        int VehicleTypeKey FK
        int RegistrationKey FK
        int GeographyKey FK
        int ColorKey FK
    }
    DimVehicle {
        int VehicleKey PK
        text Vehicle_Make
        text Vehicle_Model
        text Vehicle_Name
        text Type
        text Model_Family
    }
```

![Star schema](docs/images/06_model.png)

More detail: [`docs/data_model.md`](docs/data_model.md) · [`docs/data_dictionary.md`](docs/data_dictionary.md)

---

## Data preparation (Power Query)

1. **One staging query** (`stg_Registrations`, load disabled). The fact table and every dimension are `Reference` queries of it, so cleaning logic lives in one place.
2. **Dropped 5 low-value columns:** three weight fields (85–88% zeros), a body-type field with 78 undocumented codes, and a fuel code that contradicts the powertrain type.
3. **Explicit data types.** `Vehicle Model` stays text — in the Excel export, Polestar models "2/3/4" had been converted to numbers.
4. **Standardized brand names** with a 13-row mapping table (e.g. `KIA → Kia`, `BMW. → BMW`). `Text.Proper` was deliberately *not* used because it turns BMW into "Bmw".
5. **Cleaned geography:** consistent casing, two typo fixes, and the 61 records with missing city/state labeled `Unknown` instead of dropped.
6. **Removed 2 exact duplicate records** (by `ID`).
7. **Surrogate integer keys** for every dimension, merged back into the fact table.
8. **Rule-based groupings:** `Model Family` (84-row mapping, ~95% of records matched), `Make Group`, `Brand Origin`, `Vehicle Group`.

Scripts: [`power_query/`](power_query/) · Mapping tables: [`data/mappings/`](data/mappings/) · Full list of issues and decisions: [`docs/data_quality_log.md`](docs/data_quality_log.md)

---

## DAX highlights

All measures live in a dedicated `_Measures` table: [`dax/measures.dax`](dax/measures.dax). A few patterns worth noting:

**Share inside a Top N visual.** `ALLSELECTED()` keeps the Top 10 filter, so Tesla would show ~42.8% instead of 34.6%. Removing only the filter on the visual's own column fixes it:

```dax
Make Share % =
DIVIDE (
    [Total Registrations],
    CALCULATE ( [Total Registrations], REMOVEFILTERS ( DimVehicle[Vehicle Make] ) )
)
```

**Respecting slicers while applying an extra condition.**

```dax
Recent Model Share % =
DIVIDE (
    CALCULATE ( [Total Registrations], KEEPFILTERS ( FactRegistrations[Vehicle Year] >= 2022 ) ),
    [Total Registrations]
)
```

**Dynamic "top item" cards** (they react to any slicer selection):

```dax
Top Make =
VAR _Top = TOPN ( 1, VALUES ( DimVehicle[Vehicle Make] ), [Total Registrations], DESC )
RETURN CONCATENATEX ( _Top, DimVehicle[Vehicle Make], ", " )
```

**Over/under-index versus the overall mix** (percentage points), used in the town × brand heatmap:

```dax
Brand Share Gap (pp) =
VAR _CityShare =
    DIVIDE (
        [Total Registrations],
        CALCULATE ( [Total Registrations], REMOVEFILTERS ( DimVehicle[Make Group] ) )
    )
VAR _AllShare =
    DIVIDE (
        CALCULATE ( [Total Registrations], REMOVEFILTERS ( DimGeography ) ),
        CALCULATE ( [Total Registrations], REMOVEFILTERS ( DimGeography ), REMOVEFILTERS ( DimVehicle[Make Group] ) )
    )
RETURN ( _CityShare - _AllShare ) * 100
```

---

## Reading the numbers: limitations

- **Snapshot, not sales.** Each row is an *active registration* on 30 June 2026. It is not a sale or a new vehicle.
- **Dates.** A registration start date is the start of the *current* registration cycle, so it can be a renewal. Trends therefore use **model year**. 2023 and 2026 are partial years, and model year 2026 is partial.
- **Powertrain.** `BEV` and `PHEV` come from the source `Type` field. Electric motorcycles (`BEMC`) and fuel-cell vehicles (3 records) are separate, so BEV + PHEV ≈ 99.6%.
- **Vehicle class is "as registered".** The same Tesla Model Y appears as `SUV` 11,309 times and `Passenger` 2,070 times, so those two classes are merged into "Car & SUV".
- **No per-capita view.** There is no population or county in the data; town counts are raw.
- **Out-of-state records (2.3%)** are concentrated at four addresses (Seattle, Tulsa, Estero, Wilmington — 76.5% of them) and look like corporate or leasing addresses. They are excluded from town comparisons. This is an interpretation, not something the data states.
- **Groupings are analyst-defined.** `Model Family`, `Make Group` and `Brand Origin` are rule-based; about 5% of records remain in "(other)". Brand origin means the brand's home country, not ownership or factory location.
- **"Business plates"** means any `Registration Usage` other than `Regular` (mostly "Combination"). The data does not say who owns them.
- **Not in the data:** price, range, battery size, charging.

---

## Repository structure

```
.
├── README.md
├── LICENSE
├── report/                    # .pbix and PDF export
├── docs/
│   ├── data_dictionary.md
│   ├── data_quality_log.md
│   ├── data_model.md
│   └── images/                # report screenshots + star schema
├── power_query/               # M scripts (parameters, staging, dimensions, fact, date)
├── dax/
│   ├── measures.dax
│   └── calculated_columns.dax
└── data/
    ├── README.md              # how to download the source data
    └── mappings/              # Map_Make.csv, Map_ModelFamily.csv
```

---

## How to reproduce

1. Download the CSV from the [data.gov dataset page](https://catalog.data.gov/dataset/electric-vehicle-title-and-registration-activity) and save it locally (see [`data/README.md`](data/README.md)).
2. Open `report/CT_EV_Registrations.pbix` in Power BI Desktop → **Transform data** → set the `SourcePath`, `MapMakePath` and `MapModelFamilyPath` parameters → **Close & Apply**.
3. Or rebuild from scratch: create the queries in [`power_query/`](power_query/) (in the order listed in the file names), add the calculated columns from [`dax/calculated_columns.dax`](dax/calculated_columns.dax), create a `_Measures` table, paste the measures from [`dax/measures.dax`](dax/measures.dax), and set the relationships described in [`docs/data_model.md`](docs/data_model.md).

---

## Skills demonstrated

Power Query (M) · Data cleaning and profiling · Dimensional modeling (star schema, surrogate keys, role-playing date dimension) · DAX (filter context, `CALCULATE`, `KEEPFILTERS`, `REMOVEFILTERS`, `TOPN`, iterators, `USERELATIONSHIP`) · Report design and storytelling · Documenting data quality and limitations

---

## License and data attribution

- **Code and documentation** in this repository: [MIT License](LICENSE).
- **Data:** the source dataset belongs to its publisher and is subject to the terms stated on its [data.gov page](https://catalog.data.gov/dataset/electric-vehicle-title-and-registration-activity). This repository does not redistribute the raw file.

## Author

**[Amin Afzali]** — [LinkedIn](https://www.linkedin.com/in/amin-afzali/) ·

*If you found this useful, a ⭐ on the repo is appreciated.*