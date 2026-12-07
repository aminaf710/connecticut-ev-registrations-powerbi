// DimVehicle — grain: Make × Model × Name × Type (+ derived Model Family)
let
    Source   = stg_Registrations,
    Selected = Table.SelectColumns(Source, {"Vehicle Make", "Vehicle Model", "Vehicle Name", "Type"}),
    Distinct = Table.Distinct(Selected),

    // Model Family: first matching rule (same make, pattern contained in Vehicle Name)
    WithFamily = Table.AddColumn(
        Distinct,
        "Model Family",
        (r) =>
            let
                hit = Table.SelectRows(
                    Map_ModelFamily,
                    each [Make] = r[Vehicle Make]
                         and Text.Contains(r[Vehicle Name], [Pattern], Comparer.OrdinalIgnoreCase)
                )
            in
                if Table.IsEmpty(hit) then r[Vehicle Make] & " (other)" else hit{0}[Model Family],
        type text
    ),

    Keyed     = Table.AddIndexColumn(WithFamily, "VehicleKey", 1, 1, Int64.Type),
    Reordered = Table.ReorderColumns(Keyed, {"VehicleKey", "Vehicle Make", "Vehicle Model", "Vehicle Name", "Type", "Model Family"})
in
    Reordered
