# Medidas y columnas DAX

Extraídas del modelo de `dashboard/Merx.pbix`.

## Medidas

### `Ventas_Totales`

Tabla: `Transacciones`. Ingresos totales del filtro seleccionado.

```dax
SUM('Transacciones'[Ingresos])
```

### `Margen_Bruto_Total`

Tabla: `Transacciones`. Margen bruto total (ingresos − costo).

```dax
SUM('Transacciones'[Margen_Bruto])
```

### `Margen_Porcentaje_Promedio`

Tabla: `Transacciones`. Promedio del margen porcentual por línea de venta.

```dax
AVERAGE('Transacciones'[Margen_%])
```

### `Productos_Unicos_Vendidos`

Tabla: `Transacciones`. Número de productos distintos vendidos.

```dax
DISTINCTCOUNT('Transacciones'[Producto])
```

### `Facturas_en_rango`

Tabla: `RangosArticulos`. Cuenta facturas según el número de artículos distintos que contienen (tamaño de canasta).

```dax
VAR rangoSeleccionado = SELECTEDVALUE(RangosArticulos[Rango])
RETURN
    CALCULATE(
        DISTINCTCOUNT(Transacciones[Factura]),
        FILTER(
            ADDCOLUMNS(
                VALUES(Transacciones[Factura]),
                "Articulos", CALCULATE(DISTINCTCOUNT(Transacciones[Producto]))
            ),
            SWITCH(
                TRUE(),
                rangoSeleccionado = "1 a 3 artículos", [Articulos] >= 1 && [Articulos] <= 3,
                rangoSeleccionado = "4 a 5 artículos", [Articulos] >= 4 && [Articulos] <= 5,
                rangoSeleccionado = "6 a 8 artículos", [Articulos] >= 6 && [Articulos] <= 8,
                rangoSeleccionado = "9 a 10 artículos", [Articulos] >= 9 && [Articulos] <= 10,
                rangoSeleccionado = "+ de 10 artículos", [Articulos] > 10,
                FALSE()
            )
        )
    )
```

### `PesoConfidence`

Tabla: `Output`. Confianza de la regla, usada como grosor de enlace en el grafo.

```dax
MAX(Output[confidence])
```

### `Ranking_Reglas`

Tabla: `Output`. Ranking por lift de las reglas simples (1→1) con confianza > 0,6 y lift > 1,5.

```dax
RANKX(
    FILTER(
        Output,
        Output[NumProductosFrom] = 1 &&
        Output[NumProductosTo] = 1 &&
        Output[confidence] > 0.6 &&
        Output[lift] > 1.5
    ),
    CALCULATE(MAX(Output[lift])),
    ,
    DESC
)
```

### `Num_Reglas_Fuertes`

Tabla: `Output`. Reglas con confianza ≥ 0,9 y lift ≥ 100.

```dax
CALCULATE(
    COUNTROWS(Output),
    Output[confidence] >= 0.9,
    Output[lift] >= 100
)
```

### `Producto_Mas_From`

Tabla: `Output`. Producto que más veces aparece como antecedente de una regla.

```dax
CALCULATE(
    FIRSTNONBLANK(Output[From], 1),
    TOPN(
        1,
        SUMMARIZE(Output, Output[From], "Count", COUNTROWS(Output)),
        [Count], DESC
    )
)
```

### `Producto_Mayor_Lift_To`

Tabla: `Output`. Producto consecuente con mayor lift promedio.

```dax
CALCULATE(
    FIRSTNONBLANK(Output[To], 1),
    TOPN(
        1,
        SUMMARIZE(Output, Output[To], "LiftAvg", AVERAGE(Output[lift])),
        [LiftAvg], DESC
    )
)
```

### `Aparece_en_Reglas_From`

Tabla: `Output`. Número de reglas en las que el producto es antecedente.

```dax
CALCULATE(
    COUNTROWS(Output),
    TREATAS(VALUES(DimProducto[Producto]), Output[From])
)
```

### `Aparece_en_Reglas_To`

Tabla: `Output`. Número de reglas en las que el producto es consecuente (usa la relación inactiva).

```dax
CALCULATE(
    COUNTROWS(Output),
    USERELATIONSHIP(DimProducto[Producto], Output[To]),
    TREATAS(VALUES(DimProducto[Producto]), Output[To])
)
```

### `Producto_Mayor_Margen`

Tabla: `Transacciones`. Producto con el mayor margen bruto acumulado.

```dax
CALCULATE(
    SELECTEDVALUE(Transacciones[Producto]),
    FILTER(
        ADDCOLUMNS(
            SUMMARIZE(
                Transacciones,
                Transacciones[Producto]
            ),
            "Margen", SUM(Transacciones[Margen_Bruto])
        ),
        [Margen] = [Margen_Mayor_Valor]
    )
)
```

### `Margen_Mayor_Valor`

Tabla: `Transacciones`. Valor del mayor margen bruto acumulado por producto.

