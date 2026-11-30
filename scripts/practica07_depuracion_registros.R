# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 7. Depuración de registros administrativos: nacimientos
# Archivo:     scripts/practica07_depuracion_registros.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: compara las variables de dos levantamientos, lee un archivo grande
#              con tipos de columna definidos, selecciona y renombra variables,
#              filtra una entidad, recodifica variables categóricas, clasifica la
#              edad de la madre en grupos y obtiene tablas de frecuencias.
# Entrada:     datos/sinac_2020.csv, datos/Nacimientos_2025.csv  (formato SINAC)
#              datos/nacim2025.csv  (registros de nacimientos, 44 variables)
#              Ver datos/README.md para la fuente y el diccionario de datos.
# Salida:      salidas/nacimientos_entidad_29.csv
# Paquetes:    ninguno (solo R base)
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 0. Preparación de la sesión ----------------------------------------

rm(list = ls())
dir.create("salidas", showWarnings = FALSE)
CLAVE_ENTIDAD <- "29"   # clave INEGI de la entidad (29 = Tlaxcala); cámbiela aquí


# ---- Paso 1. Comparar las variables de dos levantamientos --------------------

datos2020 <- read.csv(file.path("datos", "sinac_2020.csv"),
                      header = TRUE, sep = ",", encoding = "latin1")
datos2025 <- read.csv(file.path("datos", "Nacimientos_2025.csv"),
                      header = TRUE, sep = ",", encoding = "latin1")

v2020 <- names(datos2020)
v2025 <- names(datos2025)

cat("VARIABLES COMUNES:\n")
print(intersect(v2020, v2025))      # están en ambos años
cat("\nSOLO EN 2020:\n")
print(setdiff(v2020, v2025))        # están en 2020 pero no en 2025
cat("\nSOLO EN 2025:\n")
print(setdiff(v2025, v2020))        # están en 2025 pero no en 2020

rm(datos2020, datos2025)            # libera memoria: no se usan más adelante


# ---- Paso 2. Lectura con tipos de columna definidos --------------------------

# Definir el tipo de cada columna evita que R pierda los ceros a la izquierda
# de las claves (por ejemplo, "09") y acelera la lectura de archivos grandes.
tipos_columnas <- c(
  "character", "character", "character", "integer",   #  1-4: lugar de registro
  "character", "character", "character", "integer",   #  5-8: lugar de residencia
  "character", "character", "character", "integer",   # 9-12: lugar de ocurrencia
  rep("integer", 32)                                  # 13-44: resto de variables
)
length(tipos_columnas)              # debe ser 44

datos <- read.csv(file.path("datos", "nacim2025.csv"),
                  header = TRUE, sep = ",",
                  colClasses = tipos_columnas,
                  fill = TRUE,        # completa filas incompletas al final
                  encoding = "latin1")

# Si hay comas sobrantes al final de las líneas, R crea columnas vacías extra
if (ncol(datos) > 44) {
  datos <- datos[, 1:44]
}
str(datos)


# ---- Paso 3. Selección y renombrado de variables -----------------------------

variables <- c("ENT_RESID", "MUN_RESID", "SEXO", "EDAD_MADN", "EDAD_PADN",
               "ESCOL_MAD", "ESCOL_PAD", "ANO_NAC")
nacimientos <- datos[, variables]

names(nacimientos) <- c("Entidad", "Municipio", "Sexo_Bebe", "Edad_Madre",
                        "Edad_Padre", "Escolaridad_Madre", "Escolaridad_Padre",
                        "Anio_Nacimiento")
str(nacimientos)
rm(datos)                           # se borra la base completa


# ---- Paso 4. Filtrar los registros de una entidad ----------------------------

nac_ent <- nacimientos[nacimientos$Entidad == CLAVE_ENTIDAD, ]
nrow(nac_ent)                       # número de nacimientos en la entidad
head(nac_ent)


# ---- Paso 5. Recodificar variables categóricas -------------------------------

# Catálogo de escolaridad: códigos 1 a 8; cualquier otro código se trata como
# "No especificado" (código 9). Verifique el catálogo en el diccionario de datos.
etiquetas_escolaridad <- c("Sin escolaridad", "De 1 a 3 anios de primaria",
                           "De 4 a 5 anios de primaria", "Primaria completa",
                           "Secundaria o equivalente", "Preparatoria o equivalente",
                           "Profesional", "Otra", "No especificado")

recodificar_escolaridad <- function(codigo) {
  codigo[is.na(codigo) | !(codigo %in% 1:8)] <- 9
  factor(codigo, levels = 1:9, labels = etiquetas_escolaridad)
}

nac_ent$Escolaridad_Madre_Texto <- recodificar_escolaridad(nac_ent$Escolaridad_Madre)
nac_ent$Escolaridad_Padre_Texto <- recodificar_escolaridad(nac_ent$Escolaridad_Padre)
table(nac_ent$Escolaridad_Madre_Texto)


# ---- Paso 6. Grupos de edad de la madre --------------------------------------

# El código 99 de la edad corresponde a "no especificado".
clasificar_edad_madre <- function(edad) {
  grupo <- ifelse(edad < 15, "Menor de 15 anios",
           ifelse(edad <= 19, "15 a 19 anios",
           ifelse(edad <= 98, "20 anios o mas", "No especificado")))
  grupo[is.na(edad)] <- "No especificado"
  factor(grupo, levels = c("Menor de 15 anios", "15 a 19 anios",
                           "20 anios o mas", "No especificado"))
}

nac_ent$Grupo_Edad_Madre <- clasificar_edad_madre(nac_ent$Edad_Madre)

# Nacimientos de madres menores de 15 años y de 15 a 19 años.
# which() descarta los NA de la condición; sin él, cada NA agrega una fila vacía.
menores_15 <- nac_ent[which(nac_ent$Edad_Madre < 15), ]
madres_15_19 <- nac_ent[which(nac_ent$Edad_Madre >= 15 & nac_ent$Edad_Madre <= 19), ]
cat("Nacimientos de madres menores de 15 años:", nrow(menores_15), "\n")
cat("Nacimientos de madres de 15 a 19 años:", nrow(madres_15_19), "\n")


# ---- Paso 7. Tablas de frecuencias -------------------------------------------

tabla_edades <- table(nac_ent$Grupo_Edad_Madre)
print(tabla_edades)                              # frecuencias absolutas
round(100 * prop.table(tabla_edades), 2)         # porcentajes

# Tabla cruzada: grupo de edad de la madre por escolaridad
tabla_cruzada <- table(nac_ent$Grupo_Edad_Madre, nac_ent$Escolaridad_Madre_Texto)
print(tabla_cruzada)
round(100 * prop.table(tabla_cruzada, margin = 1), 1)   # % por fila


# ---- Paso 8. Guardar la base depurada ----------------------------------------

write.csv(nac_ent,
          file.path("salidas", paste0("nacimientos_entidad_", CLAVE_ENTIDAD, ".csv")),
          row.names = FALSE)
