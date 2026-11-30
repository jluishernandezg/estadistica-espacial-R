# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 17. Análisis exploratorio de datos espaciales (III):
#              indicadores locales LISA y Getis-Ord Gi*
# Archivo:     scripts/practica17_lisa_getis_ord.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: calcula el índice de Moran local (LISA), clasifica los municipios
#              en conglomerados y valores atípicos espaciales, revisa la
#              significancia con permutaciones y corrección por comparaciones
#              múltiples, calcula el estadístico Getis-Ord Gi* para identificar
#              puntos calientes y fríos, y compara ambos resultados.
# Entrada:     salidas/mapa_nacimientos.rds  (generado en la práctica 15)
# Salida:      salidas/mapa_lisa.png, salidas/mapa_gi.png,
#              salidas/resultados_locales.csv
# Paquetes:    sf, spdep, dplyr, ggplot2
# Requisitos:  R 4.3 o posterior. Ejecutar antes la práctica 15.
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())
library(sf)
library(spdep)
library(dplyr)
library(ggplot2)

mapa_nac <- readRDS(file.path("salidas", "mapa_nacimientos.rds"))
VARIABLE <- "nac_2025"
ALFA <- 0.05                       # nivel de significancia
x <- mapa_nac[[VARIABLE]]

vecinos <- poly2nb(mapa_nac, queen = TRUE)
pesos <- nb2listw(vecinos, style = "W", zero.policy = TRUE)


# ---- Paso 1. Índice de Moran local -------------------------------------------

moran_local <- localmoran(x, pesos, zero.policy = TRUE)
head(round(moran_local, 4))
# Columnas: Ii (indicador local), E.Ii (valor esperado), Var.Ii (varianza),
# Z.Ii (puntaje z) y Pr(z != E(Ii)) (valor p de la prueba bilateral)

mapa_nac$Ii <- moran_local[, "Ii"]
mapa_nac$p_lisa <- moran_local[, "Pr(z != E(Ii))"]

# La suma de los indicadores locales es proporcional al I global
sum(mapa_nac$Ii) / length(x)


# ---- Paso 2. Clasificación de los conglomerados ------------------------------

# Se compara el valor del municipio y el promedio de sus vecinos con la media;
# solo se clasifican los municipios con indicador local significativo.
mapa_nac$z <- as.numeric(scale(x))
mapa_nac$rezago_z <- lag.listw(pesos, mapa_nac$z, zero.policy = TRUE)

clasificar_lisa <- function(z, rezago, p, alfa = ALFA) {
  tipo <- case_when(
    p < alfa & z > 0 & rezago > 0 ~ "Alto-Alto",
    p < alfa & z < 0 & rezago < 0 ~ "Bajo-Bajo",
    p < alfa & z > 0 & rezago < 0 ~ "Alto-Bajo",
    p < alfa & z < 0 & rezago > 0 ~ "Bajo-Alto",
    TRUE ~ "No significativo"
  )
  factor(tipo, levels = c("Alto-Alto", "Bajo-Bajo", "Alto-Bajo", "Bajo-Alto",
                          "No significativo"))
}

mapa_nac$cluster_lisa <- clasificar_lisa(mapa_nac$z, mapa_nac$rezago_z,
                                         mapa_nac$p_lisa)
table(mapa_nac$cluster_lisa)


# ---- Paso 3. Mapa de conglomerados LISA --------------------------------------

colores_lisa <- c("Alto-Alto" = "#d73027", "Bajo-Bajo" = "#4575b4",
                  "Alto-Bajo" = "#fdae61", "Bajo-Alto" = "#abd9e9",
                  "No significativo" = "grey90")

mapa_lisa <- ggplot(mapa_nac) +
  geom_sf(aes(fill = cluster_lisa), color = "white", linewidth = 0.2) +
  scale_fill_manual(values = colores_lisa, drop = FALSE) +
  labs(title = "Conglomerados LISA (Moran local)",
       subtitle = paste0("Municipios con autocorrelación local significativa (p < ",
                         ALFA, ")"),
       fill = "Tipo") +
  theme_minimal()
