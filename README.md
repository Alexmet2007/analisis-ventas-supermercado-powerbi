# Merka Plus: análisis de ventas y canasta de mercado | Power BI + R

Tablero en Power BI que analiza **103.498 líneas de venta** de Merka Plus, un supermercado (34.728 facturas y 6.205 productos, 2010–2020). Muestra ventas, márgenes y comportamiento por día de la semana, e incluye un **análisis de canasta de mercado** con reglas de asociación (algoritmo Apriori en R) integrado directamente en Power Query.

> *English summary: Power BI dashboard on 103K supermarket sales lines (2010–2020) covering revenue, gross margin and weekday patterns, plus a market basket analysis (Apriori association rules in R, run inside Power Query) shown as an interactive product network.*

![Resumen de ventas](img/01_resumen_ventas.png)

## Preguntas de negocio

1. ¿Qué categorías, subcategorías y productos generan más ingresos y más margen?
2. ¿Cómo evolucionan las ventas en el tiempo y qué días de la semana concentran la demanda?
3. ¿Qué productos se compran juntos y cómo usar esa relación para promociones, ubicación en góndola y venta cruzada?

## Hallazgos principales

| Indicador | Resultado |
|---|---|
| Ingresos totales | $34,4 millones |
| Utilidad bruta | $7,6 millones |
| % de rentabilidad | **21,88 %** (promedio del margen por línea de venta) |
| Mezcla de ventas | Alimentos y Bebidas 63 %, Salud y Belleza 22 %, Hogar 15 % |
| Canal | 85 % de las líneas de venta en tienda física, 15 % en línea |
| Tamaño de canasta | **80 %** de las facturas tienen de 1 a 3 productos distintos |
| Días de la semana | De lunes a viernes se concentra el 89 % de las ventas; sábado y domingo suman cerca del 11 % |
| Reglas de asociación | 200 reglas simples {A} ⇒ {B} con confianza ≥ 60 % |

**Sobre las reglas de asociación:** las reglas más fuertes tienen *lift* muy alto (hasta 755) pero soporte muy bajo (≈ 0,1 % de las facturas). Es decir, son combinaciones muy específicas y poco frecuentes. Sirven para promociones puntuales, no para decisiones de surtido general. Con canastas tan pequeñas (80 % de 1 a 3 productos), una estrategia práctica es **aumentar el tamaño de la canasta** con venta cruzada en las combinaciones de mayor confianza.

## Contenido del tablero

| Página | Qué muestra |
|---|---|
| **1. Resumen de ventas** | Tarjetas de ingresos, utilidad bruta, % de rentabilidad y producto más vendido; ingresos por subcategoría y por fecha; utilidad por producto; matriz de cantidad, ingresos, costo y rentabilidad; distribución de facturas por tamaño de canasta. Filtros por fecha, categoría y tipo de compra. |
| **2. Canasta de mercado** | Grafo de red (*force graph*) de productos que se compran juntos; tabla de reglas con confianza, afinidad (*lift*) y frecuencia (soporte); producto más recurrente como antecedente y producto con mayor afinidad promedio; resumen ejecutivo. |
| **3. Ventas por día** | Ingresos por día de la semana y categoría, matriz por subcategoría y resumen ejecutivo. |

![Canasta de mercado](img/02_canasta_mercado.png)

![Ventas por día de la semana](img/03_ventas_dia_semana.png)

## Cómo está construido

**Modelo de datos.** Una tabla de hechos (`Transacciones`), una tabla calendario creada con DAX, una dimensión de productos (`DimProducto`) y la tabla de reglas (`Output`). La relación de `Output[To]` con `DimProducto` se deja inactiva y se activa con `USERELATIONSHIP` solo en la medida que la necesita.

**Power Query.** Tipado y limpieza de las columnas, y ejecución de un script de R (`arules::apriori`) que convierte cada factura en una canasta y devuelve las reglas como tabla.

**DAX.** Columnas calculadas de ingresos, costo, margen y margen %, y medidas que incluyen:
- `Facturas_en_rango`: segmenta las facturas por tamaño de canasta con `SWITCH(TRUE())`.
- `Ranking_Reglas`: ordena las reglas por *lift* con `RANKX` sobre un subconjunto filtrado.
- `Aparece_en_Reglas_To`: usa `USERELATIONSHIP` y `TREATAS` sobre una relación inactiva.
- `Producto_Mayor_Margen_Porcentual`: combina `TOPN`, `SELECTCOLUMNS` y `CONCATENATEX`.

Todas las medidas están documentadas en [`modelo/medidas_dax.md`](modelo/medidas_dax.md).

## Estructura del repositorio

```
├── dashboard/Merx.pbix            Tablero de Power BI
├── data/Merx_Data_COMPLETO.xlsx   Datos de origen
├── modelo/
│   ├── medidas_dax.md             Medidas, columnas y tablas calculadas en DAX
│   └── power_query/               Consultas M (Transacciones y Output)
├── scripts/reglas_asociacion.R    Análisis de canasta en R, versión independiente
└── img/                           Capturas del tablero
```

## Cómo reproducirlo

1. Abre `dashboard/Merx.pbix` en **Power BI Desktop**.
2. Para actualizar los datos: *Transformar datos › Configuración del origen de datos* y apunta al archivo `data/Merx_Data_COMPLETO.xlsx` de tu equipo.
3. La consulta `Output` requiere **R** instalado con el paquete `arules` (`install.packages("arules")`) y configurado en *Opciones › Scripting de R*.
4. Para correr solo el análisis de canasta: `Rscript scripts/reglas_asociacion.R` desde la carpeta raíz (requiere `readxl` y `arules`).

## Herramientas

Power BI Desktop · DAX · Power Query (M) · R (`arules`, `readxl`) · visual personalizado Force Graph

## Autor

**Alex E. Salgado Flórez**: Director Administrativo y Financiero · Analítica Financiera y Ciencia de Datos
[LinkedIn](https://www.linkedin.com/in/alex-e-salgado-f/)

Proyecto desarrollado en el curso de Business Intelligence de la Maestría en Estadística Aplicada y Ciencia de Datos, Universidad Tecnológica de Bolívar. Los datos son un dataset de prueba del curso.
