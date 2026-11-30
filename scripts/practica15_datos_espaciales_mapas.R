# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 15. Análisis exploratorio de datos espaciales (I):
#              cartografía, mapas temáticos y descripción estadística
# Archivo:     scripts/practica15_datos_espaciales_mapas.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: cuenta los nacimientos por municipio de residencia en dos años,
#              construye la clave geoestadística (CVEGEO), une los conteos con
#              la cartografía municipal, elabora mapas temáticos, describe la
#              distribución de la variable, mide la asociación entre periodos,
#              compara proporciones y calcula una matriz de correlaciones.
# Entrada:     datos/sinac_2020.csv, datos/Nacimientos_2025.csv  (formato SINAC)
#              datos/29_tlaxcala/29mun.shp  (Marco Geoestadístico, INEGI)
# Salida:      salidas/mapa_nacimientos.rds  (se usa en las prácticas 16 y 17)
#              salidas/nacimientos_municipio.csv y mapas en formato PNG
# Paquetes:    dplyr, tidyr, sf, ggplot2, viridis, ggrepel, corrplot
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())
library(dplyr)      # manipulación de datos
library(tidyr)      # formato largo (pivot_longer)
library(sf)         # datos espaciales vectoriales
library(ggplot2)    # gráficos y mapas
library(viridis)    # paletas de color aptas para daltonismo
library(ggrepel)    # etiquetas que no se enciman
library(corrplot)   # diagrama de la matriz de correlaciones
dir.create("salidas", showWarnings = FALSE)

CLAVE_ENTIDAD <- "29"                                    # 29 = Tlaxcala
CAPA_MUNICIPIOS <- file.path("datos", "29_tlaxcala", "29mun.shp")
NOMBRE_CAPITAL <- "Tlaxcala"                             # municipio capital


# ---- Paso 1. Lectura de los registros de nacimientos -------------------------

# stringsAsFactors = FALSE conserva las claves como texto
datos2020 <- read.csv(file.path("datos", "sinac_2020.csv"), header = TRUE,
                      sep = ",", encoding = "latin1", stringsAsFactors = FALSE)
datos2025 <- read.csv(file.path("datos", "Nacimientos_2025.csv"), header = TRUE,
                      sep = ",", encoding = "latin1", stringsAsFactors = FALSE)
dim(datos2020)
dim(datos2025)


# ---- Paso 2. Conteo por municipio con la clave geoestadística ----------------

# Función: construye CVEGEO (2 dígitos de entidad + 3 de municipio), conserva
# la entidad de interés y cuenta los nacimientos por municipio de residencia.
preparar_datos <- function(df, anio, clave_entidad = CLAVE_ENTIDAD) {
  df %>%
    mutate(
      ENTIDAD   = sprintf("%02d", as.integer(ENTIDADRESIDENCIA)),
      MUNICIPIO = sprintf("%03d", as.integer(MUNICIPIORESIDENCIA)),
      CVEGEO    = paste0(ENTIDAD, MUNICIPIO)
    ) %>%
    filter(ENTIDAD == clave_entidad) %>%
    count(CVEGEO, name = paste0("nac_", anio))
}

conteo_2020 <- preparar_datos(datos2020, "2020")
conteo_2025 <- preparar_datos(datos2025, "2025")
head(conteo_2025)


# ---- Paso 3. Unión con la cartografía municipal ------------------------------

mun <- st_read(CAPA_MUNICIPIOS, quiet = TRUE) %>%
  mutate(CVEGEO = as.character(CVEGEO))
st_crs(mun)$input              # sistema de referencia de coordenadas
nrow(mun)                      # número de municipios

# left_join() conserva todos los municipios del mapa; los registros con
# municipio no especificado (por ejemplo, 999) no encuentran polígono y se
# quedan fuera del mapa.
mapa_nac <- mun %>%
  left_join(conteo_2020, by = "CVEGEO") %>%
  left_join(conteo_2025, by = "CVEGEO") %>%
  mutate(
    nac_2020 = ifelse(is.na(nac_2020), 0, nac_2020),
    nac_2025 = ifelse(is.na(nac_2025), 0, nac_2025),
    cambio_absoluto   = nac_2025 - nac_2020,
    cambio_porcentual = ifelse(nac_2020 > 0, 100 * cambio_absoluto / nac_2020, NA)
  )