print(mapa_lisa)
ggsave(file.path("salidas", "mapa_lisa.png"), mapa_lisa,
       width = 7, height = 6, dpi = 300)


# ---- Paso 4. Permutaciones y comparaciones múltiples -------------------------

# Con una prueba por municipio aumenta la probabilidad de falsos positivos.
# Se usan 999 permutaciones condicionales y la corrección de la tasa de
# falsos descubrimientos (FDR) de Benjamini y Hochberg.
set.seed(123)
lisa_perm <- localmoran_perm(x, pesos, nsim = 999, zero.policy = TRUE)
p_perm <- lisa_perm[, "Pr(z != E(Ii)) Sim"]
p_fdr <- p.adjust(p_perm, method = "fdr")

mapa_nac$cluster_perm <- clasificar_lisa(mapa_nac$z, mapa_nac$rezago_z, p_perm)
mapa_nac$cluster_fdr <- clasificar_lisa(mapa_nac$z, mapa_nac$rezago_z, p_fdr)

rbind(Analitico     = table(mapa_nac$cluster_lisa),
      Permutaciones = table(mapa_nac$cluster_perm),
      FDR           = table(mapa_nac$cluster_fdr))


# ---- Paso 5. Estadístico Getis-Ord Gi* ---------------------------------------

# Gi* incluye al propio municipio en su vecindad (include.self) y usa pesos
# binarios (estilo "B"). El resultado es un puntaje z.
pesos_gi <- nb2listw(include.self(vecinos), style = "B", zero.policy = TRUE)
gi_estrella <- localG(x, pesos_gi, zero.policy = TRUE)
mapa_nac$gi_z <- as.numeric(gi_estrella)

clasificar_gi <- function(z) {
  tipo <- case_when(
    z >  2.576 ~ "Punto caliente (99%)",
    z >  1.960 ~ "Punto caliente (95%)",
    z >  1.645 ~ "Punto caliente (90%)",
    z < -2.576 ~ "Punto frío (99%)",
    z < -1.960 ~ "Punto frío (95%)",
    z < -1.645 ~ "Punto frío (90%)",
    TRUE ~ "No significativo"
  )
  factor(tipo, levels = c("Punto caliente (99%)", "Punto caliente (95%)",
                          "Punto caliente (90%)", "Punto frío (99%)",
                          "Punto frío (95%)", "Punto frío (90%)",
                          "No significativo"))
}
mapa_nac$tipo_gi <- clasificar_gi(mapa_nac$gi_z)
table(mapa_nac$tipo_gi)


# ---- Paso 6. Mapa de puntos calientes y fríos --------------------------------

colores_gi <- c("Punto caliente (99%)" = "#b2182b",
                "Punto caliente (95%)" = "#ef8a62",
                "Punto caliente (90%)" = "#fddbc7",
                "Punto frío (99%)" = "#2166ac",
                "Punto frío (95%)" = "#67a9cf",
                "Punto frío (90%)" = "#d1e5f0",
                "No significativo" = "grey90")

mapa_gi <- ggplot(mapa_nac) +
  geom_sf(aes(fill = tipo_gi), color = "white", linewidth = 0.2) +
  scale_fill_manual(values = colores_gi, drop = FALSE) +
  labs(title = "Getis-Ord Gi*: puntos calientes y fríos",
       subtitle = "Concentraciones de valores altos y bajos por nivel de confianza",
       fill = "Clasificación") +
  theme_minimal()
print(mapa_gi)
ggsave(file.path("salidas", "mapa_gi.png"), mapa_gi,
       width = 7, height = 6, dpi = 300)


# ---- Paso 7. Comparación entre LISA y Gi* y resultados -----------------------

table(LISA = mapa_nac$cluster_lisa, Gi = mapa_nac$tipo_gi)

resultados <- mapa_nac %>%
  st_drop_geometry() %>%
  select(CVEGEO, NOMGEO, valor = all_of(VARIABLE), z, rezago_z, Ii, p_lisa,
         cluster_lisa, cluster_fdr, gi_z, tipo_gi)
write.csv(resultados, file.path("salidas", "resultados_locales.csv"),
          row.names = FALSE)
