// DimDate — continuous calendar covering both start dates (2023) and expiration dates (up to mid-2029).
// Mark as date table in the model (column: Date). Turn "Auto date/time" OFF in Power BI options.
let
    FirstDate = #date(2023, 1, 1),
    LastDate  = #date(2029, 12, 31),
    DataStart = #date(2023, 7, 7),
    DataEnd   = #date(2026, 6, 30),
    Dates = List.Dates(FirstDate, Duration.Days(LastDate - FirstDate) + 1, #duration(1, 0, 0, 0)),
    Base  = Table.FromList(Dates, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
    Typed = Table.TransformColumnTypes(Base, {{"Date", type date}}),
    AddYear  = Table.AddColumn(Typed, "Year", each Date.Year([Date]), Int64.Type),
    AddQtr   = Table.AddColumn(AddYear, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text),
    AddMNum  = Table.AddColumn(AddQtr, "Month Number", each Date.Month([Date]), Int64.Type),
    AddMonth = Table.AddColumn(AddMNum, "Month", each Date.ToText([Date], "MMM", "en-US"), type text),
    AddYM    = Table.AddColumn(AddMonth, "Year-Month", each Date.ToText([Date], "yyyy-MM"), type text),
    AddFlag  = Table.AddColumn(
        AddYM,
        "Is Complete Data Year",
        each if Date.StartOfYear([Date]) >= DataStart and Date.EndOfYear([Date]) <= DataEnd then "Yes" else "No",
        type text
    )
in
    AddFlag
