// Map_Make — brand-name standardization table (Raw → Clean). Enable load: OFF
let
    Source   = Csv.Document(File.Contents(MapMakePath), [Delimiter = ",", Columns = 2, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed    = Table.TransformColumnTypes(Promoted, {{"Raw", type text}, {"Clean", type text}})
in
    Typed
