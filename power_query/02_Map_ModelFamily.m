// Map_ModelFamily — rule table: same make + text pattern found in Vehicle Name → Model Family.
// The first matching row by Priority wins. Enable load: OFF
let
    Source   = Csv.Document(File.Contents(MapModelFamilyPath), [Delimiter = ",", Columns = 4, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed    = Table.TransformColumnTypes(Promoted, {{"Priority", Int64.Type}, {"Make", type text}, {"Pattern", type text}, {"Model Family", type text}}),
    Sorted   = Table.Sort(Typed, {{"Priority", Order.Ascending}})
in
    Sorted
