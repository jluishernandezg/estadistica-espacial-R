# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 6. Selección, filtrado y ordenamiento de datos
# Archivo:     scripts/practica06_seleccion_filtrado.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: selecciona elementos de un data frame por posición y por nombre,
#              crea variables, ordena y filtra registros con condiciones lógicas,
#              trata valores perdidos (NA) y repite las operaciones con los
#              paquetes tibble y dplyr.
# Entrada:     datos/estados_2020.csv  (una fila por entidad federativa; ver
#              datos/README.md para la descripción de las variables)
# Salida:      salidas/estados_densidad.csv
# Paquetes:    tibble, dplyr
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto
#              (abra el archivo estadistica-espacial-R.Rproj en RStudio).
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())                              # limpia la memoria de trabajo
library(tibble)                              # tablas de datos modernas (paso 8)
library(dplyr)                               # verbos para manipular datos (paso 9)
dir.create("salidas", showWarnings = FALSE)  # carpeta para los resultados


# ---- Paso 1. Lectura de la base de datos -------------------------------------

# encoding = "latin1" respeta los acentos de los archivos guardados desde Excel
datos <- read.csv(file.path("datos", "estados_2020.csv"),
                  header = TRUE, sep = ",", encoding = "latin1")
head(datos)      # primeras seis filas
str(datos)       # tipo de cada variable
class(datos)     # tipo de objeto: "data.frame"
dim(datos)       # número de filas y de columnas


# ---- Paso 2. Selección por posición y por nombre -----------------------------

# La notación es datos[filas, columnas]; un lado vacío significa "todas".
datos[1, 1]           # elemento de la fila 1 y la columna 1
datos[1, 2]           # elemento de la fila 1 y la columna 2
datos[5, 5]           # elemento de la fila 5 y la columna 5
datos[1:10, 1]        # primeras 10 filas de la columna 1
datos[1:10, 1:5]      # primeras 10 filas de las columnas 1 a 5
datos[1:10, ]         # primeras 10 filas, todas las columnas
datos[, 3:5]          # todas las filas de las columnas 3 a 5
datos[, c(1, 2, 4)]   # columnas 1, 2 y 4

# Seleccionar por nombre es más seguro: no depende del orden de las columnas
datos[1:5, c("ENTIDAD", "NOMENT", "POBTOT")]
datos$POBTOT[1:5]     # una columna como vector


# ---- Paso 3. Crear un data frame nuevo y agregar variables -------------------

misdatos <- datos[, c("ENTIDAD", "NOMENT", "POBTOT", "TOTHOG", "SUPERFICIE")]
class(misdatos)       # sigue siendo un data.frame

# Error frecuente: asignar un vector al nombre del data frame lo reemplaza.
# densidad <- datos$POBTOT / datos$SUPERFICIE   # vector numérico
# misdatos <- densidad                           # ¡se pierde el data frame!

# Forma correcta: agregar la variable como una columna nueva con $
misdatos$densidad <- misdatos$POBTOT / misdatos$SUPERFICIE    # hab./km2
misdatos$hab_hogar <- misdatos$POBTOT / misdatos$TOTHOG       # hab./hogar
head(misdatos)


# ---- Paso 4. Ordenamiento ----------------------------------------------------

# order() no ordena: devuelve las POSICIONES de los valores de menor a mayor
order(misdatos$densidad)

# Usar esas posiciones dentro de los corchetes reordena el vector
misdatos$densidad[order(misdatos$densidad)]

# sort() devuelve directamente los valores ordenados
sort(misdatos$densidad)

# Ordenar TODA la tabla: las posiciones van a la izquierda de la coma
misdatos[order(misdatos$densidad), ]

# De mayor a menor con decreasing = TRUE
datos_ordenados <- datos[order(datos$POBTOT, decreasing = TRUE), ]
head(datos_ordenados[, c("NOMENT", "POBTOT")])


# ---- Paso 5. Filtrado con condiciones lógicas --------------------------------

