# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 12. Inferencia estadística: estimación y pruebas de hipótesis
# Archivo:     scripts/practica12_inferencia.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: teorema central del límite por simulación, intervalos de
#              confianza, pruebas t, de proporciones, chi-cuadrado, ANOVA,
#              tamaño de muestra y potencia.
# Entrada:     —
# Salida:      —
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Teorema central del límite por simulación -----------------------

set.seed(2026)
par(mfrow = c(1, 3))
for (n in c(2, 10, 50)) {
  medias <- replicate(2000, mean(rexp(n, rate = 1)))
  hist(medias, breaks = 40, freq = FALSE, col = "lightgray",
       main = paste("n =", n), xlab = "Media muestral")
  curve(dnorm(x, mean = 1, sd = 1 / sqrt(n)), add = TRUE, lwd = 2, col = "red")
}
par(mfrow = c(1, 1))


# ---- Paso 2. Intervalos de confianza -----------------------------------------

set.seed(10)
mpio_A <- round(rnorm(40, mean = 9800, sd = 2500))
mpio_B <- round(rnorm(35, mean = 8600, sd = 2300))
mean(mpio_A); sd(mpio_A)

n  <- length(mpio_A)
ee <- sd(mpio_A) / sqrt(n)                       # error estándar
t_crit <- qt(0.975, df = n - 1)
c(mean(mpio_A) - t_crit * ee, mean(mpio_A) + t_crit * ee)
t.test(mpio_A, conf.level = 0.95)$conf.int

prop.test(x = 92, n = 250, conf.level = 0.95)$conf.int


# ---- Paso 3. Prueba t para una muestra ---------------------------------------

t.test(mpio_A, mu = 9000)


# ---- Paso 4. Prueba t para dos muestras --------------------------------------

t.test(mpio_A, mpio_B)
mean(mpio_A) - mean(mpio_B)      # magnitud de la diferencia

hogares <- data.frame(ingreso = c(mpio_A, mpio_B),
                      municipio = rep(c("A", "B"), c(40, 35)))
t.test(ingreso ~ municipio, data = hogares)
boxplot(ingreso ~ municipio, data = hogares, ylab = "Ingreso mensual (pesos)")


# ---- Paso 5. Prueba de proporciones ------------------------------------------

prop.test(x = 92, n = 250, p = 0.40)


# ---- Paso 6. Prueba chi-cuadrado de independencia ----------------------------

sexo     <- factor(c(0, 1, 0, 0, 1, 0, 0, 1, 1, 0), labels = c("Hombre", "Mujer"))
estudios <- factor(c(1, 2, 0, 1, 3, 2, 3, 1, 2, 3))
chisq.test(table(estudios, sexo))

fisher.test(table(estudios, sexo))

ocupacion <- matrix(c(120, 30, 95, 55), nrow = 2,
                    dimnames = list(Condicion = c("Ocupado",
                                                  "Desocupado o inactivo"),
                                    Sexo = c("Hombre", "Mujer")))
ocupacion
chisq.test(ocupacion)


# ---- Paso 7. Análisis de varianza (ANOVA) ------------------------------------

set.seed(7)
esc <- data.frame(
  anios  = c(rnorm(20, 9.8, 2), rnorm(20, 8.9, 2), rnorm(20, 8.1, 2)),
  region = factor(rep(c("Centro", "Oriente", "Norte"), each = 20)))
modelo_aov <- aov(anios ~ region, data = esc)
summary(modelo_aov)
TukeyHSD(modelo_aov)     # comparaciones por pares


# ---- Paso 8. Tamaño de muestra y potencia ------------------------------------

power.t.test(delta = 1000, sd = 2500, sig.level = 0.05, power = 0.80)
