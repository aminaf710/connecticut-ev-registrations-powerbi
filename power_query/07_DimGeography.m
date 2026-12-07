// DimGeography — city × state (missing values already labeled "Unknown" in staging)
let
    Source    = stg_Registrations,
    Selected  = Table.SelectColumns(Source, {"Primary Customer City", "Primary Customer State"}),
    Distinct  = Table.Distinct(Selected),
    Keyed     = Table.AddIndexColumn(Distinct, "GeographyKey", 1, 1, Int64.Type),
    Reordered = Table.ReorderColumns(Keyed, {"GeographyKey", "Primary Customer City", "Primary Customer State"})
in
    Reordered
