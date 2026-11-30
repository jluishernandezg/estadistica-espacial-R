# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 2. R como calculadora
# Archivo:     scripts/practica02_r_calculadora.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: uso de R como calculadora, asignación de valores, control de los
#              dígitos mostrados, administración de la memoria y mensajes de
#              error frecuentes.
# Entrada:     —
# Salida:      —
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. R como calculadora ----------------------------------------------

3+2
pi
3*pi
3/4
2^2

sqrt(16)        	# Raíz cuadrada
exp(1)          	# Número e
log(100)        	# Logaritmo natural
log10(100)      	# logaritmo base 10
7 %% 3          	# Residuo de la división
round(3 * pi, 2) 	# Redondear a dos decimales


# ---- Paso 2. Almacenar valores en la memoria ---------------------------------

x <- 3.2

x        	#Imprime el valor de x

5 -> y

y		#Imprime el valor de y

x * y		#Cálcula el producto de x por y e imprime el resultado


# ---- Paso 3. Cantidad de dígitos y administración de la memoria --------------

options(digits = 2)
pi
options(digits = 7)   # valor predeterminado

ls()                # lista los objetos almacenados
rm(y)               # Borra el objeto y
rm(list = ls())     # Borra todos los objetos de la memoria


# ---- Paso 4. Algunos mensajes de error ---------------------------------------

# install.packages(c("moments", "ggplot2", "reshape2", "plm", "readxl",
#                    "tibble", "dplyr", "tidyr", "sf", "spdep",
#                    "viridis", "ggrepel", "corrplot"))

# Para instalar todos los paquetes del curso ejecute scripts/00_instalar_paquetes.R
