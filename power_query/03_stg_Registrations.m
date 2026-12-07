// stg_Registrations — single staging query. Every dimension and the fact table reference it.
// Enable load: OFF
let
    // 1. Source (CSV from data.gov). Dates are parsed with the en-US culture below.
    Source   = Csv.Document(File.Contents(SourcePath), [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // 2. Drop low-value columns (mostly zeros / undocumented codes / contradicts Type)
    DropCols = Table.RemoveColumns(
        Promoted,
        {"Vehicle Weight", "Vehicle Declared Gross Weight", "Vehicle Recorded GVWR", "Vehicle Body", "Fuel Code"},
        MissingField.Ignore
    ),

    // 3. Explicit data types (never rely on auto-detect: Vehicle Model must stay text)
    Typed = Table.TransformColumnTypes(
        DropCols,
        {
            {"ID", type text},
            {"Vehicle Model", type text},
            {"Registration Start Date", type date},
            {"Registration Expiration Date", type date},
            {"Vehicle Year", Int64.Type}
        },
        "en-US"
    ),

    // 4. Trim and clean every text column
    TextCols = {"Plate Type", "Primary Customer City", "Primary Customer State", "Registration Usage",
                "Vehicle Type", "Vehicle Make", "Vehicle Model", "Primary Color", "Vehicle Name", "Type", "Vehicle Category"},
    Trimmed = Table.TransformColumns(
        Typed,
        List.Transform(TextCols, (c) => {c, each if _ = null then null else Text.Trim(Text.Clean(_)), type nullable text}),
        null,
        MissingField.Ignore
    ),

    // 5. Standardize Make with the mapping table (Text.Proper is NOT used: it turns BMW into "Bmw")
    MergedMake   = Table.NestedJoin(Trimmed, {"Vehicle Make"}, Map_Make, {"Raw"}, "MakeMap", JoinKind.LeftOuter),
    ExpandedMake = Table.ExpandTableColumn(MergedMake, "MakeMap", {"Clean"}, {"MakeClean"}),
    MakeFinal    = Table.AddColumn(ExpandedMake, "Make Final", each if [MakeClean] = null then [Vehicle Make] else [MakeClean], type text),
    DropMake     = Table.RemoveColumns(MakeFinal, {"Vehicle Make", "MakeClean"}),
    RenameMake   = Table.RenameColumns(DropMake, {{"Make Final", "Vehicle Make"}}),

    // 6. Geography: casing, two typo fixes, missing values → "Unknown"
    GeoCase = Table.TransformColumns(
        RenameMake,
        {
            {"Primary Customer City",  each if _ = null then null else Text.Proper(_), type nullable text},
            {"Primary Customer State", each if _ = null then null else Text.Upper(_),  type nullable text}
        }
    ),
    Typo1   = Table.ReplaceValue(GeoCase, "Wilminton",        "Wilmington",        Replacer.ReplaceText, {"Primary Customer City"}),
    Typo2   = Table.ReplaceValue(Typo1,   "Winchestr Center", "Winchester Center", Replacer.ReplaceText, {"Primary Customer City"}),
    Unknown = Table.ReplaceValue(Typo2, null, "Unknown", Replacer.ReplaceValue, {"Primary Customer City", "Primary Customer State"}),

    // 7. Remove exact duplicate records (by ID) — last, after trimming
    Deduped = Table.Distinct(Unknown, {"ID"})
in
    Deduped
