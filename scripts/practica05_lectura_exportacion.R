# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 5. Lectura y exportación de datos
# Archivo:     scripts/practica05_lectura_exportacion.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: carpeta de trabajo, lectura de archivos de texto, CSV, de
#              internet y de Excel, exploración de los datos, codificación de
#              caracteres y exportación a CSV.
# Entrada:     archivos CSV propios (ejemplos), Table-I.1.txt (internet),
#              datos/estados_2020.csv
# Salida:      Tabla_I.1.csv (carpeta del proyecto)
# Paquetes:    readxl
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================
# Nota: las líneas que inician con "# " en las secciones de lectura usan
# archivos de ejemplo del equipo de cada estudiante (rutas, file.choose(),
# base1.csv). Cambie la ruta por la de su archivo y quite el símbolo #.


# ---- Lectura de datos --------------------------------------------------------

# Sintaxis general de la función (no se ejecuta tal cual)
# read.table(file, header = FALSE, sep = "", dec = ".", ...)


# ---- Carpeta de trabajo ------------------------------------------------------

getwd()                                          # carpeta de trabajo actual
# setwd("C:/Users/mi_usuario/Documents/curso_R")   # use / y no \
list.files()                                     # archivos que contiene


# ---- Lectura de un archivo de texto o CSV ------------------------------------

# datos <- read.table(file = "C:/Users/mi_usuario/Desktop/base1.csv",
#                     header = TRUE, sep = ",")
# datos

# datos <- read.table(file.choose(), header = TRUE, sep = ",")

# datos <- read.table("graficos de control.csv", header = TRUE, sep = ",")

# datos <- read.csv("base1.csv")                            # header = TRUE y sep = "," por defecto
# datos <- read.csv("base1.csv", fileEncoding = "latin1")   # si los acentos aparecen mal


# ---- Visualizar y explorar los datos -----------------------------------------

# as.data.frame(datos)
# datos[1]          # primera columna, como data frame
# datos$M1          # columna M1, como vector

# pairs(x = datos)


# ---- Lectura desde una dirección de internet ---------------------------------

# Lectura de datos de la página https://dcsh.izt.uam.mx/proyectos/r/?page_id=64
# Cadena de texto con la dirección del archivo Table-I.1.txt
direcc <- "https://dcsh.izt.uam.mx/proyectos/r/wp-content/uploads/2023/09/Table-I.1.txt"

# Los datos se almacenan directamente como un data frame. Se omiten las
# primeras 6 líneas (skip = 6) y el archivo no trae nombres de variables
# (header = FALSE)
datos <- read.table(direcc, skip = 6, header = FALSE)
head(datos)   # primeras seis filas
dim(datos)    # número de filas y de columnas

# R asigna los nombres V1, V2 y V3; se cambian con colnames()
colnames(datos) <- c("Year", "Y", "X")

# Guardar en la carpeta de trabajo actual
write.csv(datos, file = "Tabla_I.1.csv", row.names = FALSE)

# write.csv(datos, file = "C:/Users/mi_usuario/Documents/curso_R/Tabla_I.1.csv",
#           row.names = FALSE)


# ---- Codificación de caracteres en datos públicos ----------------------------

datos <- read.csv(file.path("datos", "estados_2020.csv"), sep = ",", header = TRUE, encoding = "latin1")
if (interactive()) View(datos)   # abre la tabla en una pestaña de RStudio


# ---- Lectura de archivos de Excel --------------------------------------------

# install.packages("readxl")   # solo la primera vez
library(readxl)
# datos_xlsx <- read_excel("archivo.xlsx", sheet = 1)   # primera hoja del libro
