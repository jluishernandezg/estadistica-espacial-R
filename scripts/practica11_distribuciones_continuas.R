# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 11. Distribuciones continuas: normal, uniforme y exponencial
# Archivo:     scripts/practica11_distribuciones_continuas.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: curva normal, áreas bajo la curva, cuantiles, números aleatorios
#              y distribuciones uniforme y exponencial.
# Entrada:     —
# Salida:      —
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. La curva normal con dnorm() -------------------------------------

x <- seq(-4, 4, length = 100)
y <- dnorm(x, mean = 0, sd = 1)
par(mfrow = c(1, 3))
plot(x, y)
plot(x, y, "l")
curve(dnorm(x, 0, 1), -4, 4, 100)
par(mfrow = c(1, 1))


# ---- Paso 2. Áreas bajo la curva ---------------------------------------------

curve(dnorm(x), -4, 4, 100)
x <- c(-4, seq(-4, -1.4, 0.1), -1.4)
y <- c(0, dnorm(seq(-4, -1.4, 0.1)), 0)
polygon(x, y, col = "skyblue")
integrate(function(x) dnorm(x), -4, -1.4)

x <- c(0, seq(0, 2.3, 0.1), 2.3)
y <- c(0, dnorm(seq(0, 2.3, 0.1), 3, 0.5), 0)
curve(dnorm(x, 3, 0.5), 0, 6, 100)
polygon(x, y, col = "skyblue")
integrate(function(x) dnorm(x, 3, 0.5), 0, 2.3)

pnorm(2.3, 3, 0.5)
pnorm(-1.4)                              # equivalente con la normal estándar
pnorm(3.5, 3, 0.5, lower.tail = FALSE)   # P(X > 3.5)
pnorm(3.5, 3, 0.5) - pnorm(2.5, 3, 0.5)  # P(2.5 < X < 3.5)


# ---- Paso 3. Cuantiles con qnorm() -------------------------------------------

qnorm(0.08075666, mean = 0, sd = 1)
qnorm(0.08075666, mean = 3, sd = 0.5)

qnorm(0.975)      # valor z para un intervalo de confianza de 95 %


# ---- Paso 4. Números aleatorios con rnorm() ----------------------------------

estaturas <- rnorm(20, 1.75, 0.1)
estaturas

set.seed(123)
muestra <- rnorm(1000, 1.75, 0.1)
hist(muestra, freq = FALSE, main = "1000 estaturas simuladas", xlab = "Metros")
curve(dnorm(x, 1.75, 0.1), add = TRUE, lwd = 2, col = "red")


# ---- Paso 5. Distribución uniforme -------------------------------------------

x <- 0:4
y <- dunif(x, min = 0, max = 4)
plot(x, y, "l")
punif(3, min = 0, max = 4, lower.tail = FALSE)    # P(X >= 3)


# ---- Paso 6. Distribución exponencial ----------------------------------------

lambda <- 1/15
par(mfrow = c(1, 2))
curve(dexp(x, rate = lambda), 0, 90, lwd = 2,
      main = "Densidad exponencial", xlab = "Minutos", ylab = "f(x)")
xs <- seq(0, 10, 0.1)
polygon(c(0, xs, 10), c(0, dexp(xs, lambda), 0), col = "skyblue")
curve(pexp(x, rate = lambda), 0, 90, lwd = 2,
      main = "Función acumulada", xlab = "Minutos", ylab = "P(X <= x)")
par(mfrow = c(1, 1))

pexp(10, rate = 1/15)                       # P(X < 10)
pexp(30, rate = 1/15, lower.tail = FALSE)   # P(X > 30)
qexp(0.5, rate = 1/15)                      # mediana del tiempo de espera
mean(rexp(10000, rate = 1/15))              # la media simulada se acerca a 15
