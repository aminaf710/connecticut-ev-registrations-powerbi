# Parameters

Create three **text parameters** in Power Query (Home → Manage Parameters → New Parameter):

| Name | Type | Example value |
|---|---|---|
| `SourcePath` | Text | `C:\data\ev_registrations.csv` |
| `MapMakePath` | Text | `C:\repo\data\mappings\Map_Make.csv` |
| `MapModelFamilyPath` | Text | `C:\repo\data\mappings\Map_ModelFamily.csv` |

Query order to create (each file in this folder is one query; the file name shows the dependency order):

```
01_Map_Make.m
02_Map_ModelFamily.m
03_stg_Registrations.m      (Enable load: OFF)
04_DimVehicle.m
05_DimVehicleType.m
06_DimRegistration.m
07_DimGeography.m
08_DimColor.m
09_DimDate.m
10_FactRegistrations.m
```

Disable "Enable load" on `Map_Make`, `Map_ModelFamily` and `stg_Registrations`.

> These scripts are a documented reference implementation of the steps used in the report.
> If you rebuild the model, compare row counts with `docs/data_model.md`
> (fact = 75,209 rows, no empty surrogate keys).
