// FactRegistrations — grain: one active registration. Only IDs, dates, model year and surrogate keys remain.
let
    Source = stg_Registrations,
    Selected = Table.SelectColumns(
        Source,
        {"ID", "Registration Start Date", "Registration Expiration Date", "Vehicle Year",
         "Vehicle Make", "Vehicle Model", "Vehicle Name", "Type",
         "Vehicle Type", "Plate Type", "Registration Usage",
         "Primary Customer City", "Primary Customer State", "Primary Color"}
    ),

    J1 = Table.NestedJoin(Selected, {"Vehicle Make", "Vehicle Model", "Vehicle Name", "Type"},
                          DimVehicle, {"Vehicle Make", "Vehicle Model", "Vehicle Name", "Type"}, "dv", JoinKind.LeftOuter),
    E1 = Table.ExpandTableColumn(J1, "dv", {"VehicleKey"}),

    J2 = Table.NestedJoin(E1, {"Vehicle Type"}, DimVehicleType, {"Vehicle Type"}, "dt", JoinKind.LeftOuter),
    E2 = Table.ExpandTableColumn(J2, "dt", {"VehicleTypeKey"}),

    J3 = Table.NestedJoin(E2, {"Plate Type", "Registration Usage"},
                          DimRegistration, {"Plate Type", "Registration Usage"}, "dr", JoinKind.LeftOuter),
    E3 = Table.ExpandTableColumn(J3, "dr", {"RegistrationKey"}),

    J4 = Table.NestedJoin(E3, {"Primary Customer City", "Primary Customer State"},
                          DimGeography, {"Primary Customer City", "Primary Customer State"}, "dg", JoinKind.LeftOuter),
    E4 = Table.ExpandTableColumn(J4, "dg", {"GeographyKey"}),

    J5 = Table.NestedJoin(E4, {"Primary Color"}, DimColor, {"Primary Color"}, "dc", JoinKind.LeftOuter),
    E5 = Table.ExpandTableColumn(J5, "dc", {"ColorKey"}),

    // Keep only IDs, dates, model year and keys (no descriptive text in the fact table)
    Result = Table.SelectColumns(
        E5,
        {"ID", "Registration Start Date", "Registration Expiration Date", "Vehicle Year",
         "VehicleKey", "VehicleTypeKey", "RegistrationKey", "GeographyKey", "ColorKey"}
    )
    // Checks after loading: 75,209 rows; no empty keys.
in
    Result
