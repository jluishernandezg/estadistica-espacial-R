# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Figuras conceptuales de las prácticas 16 y 17 (datos simulados)
# Archivo:     extras/figuras_conceptuales_esda.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: genera con datos simulados en una cuadrícula las figuras que
#              ilustran los tipos de autocorrelación espacial, la vecindad tipo
#              torre y reina, el diagrama de dispersión de Moran y los mapas
#              LISA y Getis-Ord Gi*.
# Entrada:     ninguna (datos simulados con semilla fija)
# Salida:      salidas/fig_tipos_autocorrelacion.png, salidas/fig_reina_torre.png,
#              salidas/fig_diagrama_moran.png, salidas/fig_lisa_gi.png
# Paquetes:    sf, spdep, ggplot2, dplyr, grid
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())
library(sf)
library(spdep)
library(ggplot2)
library(dplyr)
library(grid)
dir.create("salidas", showWarnings = FALSE)
set.seed(2026)


# ---- Paso 1. Cuadrícula de 10 x 10 y matriz de pesos -------------------------

cuadro <- st_sfc(st_polygon(list(rbind(c(0, 0), c(10, 0), c(10, 10),
                                       c(0, 10), c(0, 0)))))
cuadricula <- st_sf(geometry = st_make_grid(cuadro, n = c(10, 10)))
xy <- st_coordinates(st_centroid(st_geometry(cuadricula)))
vecinos <- poly2nb(cuadricula, queen = TRUE)
pesos <- nb2listw(vecinos, style = "W")
indice_moran <- function(v) round(moran.test(v, pesos)$estimate[1], 2)


# ---- Paso 2. Tipos de autocorrelación espacial -------------------------------

positiva  <- sin(xy[, 1] / 3) + cos(xy[, 2] / 3) + rnorm(100, 0, 0.25)  # superficie suave
aleatoria <- rnorm(100)                                                  # sin patrón
negativa  <- ifelse(floor(xy[, 1]) %% 2 == 0, 1, -1) + rnorm(100, 0, 0.3) # columnas alternas

tipos <- rbind(
  cbind(cuadricula, valor = as.numeric(scale(positiva)),
        tipo = sprintf("Positiva (I = %.2f)", indice_moran(positiva))),
  cbind(cuadricula, valor = as.numeric(scale(aleatoria)),
        tipo = sprintf("Aleatoria (I = %.2f)", indice_moran(aleatoria))),
  cbind(cuadricula, valor = as.numeric(scale(negativa)),
        tipo = sprintf("Negativa (I = %.2f)", indice_moran(negativa)))
)
tipos$tipo <- factor(tipos$tipo, levels = unique(tipos$tipo))

fig_tipos <- ggplot(tipos) +
  geom_sf(aes(fill = valor), color = "white", linewidth = 0.2) +
  facet_wrap(~ tipo) +
  scale_fill_gradient2(low = "#2c7bb6", mid = "#f7f7f7", high = "#d7191c",
                       name = "Valor\n(z)") +
  theme_void(base_size = 12) +
  theme(strip.text = element_text(face = "bold", margin = margin(b = 4)))
ggsave(file.path("salidas", "fig_tipos_autocorrelacion.png"), fig_tipos,
       width = 9, height = 3.4, dpi = 200, bg = "white")


# ---- Paso 3. Vecindad tipo torre y tipo reina --------------------------------

cuadro5 <- st_sfc(st_polygon(list(rbind(c(0, 0), c(5, 0), c(5, 5),
                                        c(0, 5), c(0, 0)))))
cuadricula5 <- st_sf(geometry = st_make_grid(cuadro5, n = c(5, 5)))
centro <- 13                                         # celda central
etiquetar <- function(nb, criterio) {
  tipo <- rep("Otra unidad", 25)
  tipo[nb[[centro]]] <- "Vecina"
  tipo[centro] <- "Unidad i"
  cbind(cuadricula5,
        tipo = factor(tipo, levels = c("Unidad i", "Vecina", "Otra unidad")),
        criterio = criterio)
}
vecindad <- rbind(
  etiquetar(poly2nb(cuadricula5, queen = FALSE), "Torre (rook): comparten un borde"),
  etiquetar(poly2nb(cuadricula5, queen = TRUE), "Reina (queen): comparten borde o vértice")
)
vecindad$criterio <- factor(vecindad$criterio, levels = unique(vecindad$criterio))

fig_vecindad <- ggplot(vecindad) +
  geom_sf(aes(fill = tipo), color = "grey40", linewidth = 0.4) +
  facet_wrap(~ criterio) +
  scale_fill_manual(values = c("Unidad i" = "#d7191c", "Vecina" = "#fdae61",
                               "Otra unidad" = "white"), name = NULL) +
  theme_void(base_size = 12) +
  theme(legend.position = "bottom",
        strip.text = element_text(face = "bold", margin = margin(b = 4)))
ggsave(file.path("salidas", "fig_reina_torre.png"), fig_vecindad,
       width = 7.5, height = 4.2, dpi = 200, bg = "white")


# ---- Paso 4. Diagrama de dispersión de Moran ---------------------------------