```dax
MAXX(
    ADDCOLUMNS(
        SUMMARIZE(
            Transacciones,
            Transacciones[Producto]
        ),
        "Margen", SUM(Transacciones[Margen_Bruto])
    ),
    [Margen]
)
```

### `Producto_Mayor_Margen_Porcentual`

Tabla: `Transacciones`. Producto con el mayor margen porcentual y su valor.

```dax
VAR Tabla =
    ADDCOLUMNS(
        SUMMARIZE(Transacciones, Transacciones[Producto]),
        "MargenPorcentual", MAX(Transacciones[Margen_%])
    )
VAR TopProducto =
    TOPN(1, Tabla, [MargenPorcentual], DESC)
VAR Nombre =
    SELECTCOLUMNS(TopProducto, "Producto", Transacciones[Producto])
VAR Valor =
    SELECTCOLUMNS(TopProducto, "MargenPorcentual", [MargenPorcentual])
RETURN
    CONCATENATEX(Nombre, [Producto], ", ") & " – " &
    FORMAT(SUMX(Valor, [MargenPorcentual]), "0.00%")
```

### `Medida`

Tabla: `Calendario`. 

```dax
nan
```

### `Producto_Mas_Vendido_Con_Desempate`

Tabla: `Transacciones`. 

```dax
VAR Tabla =
    ADDCOLUMNS(
        SUMMARIZE(Transacciones, Transacciones[Producto]),
        "TotalCantidad", SUM(Transacciones[Cantidad]),
        "MargenPorcentual", MAX(Transacciones[Margen_%])
    )
VAR TopProducto =
    TOPN(
        1,
        Tabla,
        [TotalCantidad], DESC,
        [MargenPorcentual], DESC  -- Desempate por mayor margen
    )
VAR Nombre = SELECTCOLUMNS(TopProducto, "Producto", Transacciones[Producto])
VAR Unidades = SELECTCOLUMNS(TopProducto, "TotalCantidad", [TotalCantidad])
RETURN
    CONCATENATEX(Nombre, [Producto], ", ") & " – " & FORMAT(SUMX(Unidades, [TotalCantidad]), "#,##0") & " unds"
```

### `Máx. de Cantidad máx. por Producto`

Tabla: `Transacciones`. 

```dax
MAXX(
	KEEPFILTERS(VALUES('Transacciones'[Producto])),
	CALCULATE(MAX('Transacciones'[Cantidad]))
)
```

## Columnas calculadas

| Tabla | Columna | Expresión |
|---|---|---|
| Transacciones | Ingresos | `'Transacciones'[Cantidad] * 'Transacciones'[Precio_Venta]` |
| Transacciones | Costo_Total | `'Transacciones'[Cantidad] * 'Transacciones'[Costo_Venta]` |
| Transacciones | Margen_Bruto | `[Ingresos] - [Costo_Total]` |
| Transacciones | Margen_% | `DIVIDE([Margen_Bruto], [Ingresos], 0)` |
| Transacciones | Mes | `FORMAT('Transacciones'[Fecha], "YYYY-MM")` |
| Output | NumProductosFrom | `LEN('output'[From]) - LEN(SUBSTITUTE('output'[From], ",", "")) + 1` |
| Output | Etiqueta_Regla | `Output[From] & " ⇒ " & Output[To]` |
| Output | NumProductosTo | `IF( LEN(Output[To]) - LEN(SUBSTITUTE(Output[To], ",", "")) + 1 > 1, LEN(Output[To]) - LEN(SUBSTITUTE(Output[To], ",", "")) + 1, 1 )` |
| Transacciones | Utilidad_Unitaria | `Transacciones[Precio_Venta] - Transacciones[Costo_Venta]` |
| Transacciones | Margen_Unitario | `DIVIDE(Transacciones[Utilidad_Unitaria], Transacciones[Precio_Venta], 0)` |
| Calendario | Día_Semana | `FORMAT(Calendario[Date], "dddd")` |
| Calendario | Orden_Día_Semana | `WEEKDAY(Calendario[Date], 2)` |

## Tablas calculadas

### `Calendario`

```dax
ADDCOLUMNS (
    CALENDAR (MIN('Transacciones'[Fecha]), MAX('Transacciones'[Fecha])),
    "Año", YEAR([Date]),
    "Mes", MONTH([Date]),
    "NombreMes", FORMAT([Date], "MMMM"),
    "AñoMes", FORMAT([Date], "YYYY-MM"),
    "Trimestre", "T" & FORMAT([Date], "Q")
)
```

### `RangosArticulos`

```dax
DATATABLE(
    "Rango", STRING,
    {
        {"1 a 3 artículos"},
        {"4 a 5 artículos"},
        {"6 a 8 artículos"},
        {"9 a 10 artículos"},
        {"+ de 10 artículos"}
    }
)
```

### `DimProducto`

```dax
DISTINCT (
    UNION (
        SELECTCOLUMNS(Output, "Producto", Output[From]),
        SELECTCOLUMNS(Output, "Producto", Output[To]),
        SELECTCOLUMNS(Transacciones, "Producto", Transacciones[Producto])
    )
)
```

