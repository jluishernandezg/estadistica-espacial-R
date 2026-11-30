# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Instalación de los paquetes utilizados en el manual
# Archivo:     scripts/00_instalar_paquetes.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: instala, desde CRAN, los paquetes de R que usan las prácticas y
#              que todavía no están instalados en el equipo.
# Entrada:     ninguna (requiere conexión a internet)
# Salida:      paquetes instalados en la biblioteca de R del usuario
# Paquetes:    los que se listan en el vector "paquetes"
# Requisitos:  R 4.3 o posterior. Ejecutar una sola vez al inicio del curso.
# ==============================================================================


# ---- Paso 1. Paquetes del manual y prácticas en que se usan ------------------

paquetes <- c(
  "readxl",                         # práctica 5 y 6: lectura de archivos de Excel
  "tibble", "dplyr", "tidyr",       # prácticas 6 y 15 a 17: manipulación de tablas
  "moments",                        # práctica 8: asimetría y curtosis
  "ggplot2", "reshape2",            # prácticas 9 y 14 a 17: gráficos y mapas
  "plm",                            # prácticas 13 y 14: base de datos Produc
  "sf",                             # prácticas 15 a 17: datos espaciales
  "spdep",                          # prácticas 16 y 17: autocorrelación espacial
  "viridis", "ggrepel", "corrplot"  # prácticas 15 y 16: colores, etiquetas, correlaciones
)


# ---- Paso 2. Instalar solo los paquetes que falten ---------------------------

faltantes <- paquetes[!paquetes %in% rownames(installed.packages())]
if (length(faltantes) > 0) {
  install.packages(faltantes)
} else {
  cat("Todos los paquetes ya están instalados.\n")
}


# ---- Paso 3. Verificación -----------------------------------------------------

estado <- sapply(paquetes, requireNamespace, quietly = TRUE)
print(data.frame(paquete = paquetes, instalado = estado), row.names = FALSE)
