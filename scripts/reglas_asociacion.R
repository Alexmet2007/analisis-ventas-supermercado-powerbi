# Análisis de canasta de mercado con reglas de asociación (algoritmo Apriori)
#
# Es el mismo análisis que el tablero ejecuta dentro de Power Query
# (paso "Ejecutar script de R" de la consulta Output), en versión independiente
# para correrlo desde R o RStudio.
#
# Uso: Rscript scripts/reglas_asociacion.R  (desde la carpeta raíz del repositorio)

library(readxl)
library(arules)

# 1. Cargar las transacciones: una fila por producto dentro de cada factura
datos <- read_excel("data/Merx_Data_COMPLETO.xlsx", sheet = "Transacciones")

# 2. Convertir a formato de transacciones: cada factura es una canasta de productos
canastas <- as(split(datos$Producto, datos$Factura), "transactions")
summary(canastas)

# 3. Reglas simples {A} => {B}
#    soporte mínimo 0,1 %, confianza mínima 60 %
reglas <- apriori(
  canastas,
  parameter = list(supp = 0.001, conf = 0.6, minlen = 2, maxlen = 2, target = "rules")
)

# 4. Quitar reglas redundantes
reglas <- reglas[!is.redundant(reglas)]

# 5. Pasar a tabla con columnas From, To, support, confidence, lift
reglas_df <- as(reglas, "data.frame")
reglas_df$From <- gsub("[{}]", "", labels(lhs(reglas)))
reglas_df$To   <- gsub("[{}]", "", labels(rhs(reglas)))
reglas_df <- reglas_df[, c("From", "To", "support", "confidence", "lift")]
reglas_df <- reglas_df[order(-reglas_df$lift), ]

head(reglas_df, 10)
write.csv(reglas_df, "data/reglas_asociacion.csv", row.names = FALSE, fileEncoding = "UTF-8")