z <- as.numeric(scale(positiva))
rezago <- lag.listw(pesos, z)
pendiente <- coef(lm(rezago ~ z))[2]          # igual al I de Moran

fig_moran <- ggplot(data.frame(z, rezago), aes(z, rezago)) +
  annotate("rect", xmin = 0, xmax = Inf, ymin = 0, ymax = Inf,
           fill = "#d7191c", alpha = 0.08) +
  annotate("rect", xmin = -Inf, xmax = 0, ymin = -Inf, ymax = 0,
           fill = "#2c7bb6", alpha = 0.08) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey50") +
  geom_point(size = 2, alpha = 0.8, color = "grey20") +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#d7191c") +
  annotate("text", x = 2.1, y = 1.9, label = "I. Alto-Alto", fontface = "bold") +
  annotate("text", x = -2.1, y = 1.9, label = "II. Bajo-Alto", fontface = "bold") +
  annotate("text", x = -2.1, y = -1.9, label = "III. Bajo-Bajo", fontface = "bold") +
  annotate("text", x = 2.1, y = -1.9, label = "IV. Alto-Bajo", fontface = "bold") +
  coord_cartesian(xlim = c(-2.6, 2.6), ylim = c(-2.2, 2.2)) +
  labs(x = expression("Valor estandarizado " * z[i]),
       y = expression("Rezago espacial " * sum(w[ij] * z[j], j)),
       subtitle = sprintf("Pendiente de la recta = I de Moran = %.2f", pendiente)) +
  theme_minimal(base_size = 12)
ggsave(file.path("salidas", "fig_diagrama_moran.png"), fig_moran,
       width = 6.5, height = 5, dpi = 200, bg = "white")


# ---- Paso 5. Mapas LISA y Getis-Ord Gi* --------------------------------------

set.seed(7)
v <- rnorm(100, 10, 1.3)
caliente <- which(xy[, 1] > 6.5 & xy[, 2] > 6.5)   # conglomerado alto (noreste)
frio <- which(xy[, 1] < 3.5 & xy[, 2] < 3.5)       # conglomerado bajo (suroeste)
v[caliente] <- v[caliente] + 5
v[frio] <- v[frio] - 4.5
v[45] <- 17                                        # valor atípico

lisa <- localmoran(v, pesos)
zv <- as.numeric(scale(v))
rezago_v <- lag.listw(pesos, zv)
p <- lisa[, 5]
cuadricula$lisa <- factor(case_when(
  p < 0.05 & zv > 0 & rezago_v > 0 ~ "Alto-Alto",
  p < 0.05 & zv < 0 & rezago_v < 0 ~ "Bajo-Bajo",
  p < 0.05 & zv > 0 & rezago_v < 0 ~ "Alto-Bajo",
  p < 0.05 & zv < 0 & rezago_v > 0 ~ "Bajo-Alto",
  TRUE ~ "No significativo"),
  levels = c("Alto-Alto", "Bajo-Bajo", "Alto-Bajo", "Bajo-Alto", "No significativo"))

gi <- as.numeric(localG(v, nb2listw(include.self(vecinos), style = "B")))
cuadricula$gi <- factor(case_when(
  gi > 2.576 ~ "Caliente 99%", gi > 1.960 ~ "Caliente 95%", gi > 1.645 ~ "Caliente 90%",
  gi < -2.576 ~ "Frío 99%", gi < -1.960 ~ "Frío 95%", gi < -1.645 ~ "Frío 90%",
  TRUE ~ "No significativo"),
  levels = c("Caliente 99%", "Caliente 95%", "Caliente 90%", "Frío 99%",
             "Frío 95%", "Frío 90%", "No significativo"))

mapa_a <- ggplot(cuadricula) +
  geom_sf(aes(fill = lisa), color = "white", linewidth = 0.2) +
  scale_fill_manual(values = c("Alto-Alto" = "#d73027", "Bajo-Bajo" = "#4575b4",
                               "Alto-Bajo" = "#fdae61", "Bajo-Alto" = "#abd9e9",
                               "No significativo" = "grey90"),
                    drop = FALSE, name = NULL) +
  labs(title = "a) Conglomerados LISA") +
  theme_void(base_size = 11)
mapa_b <- ggplot(cuadricula) +
  geom_sf(aes(fill = gi), color = "white", linewidth = 0.2) +
  scale_fill_manual(values = c("Caliente 99%" = "#b2182b", "Caliente 95%" = "#ef8a62",
                               "Caliente 90%" = "#fddbc7", "Frío 99%" = "#2166ac",
                               "Frío 95%" = "#67a9cf", "Frío 90%" = "#d1e5f0",
                               "No significativo" = "grey90"),
                    drop = FALSE, name = NULL) +
  labs(title = "b) Getis-Ord Gi*") +
  theme_void(base_size = 11)

png(file.path("salidas", "fig_lisa_gi.png"), width = 9.5, height = 4,
    units = "in", res = 200, bg = "white")
grid.newpage()
pushViewport(viewport(layout = grid.layout(1, 2)))
print(mapa_a, vp = viewport(layout.pos.col = 1))
print(mapa_b, vp = viewport(layout.pos.col = 2))
dev.off()