# Comparación de texto con == (doble igual; = es asignación)
estados_muy_alto <- datos[which(datos$NIVELIDH2012 == "Muy alto"), ]
estados_muy_alto[, c("NOMENT", "IDH2012")]

# Comparación con un código numérico: la entidad 29
entidad_29 <- datos[datos$ENTIDAD == 29, ]
print(entidad_29)

# Condición "mayor que"
estados_grandes <- datos[datos$POBTOT > 5000000, ]
cat("Entidades con más de 5 millones de habitantes:\n")  # \n = salto de línea
print(estados_grandes[, c("NOMENT", "POBTOT")])
cat("Número de entidades:", nrow(estados_grandes), "\n")


# ---- Paso 6. Valores perdidos (NA) en los filtros ----------------------------

# is.na() identifica los valores perdidos; ! niega la condición
estados_con_idh <- datos[!is.na(datos$IDH2012), ]
estados_sin_idh <- datos[is.na(datos$IDH2012), c("ENTIDAD", "NOMENT")]
estados_sin_idh

# Una comparación con NA devuelve NA, y datos[NA, ] produce filas vacías.
# Se combina la condición con !is.na() o se usa which(), que descarta los NA.
estados_idh_bajo <- datos[!is.na(datos$IDH2012) & datos$IDH2012 < 0.70, ]
cat("Entidades con IDH menor que 0.70:", nrow(estados_idh_bajo), "\n")


# ---- Paso 7. Filtros combinados: &, | y %in% ---------------------------------

# Y (&): se deben cumplir ambas condiciones
estados_medio_grandes <- datos[which(datos$NIVELIDH2012 == "Medio" &
                                       datos$POBTOT > 1000000), ]

# O (|): basta con que se cumpla una de las condiciones
estados_bajos_o_extensos <- datos[which(datos$NIVELIDH2012 == "Bajo" |
                                          datos$SUPERFICIE > 100000), ]

# %in%: el valor pertenece a una lista (equivale a varias condiciones con |)
region_centro <- datos[datos$ENTIDAD %in% c(9, 15, 21, 29), c("NOMENT", "POBTOT")]
region_centro

# Filtrar filas y seleccionar columnas a la vez
resumen_muy_alto <- datos[which(datos$NIVELIDH2012 == "Muy alto"),
                          c("NOMENT", "IDH2012", "NIVELIDH2012")]
resumen_muy_alto


# ---- Paso 8. Tablas modernas con tibble --------------------------------------

# Un tibble muestra solo las primeras filas y el tipo de cada columna
resumen_tibble <- as_tibble(resumen_muy_alto)
print(resumen_tibble)

mi_tibble <- tibble(
  Estado    = datos$NOMENT,
  Poblacion = datos$POBTOT,
  Densidad  = datos$POBTOT / datos$SUPERFICIE
)
print(mi_tibble)


# ---- Paso 9. Selección, filtrado y nuevas variables con dplyr ----------------

# %>% (tubería) pasa el resultado de una función a la siguiente
misdatos2 <- datos %>%
  select(ENTIDAD, NOMENT, POBTOT, TOTHOG, SUPERFICIE) %>%   # columnas
  mutate(densidad  = POBTOT / SUPERFICIE,                    # nuevas variables
         hab_hogar = POBTOT / TOTHOG) %>%
  arrange(desc(densidad))                                    # orden descendente
head(misdatos2)

# filter() descarta automáticamente las filas con NA en la condición
datos %>%
  filter(IDH2012 < 0.70) %>%
  select(NOMENT, IDH2012, NIVELIDH2012)


# ---- Paso 10. Guardar los resultados -----------------------------------------

write.csv(misdatos2, file.path("salidas", "estados_densidad.csv"),
          row.names = FALSE)

# Para leer archivos de Excel se usa el paquete readxl:
# library(readxl)
# datos_xlsx <- read_excel(file.path("datos", "archivo.xlsx"), sheet = 1)