# Registros que no se pudieron asignar a un municipio del mapa
cat("Sin municipio en el mapa (2025):",
    sum(conteo_2025$nac_2025[!conteo_2025$CVEGEO %in% mun$CVEGEO]), "\n")
cat("Total en el mapa 2020:", sum(mapa_nac$nac_2020), "\n")
cat("Total en el mapa 2025:", sum(mapa_nac$nac_2025), "\n")


# ---- Paso 4. Mapas temáticos -------------------------------------------------

mapa_2020 <- ggplot(mapa_nac) +
  geom_sf(aes(fill = nac_2020), color = "white", linewidth = 0.2) +
  scale_fill_viridis_c(option = "magma", na.value = "grey90") +
  labs(title = "Nacimientos por municipio de residencia, 2020",
       fill = "Nacimientos") +
  theme_minimal()
print(mapa_2020)

mapa_2025 <- ggplot(mapa_nac) +
  geom_sf(aes(fill = nac_2025), color = "white", linewidth = 0.2) +
  scale_fill_viridis_c(option = "viridis", na.value = "grey90") +
  labs(title = "Nacimientos por municipio de residencia, 2025",
       fill = "Nacimientos") +
  theme_minimal()
print(mapa_2025)

# Escala divergente centrada en cero para el cambio porcentual
mapa_cambio <- ggplot(mapa_nac) +
  geom_sf(aes(fill = cambio_porcentual), color = "white", linewidth = 0.2) +
  scale_fill_gradient2(low = "#d73027", mid = "#ffffbf", high = "#1a9850",
                       midpoint = 0, na.value = "grey90", name = "% de cambio") +
  labs(title = "Cambio porcentual de los nacimientos, 2020 a 2025") +
  theme_minimal()
print(mapa_cambio)

# Mapa con el nombre de los municipios (centroides de los polígonos)
centroides <- st_coordinates(st_centroid(st_geometry(mapa_nac))) %>%
  as.data.frame() %>%
  bind_cols(st_drop_geometry(mapa_nac))

mapa_nombres <- ggplot(mapa_nac) +
  geom_sf(aes(fill = nac_2025), color = "white", linewidth = 0.2) +
  scale_fill_viridis_c(option = "viridis") +
  geom_text_repel(data = centroides, aes(x = X, y = Y, label = NOMGEO),
                  size = 2.2, max.overlaps = 15, color = "black") +
  labs(title = "Nacimientos por municipio, 2025", fill = "Nacimientos",
       x = NULL, y = NULL) +
  theme_minimal() +
  theme(legend.position = "bottom")
print(mapa_nombres)

ggsave(file.path("salidas", "mapa_nacimientos_2025.png"), mapa_2025,
       width = 7, height = 6, dpi = 300)
ggsave(file.path("salidas", "mapa_cambio_porcentual.png"), mapa_cambio,
       width = 7, height = 6, dpi = 300)


# ---- Paso 5. Medidas descriptivas y distribución -----------------------------

cat("--- Nacimientos 2020 ---\n")
print(summary(mapa_nac$nac_2020))
cat("Desviación estándar:", sd(mapa_nac$nac_2020), "\n")
cat("--- Nacimientos 2025 ---\n")
print(summary(mapa_nac$nac_2025))
cat("Desviación estándar:", sd(mapa_nac$nac_2025), "\n")

# Formato largo: una fila por municipio y año, para graficar ambos años juntos
datos_largos <- mapa_nac %>%
  st_drop_geometry() %>%
  select(NOMGEO, nac_2020, nac_2025) %>%
  pivot_longer(cols = c(nac_2020, nac_2025),
               names_to = "Anio", values_to = "Nacimientos")

