# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 3. Vectores
# Archivo:     scripts/practica03_vectores.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: creación de vectores, funciones y operaciones elemento por
#              elemento, selección de elementos por posición y por condición, y
#              valores faltantes (NA).
# Entrada:     —
# Salida:      —
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Creación de vectores --------------------------------------------

x <- -3:3
x
y <- 0:5
y

c(2, 3, 5, 7) -> datos
length(datos)
length(x)
length(y)

x <- seq(-3, 3, .1)
x


# ---- Paso 2. Funciones y operaciones con vectores ----------------------------

sum(datos); prod(datos); min(datos); max(datos)
datos * 2            # operación elemento por elemento
datos + 10           # se suma 10 a cada elemento


# ---- Paso 3. Posición y selección de elementos -------------------------------

datos[3]             # elemento en la posición 3
datos[c(1, 4)]       # elementos en las posiciones 1 y 4
datos[-1]            # todos, excepto el de la posición 1
datos > 3            # vector lógico: ¿cada elemento es mayor que 3?
datos[datos > 3]     # elementos que cumplen la condición
which(datos > 3)     # posiciones de los elementos que la cumplen

poblacion <- c(78000, 98000, 41000, 15000, 27000, 9000)
poblacion[2]                     # Segundo elemento
poblacion[c(1, 3)]               # Primero y tercero
poblacion[-1]                    # Todos excepto el primero
poblacion[poblacion > 30000]     # Los que cumplen una condición


# ---- Paso 4. Valores faltantes (NA) ------------------------------------------

datos <- c(5200, NA, 1300, 420)
mean(datos)
mean(datos, na.rm = TRUE)
is.na(datos)
sum(is.na(datos))                   # número de valores faltantes
