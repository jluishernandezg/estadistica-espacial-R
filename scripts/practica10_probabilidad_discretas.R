# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 10. Probabilidad y distribuciones discretas
# Archivo:     scripts/practica10_probabilidad_discretas.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: operaciones con conjuntos y distribuciones binomial,
#              hipergeométrica y de Poisson (probabilidades, acumuladas y
#              gráficos).
# Entrada:     —
# Salida:      —
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Operaciones con conjuntos ---------------------------------------

A <- c(1, 2, 3, 4, 5, 6)
B <- c(1, 3, 5)
C <- c(1, 2)
union(B, C)
intersect(A, B)
setdiff(A, C)

length(B) / length(A)                       # P(número impar)
length(union(B, C)) / length(A)             # P(impar o menor que 3)


# ---- Paso 2. La distribución binomial ----------------------------------------

dbinom(x = 0:4, size = 4, prob = 0.5)
plot(0:4, dbinom(x = 0:4, size = 4, prob = 0.5), type = "h", lwd = 2,
     main = "Función de probabilidad binomial",
     ylab = "P(X = x)", xlab = "Número de éxitos")

pbinom(2, size = 4, prob = 0.5)


# ---- Paso 3. La distribución hipergeométrica ---------------------------------

x_dhyper <- seq(0, 2, by = 1)
y_dhyper <- dhyper(x_dhyper, m = 5, n = 8, k = 2)
y_dhyper

x_dhyper <- seq(0, 40, by = 1)
y_dhyper <- dhyper(x_dhyper, m = 50, n = 20, k = 30)
plot(y_dhyper)


# ---- Paso 4. La distribución de Poisson --------------------------------------

x_dpois <- seq(-5, 30, by = 1)
y_dpois <- dpois(x_dpois, lambda = 10)
plot(y_dpois)

x_ppois <- seq(-5, 30, by = 1)
y_ppois <- ppois(x_ppois, lambda = 10)
plot(y_ppois)

dpois(10, lambda = 10)        # exactamente 10 altas en un mes
ppois(5, lambda = 10)         # a lo más 5 altas
1 - ppois(15, lambda = 10)    # más de 15 altas