ggplot(datos_largos, aes(x = Anio, y = Nacimientos, fill = Anio)) +
  geom_boxplot(alpha = 0.7) +
  scale_fill_manual(values = c("#440154FF", "#21908CFF")) +
  labs(title = "Distribución de los nacimientos por municipio",
       subtitle = "Comparación 2020 y 2025", x = "Año",
       y = "Número de nacimientos") +
  theme_minimal() +
  theme(legend.position = "none")

ggplot(datos_largos, aes(x = Nacimientos, fill = Anio, color = Anio)) +
  geom_histogram(aes(y = after_stat(density)), bins = 20, alpha = 0.6,
                 position = "identity") +
  geom_density(linewidth = 1, alpha = 0.2) +
  scale_fill_manual(values = c(nac_2020 = "#440154FF", nac_2025 = "#FDE725FF")) +
  scale_color_manual(values = c(nac_2020 = "#440154FF", nac_2025 = "#FDE725FF")) +
  facet_wrap(~ Anio, scales = "free_y") +
  labs(title = "Distribución de los nacimientos por municipio",
       subtitle = "Histograma y curva de densidad",
       x = "Número de nacimientos", y = "Densidad") +
  theme_minimal() +
  theme(legend.position = "none")


# ---- Paso 6. Participación municipal: gráficas de pastel ---------------------

total_2020 <- sum(mapa_nac$nac_2020)
total_2025 <- sum(mapa_nac$nac_2025)
es_capital <- mapa_nac$NOMGEO == NOMBRE_CAPITAL      # se identifica por nombre
nac_capital_2020 <- sum(mapa_nac$nac_2020[es_capital])
nac_capital_2025 <- sum(mapa_nac$nac_2025[es_capital])

datos_pastel <- data.frame(
  Region      = c("Municipio capital", "Resto de la entidad"),
  Nacimientos = c(nac_capital_2025, total_2025 - nac_capital_2025)
) %>%
  mutate(Porcentaje = round(100 * Nacimientos / sum(Nacimientos), 2),
         Etiqueta   = paste0(Porcentaje, "%"))

ggplot(datos_pastel, aes(x = "", y = Nacimientos, fill = Region)) +
  geom_bar(stat = "identity", width = 1, color = "white") +
  coord_polar("y", start = 0) +
  geom_text(aes(label = Etiqueta), position = position_stack(vjust = 0.5),
            color = "white", size = 5, fontface = "bold") +
  scale_fill_manual(values = c("#440154FF", "#21908CFF")) +
  labs(title = "Proporción de nacimientos, 2025",
       subtitle = "Municipio capital y resto de la entidad", fill = NULL) +
  theme_void() +
  theme(legend.position = "bottom")

# Los cinco municipios con más nacimientos y el resto agrupado
top_municipios <- mapa_nac %>%
  st_drop_geometry() %>%
  arrange(desc(nac_2025)) %>%
  slice(1:5) %>%
  select(Municipio = NOMGEO, Nacimientos = nac_2025)

datos_pastel_top <- bind_rows(
  top_municipios,
  data.frame(Municipio = "Otros municipios",
             Nacimientos = total_2025 - sum(top_municipios$Nacimientos))
) %>%
  mutate(Porcentaje = round(100 * Nacimientos / sum(Nacimientos), 1),
         Etiqueta   = paste0(Porcentaje, "%"))

ggplot(datos_pastel_top, aes(x = "", y = Nacimientos, fill = Municipio)) +
  geom_bar(stat = "identity", width = 1, color = "white") +
  coord_polar("y", start = 0) +
  geom_text(aes(label = Etiqueta), position = position_stack(vjust = 0.5),
            color = "white", size = 4, fontface = "bold") +
  scale_fill_viridis_d() +
  labs(title = "Distribución de los nacimientos, 2025",
       subtitle = "Cinco municipios con más nacimientos y el resto") +
  theme_void()


# ---- Paso 7. Relación entre periodos: dispersión y correlación ---------------

correlacion <- cor(mapa_nac$nac_2020, mapa_nac$nac_2025, use = "complete.obs")
cat("Coeficiente de correlación de Pearson (r):", round(correlacion, 3), "\n")

