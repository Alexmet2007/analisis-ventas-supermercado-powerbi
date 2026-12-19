let
    Origen = Excel.Workbook(File.Contents("RUTA_LOCAL\data\Merx_Data_COMPLETO.xlsx"), null, true),
    Transacciones_Sheet = Origen{[Item="Transacciones",Kind="Sheet"]}[Data],
    #"Encabezados promovidos" = Table.PromoteHeaders(Transacciones_Sheet, [PromoteAllScalars=true]),
    #"Tipo cambiado" = Table.TransformColumnTypes(#"Encabezados promovidos",{{"Fecha", type date}, {"Factura", type text}, {"No. Parte", type text}, {"Producto", type text}, {"Producto Completo", type text}, {"Marca", type text}, {"Etiquetas", type text}, {"Subcategoría", type text}, {"Categoría", type text}, {"Cat", type text}, {"Unidad Negocio", type text}, {"Tipo de Compra", type text}, {"Cantidad", Int64.Type}, {"Precio Venta", Currency.Type}, {"Costo Venta", Currency.Type}}),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Tipo cambiado",{{"Precio Venta", "Precio_Venta"}, {"Costo Venta", "Costo_Venta"}, {"Producto Completo", "Producto_Completo"}, {"No. Parte", "No_Parte"}, {"Unidad Negocio", "Unidad_Negocio"}, {"Tipo de Compra", "Tipo_Compra"}})
in
    #"Columnas con nombre cambiado"