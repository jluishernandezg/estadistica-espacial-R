# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 9. Estadística descriptiva (II): visualización
# Archivo:     scripts/practica09_descriptiva_graficos.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: gráficos para una variable y gráficos x-y con R base, argumentos
#              de línea, títulos y ejes, superposición de gráficos y
#              composición de gráficos con ggplot2.
# Entrada:     Table-I.1.txt (internet)
# Salida:      gráficos en pantalla
# Paquetes:    ggplot2
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Paso 1. Gráficos para una variable --------------------------------------

edad     <- c(18, 19, NA, 18, 24, 17, 22, 15, 22, 25)
sexo     <- factor(c(0, 1, 0, 0, 1, 0, 0, 1, 1, 0),
                   levels = c(0, 1), labels = c("Hombre", "Mujer"))
estudios <- factor(c(1, 2, 0, 1, 3, 2, 3, 1, 2, 3), levels = 0:3,
                   labels = c("Sin estudios", "Estudios Primarios",
                              "Estudios Secundarios", "Estudios Superiores"))

pie(table(estudios))

barplot(table(sexo))

hist(edad)

boxplot(edad ~ sexo)

barplot(table(sexo), main = "Personas por sexo", ylab = "Frecuencia",
        col = c("steelblue", "darkorange"))
hist(edad, main = "Distribución de la edad", xlab = "Edad (años)",
     ylab = "Frecuencia", col = "lightgray", breaks = 5)


# ---- Paso 2. Gráficos x-y ----------------------------------------------------

x <- -3:3
y <- x^2
plot(x, y)

plot(x, y, "l")

x <- seq(-3, 3, 0.1)
y <- x^2
plot(x, y, "l")

x <- 0:10
y <- x^2
par(mfrow = c(3, 3), mar = c(3, 3, 2, 1))
for (t in c("p", "l", "b", "c", "o", "h", "s", "S", "n")) {
  plot(x, y, type = t, main = paste0('type = "', t, '"'), xlab = "", ylab = "")
}
par(mfrow = c(1, 1))


# ---- Paso 3. Ancho, tipo y color de línea ------------------------------------

x <- seq(-3, 3, 0.1)
y <- x^2
plot(x, y)
plot(x, y, "l")
plot(x, y, "l", lwd = 3)
plot(x, y, "l", lwd = 3, lty = 3)
plot(x, y, "l", lwd = 3, lty = 3, col = 3)

x <- 1:5
y <- c(150, 300, 600, 700, 500)
par(mfrow = c(2, 3), mar = c(3, 3, 2, 1))
for (k in 1:6) {
  plot(x, y, type = "l", lty = k, lwd = 2, main = paste("lty =", k),
       xlab = "", ylab = "")
}
par(mfrow = c(1, 1))


# ---- Paso 4. Títulos, etiquetas y límites de los ejes ------------------------

x <- runif(50, 0, 4)
y <- runif(50, 0, 4)
plot(x, y, main = "Título principal", sub = "subtítulo",
     xlab = "eje x", ylab = "eje y", xlim = c(-5, 5), ylim = c(-5, 5))


# ---- Paso 5. Superposición de gráficos ---------------------------------------

x <- seq(-3, 3, 0.1)
plot(x, x^2, type = "l", lwd = 2, col = "steelblue",
     main = "Comparación de funciones", ylab = "y")
lines(x, 2 * x + 3, lwd = 2, lty = 2, col = "darkorange")
legend("top", legend = c("y = x^2", "y = 2x + 3"),
       col = c("steelblue", "darkorange"), lty = c(1, 2), lwd = 2)


# ---- Composición de gráficos: ggplot2 ----------------------------------------

library(ggplot2)
direcc <- "https://dcsh.izt.uam.mx/proyectos/r/wp-content/uploads/2023/09/Table-I.1.txt"
tI.1 <- read.table(direcc, skip = 6, header = FALSE)
colnames(tI.1) <- c("Year", "Y", "X")   # año, consumo (Y) y PIB (X)
head(tI.1)

ggplot(data = tI.1, aes(x = X, y = Y)) +
  geom_point() +
  labs(title = "Relación PIB y Consumo") +
  theme_minimal()

library(ggplot2)
municipios <- data.frame(
  municipio = c("Mpio. A", "Mpio. B", "Mpio. C", "Mpio. D", "Mpio. E", "Mpio. F"),
  poblacion = c(78000, 98000, 41000, 15000, 27000, 9000),
  unidades  = c(5200, 4100, 1300, 420, 980, 260),
  region    = c("Centro", "Oriente", "Norte", "Centro", "Oriente", "Norte"))
municipios$ue_1000 <- 1000 * municipios$unidades / municipios$poblacion

ggplot(municipios, aes(x = reorder(municipio, ue_1000), y = ue_1000,
                       fill = region)) +
  geom_col() +
  coord_flip() +
  labs(title = "Unidades económicas por cada mil habitantes",
       x = NULL, y = "Unidades económicas por 1000 habitantes",
       fill = "Región") +
  theme_minimal()

# Se usa el data frame tI.1 leído en el bloque anterior
library(ggplot2)

ggplot(data = tI.1, aes(x = X, y = Y)) +
  # 1. Capa de puntos (puntos grandes y semitransparentes)
  geom_point(color = "#2c3e50", size = 3, alpha = 0.8) +
  # 2. Capa de etiquetas de texto (el año junto a cada punto)
  geom_text(aes(label = Year),
            vjust = -1,      # se sube un poco para no encimarse con el punto
            size = 3,        # tamaño de la letra
            color = "#7f8c8d") +
  # 3. Capa de línea de tendencia (regresión lineal)
  geom_smooth(method = "lm", formula = y ~ x, color = "#e74c3c",
              fill = "#fadbd8", se = TRUE) +
  # 4. Títulos y etiquetas
  labs(
    title = "Relación entre el PIB y el Consumo Personal",
    subtitle = "Estados Unidos, 1982-1996 (miles de millones de dólares de 1992)",
    x = "Producto Interno Bruto (X)",
    y = "Gasto de Consumo Personal (Y)",
    caption = "Fuente: Gujarati, Basic Econometrics. Tabla I.1"
  ) +
  # 5. Tema visual
  theme_minimal(base_size = 12) +
  # 6. Personalizaciones finas del tema (opcional)
  theme(
    plot.title = element_text(face = "bold", color = "#2c3e50", size = 14),
    plot.subtitle = element_text(color = "#7f8c8d", size = 11),
    panel.grid.minor = element_blank(),   # quita la cuadrícula menor
    axis.title = element_text(face = "italic")
  )