ggplot(mapa_nac, aes(x = nac_2020, y = nac_2025)) +
  geom_point(color = "#2c3e50", alpha = 0.7, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, color = "#e74c3c",
              fill = "#e74c3c", alpha = 0.2) +
  geom_text_repel(aes(label = ifelse(nac_2025 > quantile(nac_2025, 0.9),
                                     NOMGEO, "")),
                  size = 3, max.overlaps = 10) +
  labs(title = "Nacimientos por municipio, 2020 y 2025",
       subtitle = paste("Coeficiente de Pearson r =", round(correlacion, 3)),
       x = "Nacimientos en 2020", y = "Nacimientos en 2025") +
  theme_minimal()


# ---- Paso 8. Prueba de proporciones ------------------------------------------

# H0: la proporción de nacimientos en la capital es igual en 2020 y en 2025.
# H1: la proporción es diferente.
conteos <- matrix(c(nac_capital_2020, total_2020 - nac_capital_2020,
                    nac_capital_2025, total_2025 - nac_capital_2025),
                  nrow = 2, byrow = TRUE,
                  dimnames = list(c("2020", "2025"), c("Capital", "Resto")))
conteos
prueba <- prop.test(conteos)
print(prueba)

if (prueba$p.value < 0.05) {
  cat("Se rechaza H0: la proporción en la capital cambió (p < 0.05).\n")
} else {
  cat("No se rechaza H0: no hay evidencia de un cambio en la proporción.\n")
}


# ---- Paso 9. Matriz de correlaciones de las variables del registro -----------

# Los registros usan códigos como 99, 999 o 9999 para "no especificado".
# Se convierten en NA los valores fuera de un intervalo plausible; revise los
# códigos en el diccionario de datos antes de ajustar los límites.
limpiar_rango <- function(x, minimo, maximo) {
  x <- suppressWarnings(as.numeric(as.character(x)))
  x[x < minimo | x > maximo] <- NA
  x
}

datos_cor <- datos2025 %>%
  transmute(
    Edad_Madre        = limpiar_rango(EDAD, 10, 60),
    Num_Embarazos     = limpiar_rango(NUMEROEMBARAZOS, 1, 25),
    Hijos_Vivos       = limpiar_rango(HIJOSNACIDOSVIVOS, 0, 25),
    Hijos_Sobrevivientes = limpiar_rango(HIJOSSOBREVIVIENTES, 0, 25),
    Edad_Padre        = limpiar_rango(EDADPADRE, 10, 90),
    Semanas_Gestacion = limpiar_rango(EDADGESTACIONAL, 20, 45),
    Peso_Nacer        = limpiar_rango(PESO, 300, 6000),
    Talla_Nacer       = limpiar_rango(TALLA, 20, 65)
  ) %>%
  na.omit()
nrow(datos_cor)                     # registros completos usados

# Spearman no supone normalidad y es menos sensible a valores extremos
matriz_cor <- cor(datos_cor, method = "spearman")
print(round(matriz_cor, 2))

corrplot(matriz_cor, method = "color", type = "upper", order = "hclust",
         addCoef.col = "black", tl.col = "black", tl.srt = 45, diag = FALSE,
         number.cex = 0.7, tl.cex = 0.8,
         col = colorRampPalette(c("#BB4444", "#EE9988", "#FFFFFF",
                                  "#77AADD", "#4477AA"))(200),
         title = "Matriz de correlaciones de Spearman", mar = c(0, 0, 2, 0))


# ---- Paso 10. Guardar los resultados -----------------------------------------

tabla_resumen <- mapa_nac %>%
  st_drop_geometry() %>%
  select(CVEGEO, NOMGEO, nac_2020, nac_2025, cambio_absoluto, cambio_porcentual) %>%
  arrange(desc(nac_2025))
write.csv(tabla_resumen, file.path("salidas", "nacimientos_municipio.csv"),
          row.names = FALSE)

# El objeto espacial se guarda para las prácticas 16 y 17
saveRDS(mapa_nac, file.path("salidas", "mapa_nacimientos.rds"))
