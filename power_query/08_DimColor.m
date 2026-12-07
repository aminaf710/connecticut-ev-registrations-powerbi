// DimColor
let
    Source    = stg_Registrations,
    Selected  = Table.SelectColumns(Source, {"Primary Color"}),
    Distinct  = Table.Distinct(Selected),
    Keyed     = Table.AddIndexColumn(Distinct, "ColorKey", 1, 1, Int64.Type),
    Reordered = Table.ReorderColumns(Keyed, {"ColorKey", "Primary Color"})
in
    Reordered
