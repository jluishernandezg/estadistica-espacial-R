# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 16. Análisis exploratorio de datos espaciales (II):
#              matriz de pesos, índice de Moran global y diagrama de dispersión
# Archivo:     scripts/practica16_moran_global.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: construye matrices de pesos espaciales por contigüidad (reina y
#              torre) y por k vecinos más cercanos, calcula el índice de Moran
#              global con prueba analítica y de permutaciones, compara su
#              sensibilidad a la matriz y a una transformación logarítmica, y
#              elabora el diagrama de dispersión de Moran.
# Entrada:     salidas/mapa_nacimientos.rds  (generado en la práctica 15)
# Salida:      salidas/diagrama_moran.png
# Paquetes:    sf, spdep, dplyr, ggplot2, ggrepel
# Requisitos:  R 4.3 o posterior. Ejecutar antes la práctica 15.
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())
library(sf)
library(spdep)      # vecindades, pesos espaciales y autocorrelación
library(dplyr)
library(ggplot2)
library(ggrepel)

mapa_nac <- readRDS(file.path("salidas", "mapa_nacimientos.rds"))
VARIABLE <- "nac_2025"            # variable que se analiza
x <- mapa_nac[[VARIABLE]]


# ---- Paso 1. Matriz de pesos espaciales --------------------------------------

# Contigüidad tipo reina: son vecinos los municipios que comparten un borde
# o un vértice.
vecinos_reina <- poly2nb(mapa_nac, queen = TRUE)
summary(vecinos_reina)            # número de vínculos y vecinos por municipio

# Contigüidad tipo torre: solo los que comparten un borde.
vecinos_torre <- poly2nb(mapa_nac, queen = FALSE)

# Estandarización por filas (estilo "W"): los pesos de cada municipio suman 1.
# zero.policy = TRUE permite municipios sin vecinos (islas).
pesos <- nb2listw(vecinos_reina, style = "W", zero.policy = TRUE)
pesos_torre <- nb2listw(vecinos_torre, style = "W", zero.policy = TRUE)

# k vecinos más cercanos a partir de los centroides (útil si hay islas)
coordenadas <- st_coordinates(st_centroid(st_geometry(mapa_nac)))
vecinos_knn <- knn2nb(knearneigh(coordenadas, k = 5))
pesos_knn <- nb2listw(vecinos_knn, style = "W")

# Gráfica de la red de vecindad sobre el mapa
plot(st_geometry(mapa_nac), border = "grey60",
     main = "Vecindad por contigüidad tipo reina")
plot(vecinos_reina, coordenadas, add = TRUE, col = "#e74c3c", points = FALSE)


# ---- Paso 2. Índice de Moran global ------------------------------------------

# H0: los valores se distribuyen aleatoriamente en el espacio.
# H1: existe autocorrelación espacial (agrupamiento o dispersión).
moran_global <- moran.test(x, pesos, zero.policy = TRUE)
print(moran_global)

# Prueba de permutaciones: se reasignan los valores al azar 999 veces
set.seed(123)
moran_perm <- moran.mc(x, pesos, nsim = 999, zero.policy = TRUE)
print(moran_perm)
hist(moran_perm$res, breaks = 30, col = "grey85", border = "white",
     main = "Distribución de I bajo aleatoriedad (999 permutaciones)",
     xlab = "I de Moran")
abline(v = moran_perm$statistic, col = "#e74c3c", lwd = 2)


# ---- Paso 3. Sensibilidad a la matriz de pesos y a la transformación ---------

# La asimetría de los conteos puede dominar el índice; log(1 + x) la reduce.
x_log <- log1p(x)

sensibilidad <- data.frame(
  Matriz = c("Reina", "Torre", "k = 5 vecinos", "Reina"),
  Variable = c(VARIABLE, VARIABLE, VARIABLE, paste0("log(1 + ", VARIABLE, ")")),
  I = c(moran.test(x, pesos, zero.policy = TRUE)$estimate[1],
        moran.test(x, pesos_torre, zero.policy = TRUE)$estimate[1],
        moran.test(x, pesos_knn)$estimate[1],
        moran.test(x_log, pesos, zero.policy = TRUE)$estimate[1]),
  p_valor = c(moran.test(x, pesos, zero.policy = TRUE)$p.value,
              moran.test(x, pesos_torre, zero.policy = TRUE)$p.value,
              moran.test(x, pesos_knn)$p.value,
              moran.test(x_log, pesos, zero.policy = TRUE)$p.value)
)
sensibilidad$I <- round(sensibilidad$I, 4)
sensibilidad$p_valor <- signif(sensibilidad$p_valor, 3)
print(sensibilidad)


# ---- Paso 4. Diagrama de dispersión de Moran ---------------------------------

# Variable estandarizada (z) y su rezago espacial (promedio de los vecinos)
mapa_nac$z <- as.numeric(scale(x))
mapa_nac$rezago_z <- lag.listw(pesos, mapa_nac$z, zero.policy = TRUE)

datos_moran <- mapa_nac %>%
  st_drop_geometry() %>%
  select(NOMGEO, z, rezago_z, valor = all_of(VARIABLE))

# La pendiente de la recta de regresión del rezago sobre z es el I de Moran
pendiente <- coef(lm(rezago_z ~ z, data = datos_moran))[2]
cat("Pendiente de la recta:", round(pendiente, 4),
    "| I de Moran:", round(moran_global$estimate[1], 4), "\n")

diagrama <- ggplot(datos_moran, aes(x = z, y = rezago_z)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey50") +
  geom_point(aes(color = valor), size = 3, alpha = 0.8) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
              color = "#e74c3c", linewidth = 1) +
  geom_text_repel(data = subset(datos_moran, abs(z) > 1.5 | abs(rezago_z) > 1),
                  aes(label = NOMGEO), size = 3, max.overlaps = 15,
                  box.padding = 0.5) +
  annotate("text", x = Inf, y = Inf, label = "Alto-Alto", hjust = 1.1, vjust = 1.5) +
  annotate("text", x = -Inf, y = -Inf, label = "Bajo-Bajo", hjust = -0.1, vjust = -1) +
  annotate("text", x = -Inf, y = Inf, label = "Bajo-Alto", hjust = -0.1, vjust = 1.5) +
  annotate("text", x = Inf, y = -Inf, label = "Alto-Bajo", hjust = 1.1, vjust = -1) +
  scale_color_viridis_c(option = "magma", name = "Valor\noriginal") +
  labs(title = "Diagrama de dispersión de Moran",
       subtitle = paste0("I de Moran = ", round(moran_global$estimate[1], 3)),
       x = "Valor estandarizado (z)",
       y = "Rezago espacial (promedio de los vecinos)") +
  theme_minimal()
print(diagrama)
ggsave(file.path("salidas", "diagrama_moran.png"), diagrama,
       width = 7, height = 5.5, dpi = 300)

# Versión rápida con la función del paquete spdep
moran.plot(x, pesos, zero.policy = TRUE, labels = mapa_nac$NOMGEO,
           xlab = "Nacimientos", ylab = "Rezago espacial")


# ---- Paso 5. Cuadrantes del diagrama -----------------------------------------

mapa_nac$cuadrante <- with(mapa_nac, ifelse(z >= 0 & rezago_z >= 0, "Alto-Alto",
                                     ifelse(z < 0 & rezago_z < 0, "Bajo-Bajo",
                                     ifelse(z >= 0, "Alto-Bajo", "Bajo-Alto"))))
table(mapa_nac$cuadrante)
