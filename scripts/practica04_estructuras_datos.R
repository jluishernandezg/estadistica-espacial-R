# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 4. Matrices, listas, data frames y factores
# Archivo:     scripts/practica04_estructuras_datos.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: creación de matrices, listas y data frames, unión con cbind() y
#              rbind(), factores, nuevas variables, selección, ordenamiento y
#              subconjuntos.
# Entrada:     —
# Salida:      municipios.csv (carpeta del proyecto)
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Matrices y listas -----------------------------------------------

m <- matrix(1:6, nrow = 2, ncol = 3)
m
m[2, 3]               # fila 2, columna 3
dim(m)

info <- list(estado = "Tlaxcala",
             municipios = c("Apizaco", "Huamantla", "Tlaxco"),
             datos = m)
info$estado
info[["municipios"]][2]
str(info)


# ---- Paso 2. Unir vectores y tablas con cbind() y rbind() --------------------

municipio  <- c("Municipio A", "Municipio B", "Municipio C")
poblacion  <- c(78000, 98000, 41000)
superficie <- c(45.2, 357.9, 552.3)

m <- cbind(poblacion, superficie)    # une vectores como columnas
m
class(m)
cbind(municipio, poblacion)          # texto y números: todo se vuelve texto

df <- data.frame(municipio, poblacion, superficie)
nuevo <- data.frame(municipio  = c("Municipio D", "Municipio E"),
                    poblacion  = c(15000, 2000),
                    superficie = c(62.1, 33))
df <- rbind(df, nuevo)               # agrega dos filas con las mismas columnas
df <- cbind(df, region = c("Centro", "Oriente", "Norte", "Centro", "Norte"))   # columna
df


# ---- Paso 3. Actividad: creación de un data frame municipal ------------------

municipio  <- c("Municipio A", "Municipio B", "Municipio C",
                "Municipio D", "Municipio E", "Municipio F")
poblacion  <- c(78000, 98000, 41000, 15000, 27000, 9000)    # habitantes
superficie <- c(45.2, 357.9, 552.3, 62.1, 103.4, 38.7)      # km2
unidades   <- c(5200, 4100, 1300, 420, 980, 260)            # unidades económicas
region     <- factor(c("Centro", "Oriente", "Norte",
                       "Centro", "Oriente", "Norte"))

municipios <- data.frame(municipio, poblacion, superficie, unidades, region)
municipios
str(municipios)

# Nuevas variables
municipios$densidad <- round(municipios$poblacion / municipios$superficie, 1)
municipios$ue_1000  <- round(1000 * municipios$unidades / municipios$poblacion, 2)

# Inspección
head(municipios, 3)
nrow(municipios); ncol(municipios)
summary(municipios)

# Selección de filas y columnas
municipios[2, ]                                  # segunda fila
municipios[, c("municipio", "densidad")]         # dos columnas
municipios[municipios$densidad > 200, ]          # filtro por condición
subset(municipios, region == "Oriente", select = c(municipio, ue_1000))

# Ordenar de mayor a menor densidad
municipios[order(municipios$densidad, decreasing = TRUE), ]

# Promedio de unidades económicas por cada 1000 habitantes, por región
tapply(municipios$ue_1000, municipios$region, mean)

write.csv(municipios, "municipios.csv", row.names = FALSE)
municipios2 <- read.csv("municipios.csv")
str(municipios2)


# ---- Paso 4. Crear subconjuntos ----------------------------------------------

set.seed(24)
mi_df <- data.frame(x = 1:10,
                    y = 11:20,
                    z = 3:12,
                    w = sample(c("Grupo 1", "Grupo 2"), 10, replace = TRUE))
mi_df

subset(mi_df, x > 5)                       # filas con x mayor que 5
subset(mi_df, w == "Grupo 1", select = c(x, z))
mi_df[mi_df$y >= 15 & mi_df$w == "Grupo 2", ]
