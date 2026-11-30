# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 8. Estadística descriptiva (I): medidas y tablas
# Archivo:     scripts/practica08_descriptiva_medidas.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: medidas de tendencia central, dispersión y forma, y tablas de
#              frecuencia simples y cruzadas con factores.
# Entrada:     —
# Salida:      —
# Paquetes:    moments
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Media aritmética ------------------------------------------------

calif <- c(80, 75, 90, 78, 70)
sum(calif)
promedio <- sum(calif) / 5
promedio
sum(calif) / length(calif)
mean(calif)


# ---- Paso 2. Medidas descriptivas --------------------------------------------

datos <- c(2, 4, 3, 5, 4, 4, 2, 3, 5, 4, 6)
min(datos)
max(datos)
range(datos)
median(datos)
sort(datos)
quantile(datos)
sd(datos)
var(datos)

install.packages("moments")

library(moments)
skewness(datos)
kurtosis(datos)

summary(datos)

tabla <- table(datos)
names(tabla)[tabla == max(tabla)]     # moda
sd(datos) / mean(datos)               # coeficiente de variación


# ---- Paso 3. Tablas de frecuencia y factores ---------------------------------

edad     <- c(18, 19, NA, 18, 24, 17, 22, 15, 22, 25)
sexo     <- c(0, 1, 0, 0, 1, 0, 0, 1, 1, 0)
estudios <- c(1, 2, 0, 1, 3, 2, 3, 1, 2, 3)
table(edad)

prop.table(table(edad))
table(edad, useNA = "ifany")

table(estudios, sexo)

sexo <- factor(sexo, levels = c(0, 1), labels = c("Hombre", "Mujer"))
estudios <- factor(estudios, levels = c(0, 1, 2, 3),
                   labels = c("Sin estudios", "Estudios Primarios",
                              "Estudios Secundarios", "Estudios Superiores"))
table(estudios, sexo)

table(cut(edad, breaks = c(14, 18, 22, 26)))
mean(edad, na.rm = TRUE)
sd(edad, na.rm = TRUE)
tapply(edad, sexo, mean, na.rm = TRUE)
tapply(edad, sexo, sd, na.rm = TRUE)
