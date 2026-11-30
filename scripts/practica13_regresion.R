# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 13. Regresión simple, múltiple y polinomial
# Archivo:     scripts/practica13_regresion.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: cálculo manual de una regresión simple, regresión polinomial,
#              regresión múltiple con datos regionales y diagnóstico de los
#              residuos.
# Entrada:     base Produc del paquete plm
# Salida:      —
# Paquetes:    plm
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Cálculo manual de una regresión simple --------------------------

#Cálculo del modelo lineal por formula y por lm

x <- c(0, 1, 2, 3, 4, 5)

y <- c(3, 5, 7, 6, 11, 18)


#Determina el tamaño del conjunto de valores

n <- length(x)


#Cálcula el valor de b0 y b1 por formula

b0 <- (sum(y) * sum(x^2) - sum(x) * sum(x * y)) / (n * sum(x^2) - sum(x)^2)

b1 <- (n * sum(x * y) - sum(x) * sum(y)) / (n * sum(x^2) - sum(x)^2)


coef<-c(b0, b1)

print(coef)    #Imprime los coeficientes


#Predecir el valor de x = 2.5

Xval <- 2.5

Yadj <- b0 + b1 * Xval


print(paste("el valor de y ajustado es ",Yadj))

#Gráfica de dispersión

plot(x, y)

#Gráfica de los valores ajustados

Yajustada <- b0 + b1 * x #Cálcula los valores para todas las x
plot(x, Yajustada)

#Gráfica de dispersión

plot(x, y)

#Gráfica de los valores ajustados

Yajustada <- b0 + b1 * x   #Cálcula los valores para todas las x

par(new = TRUE) #Muestra ambas gráficas

plot(x,Yajustada,"l")

#Cálculo con ml y prediction

x <- c(0, 1, 2, 3, 4, 5)

y <- c(3, 5, 7, 6, 11, 18)


#Cálculo del ajuste de regresión

modelo<-lm(y ~ x)


#Imprime todas las estadísticas del modelo

summary(modelo)


#Almacenar en data.frame los valores a predecir

xval<-data.frame(x = c(2.5,3.5)) # predecir en x = 2.5 y x = 3.5


predict(modelo, newdata = xval)

#Grafica de dispersión y su modelo ajustado

plot(x, y, pch=19, main = "Regresión lineal simple")

abline(modelo, col = "red", lwd = 2)


# ---- Paso 2. Regresión polinomial: crecimiento de iguanas --------------------

iguanas <- data.frame(
  tiempo   = c(0, 4, 12, 13, 14, 16, 25, 26, 27, 37, 38, 49, 50, 64, 72, 77,
               109, 110),
  longitud = c(5.5, 9.5, 11.8, 12.9, 13.7, 14.4, 17.8, 18.3, 18.9, 22.2, 22.2,
               23.3, 23.0, 25.1, 26.6, 26.6, 27.7, 28.1),
  peso     = c(5.1, 25.1, 50.2, 63.3, 77.9, 107.2, 174.9, 223.6, 228.6, 364.4,
               414.8, 433.1, 445.1, 569.7, 675.5, 756.0, 856.6, 891.1))

lm(iguanas$peso ~ iguanas$longitud)

lm(iguanas$peso ~ iguanas$longitud + I(iguanas$longitud^2))

lm(iguanas$peso ~ iguanas$longitud + I(iguanas$longitud^2) + I(iguanas$longitud^3))

resultados <- lm(formula = iguanas$peso ~ iguanas$longitud +
                   I(iguanas$longitud^2) + I(iguanas$longitud^3))
resultados
res <- lm(iguanas$peso ~ iguanas$longitud + I(iguanas$longitud^2) +
            I(iguanas$longitud^3))$coef
res
res[1]

x <- iguanas$longitud
y <- res[1] + res[2] * x + res[3] * x^2 + res[4] * x^3
plot(iguanas$longitud, iguanas$peso)
par(new = TRUE)
plot(iguanas$longitud, y, "l")

x <- seq(min(iguanas$longitud), max(iguanas$longitud), 0.01)
y <- res[1] + res[2] * x + res[3] * x^2 + res[4] * x^3
plot(iguanas$longitud, iguanas$peso, xlab = "Longitud (cm)", ylab = "Peso (g)")
lines(x, y)

summary(resultados)

m1 <- lm(peso ~ longitud, data = iguanas)
m2 <- lm(peso ~ longitud + I(longitud^2), data = iguanas)
m3 <- lm(peso ~ longitud + I(longitud^2) + I(longitud^3), data = iguanas)
sapply(list(lineal = m1, cuadratico = m2, cubico = m3),
       function(m) summary(m)$adj.r.squared)


# ---- Paso 3. Regresión múltiple con datos regionales -------------------------

library(plm)
data("Produc", package = "plm")
p86 <- subset(Produc, year == 1986)
modelo_prod <- lm(log(gsp) ~ log(pcap) + log(pc) + log(emp) + unemp, data = p86)
summary(modelo_prod)
confint(modelo_prod)


# ---- Paso 4. Diagnóstico de los residuos -------------------------------------

par(mfrow = c(2, 2))
plot(modelo_prod)
par(mfrow = c(1, 1))
