// DimVehicleType — vehicle class as registered
let
    Source    = stg_Registrations,
    Selected  = Table.SelectColumns(Source, {"Vehicle Type"}),
    Distinct  = Table.Distinct(Selected),
    Keyed     = Table.AddIndexColumn(Distinct, "VehicleTypeKey", 1, 1, Int64.Type),
    Reordered = Table.ReorderColumns(Keyed, {"VehicleTypeKey", "Vehicle Type"})
in
    Reordered
