// DimRegistration — plate type × usage
let
    Source    = stg_Registrations,
    Selected  = Table.SelectColumns(Source, {"Plate Type", "Registration Usage"}),
    Distinct  = Table.Distinct(Selected),
    Keyed     = Table.AddIndexColumn(Distinct, "RegistrationKey", 1, 1, Int64.Type),
    Reordered = Table.ReorderColumns(Keyed, {"RegistrationKey", "Plate Type", "Registration Usage"})
in
    Reordered
