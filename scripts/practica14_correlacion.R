# ==============================================================================
# Manual de prácticas: Estadística espacial con R
# Práctica 14. Correlación
# Archivo:     scripts/practica14_correlacion.R
# Autor(es):
# Versión:     1.0 (noviembre de 2026)
# ------------------------------------------------------------------------------
# Descripción: covarianza, coeficientes de Pearson, Spearman y Kendall,
#              cuarteto de Anscombe, matriz de correlaciones y correlación
#              parcial.
# Entrada:     bases anscombe (R) y Produc (plm)
# Salida:      —
# Paquetes:    plm, ggplot2, reshape2
# Requisitos:  R 4.3 o posterior. Ejecutar desde la carpeta raíz del proyecto.
# ==============================================================================


# ---- Covarianza y correlación de Pearson -------------------------------------

x <- c(0, 1, 2, 3, 4, 5)
y <- c(3, 5, 7, 6, 11, 18)
cov(x, y)
cov(x, y) / (sd(x) * sd(y))      # correlación a partir de la fórmula
cor(x, y)
cor(x, y)^2                      # coincide con el R^2 de la regresión
cor.test(x, y)


# ---- Pearson frente a Spearman y Kendall -------------------------------------

iguanas <- data.frame(
  longitud = c(5.5, 9.5, 11.8, 12.9, 13.7, 14.4, 17.8, 18.3, 18.9, 22.2, 22.2,
               23.3, 23.0, 25.1, 26.6, 26.6, 27.7, 28.1),
  peso     = c(5.1, 25.1, 50.2, 63.3, 77.9, 107.2, 174.9, 223.6, 228.6, 364.4,
               414.8, 433.1, 445.1, 569.7, 675.5, 756.0, 856.6, 891.1))
cor(iguanas$longitud, iguanas$peso, method = "pearson")
cor(iguanas$longitud, iguanas$peso, method = "spearman")
cor(iguanas$longitud, iguanas$peso, method = "kendall")
cor.test(iguanas$longitud, iguanas$peso, method = "spearman", exact = FALSE)


# ---- La importancia de graficar: el cuarteto de Anscombe ---------------------

sapply(1:4, function(i) cor(anscombe[[paste0("x", i)]], anscombe[[paste0("y", i)]]))
par(mfrow = c(2, 2), mar = c(4, 4, 2, 1))
for (i in 1:4) {
  xi <- anscombe[[paste0("x", i)]]; yi <- anscombe[[paste0("y", i)]]
  plot(xi, yi, pch = 19, col = "steelblue", xlim = c(3, 20), ylim = c(3, 13),
       main = paste0("Conjunto ", i, ": r = ", round(cor(xi, yi), 3)),
       xlab = "x", ylab = "y")
  abline(lm(yi ~ xi), col = "red")
}
par(mfrow = c(1, 1))


# ---- Matriz de correlaciones con datos regionales ----------------------------

library(plm)
data("Produc", package = "plm")
p86 <- subset(Produc, year == 1986,
              select = c(pcap, hwy, water, util, pc, gsp, emp, unemp))
mc <- cor(p86)
round(mc, 2)
library(ggplot2)
library(reshape2)
ggplot(melt(mc), aes(Var1, Var2, fill = value)) +
  geom_tile() +
  geom_text(aes(label = round(value, 2)), size = 3) +
  scale_fill_gradient2(low = "blue", mid = "white", high = "red",
                       limits = c(-1, 1)) +
  labs(title = "Matriz de correlaciones, estados de EE. UU., 1986",
       x = NULL, y = NULL, fill = "r") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

p86$gsp_emp  <- p86$gsp / p86$emp      # productividad
p86$pcap_emp <- p86$pcap / p86$emp     # capital público por trabajador
cor.test(p86$gsp_emp, p86$pcap_emp)
cor.test(p86$gsp_emp, p86$pcap_emp, method = "spearman", exact = FALSE)


# ---- Correlación parcial -----------------------------------------------------

cor(p86$gsp, p86$pcap)
res_gsp  <- residuals(lm(gsp ~ emp, data = p86))
res_pcap <- residuals(lm(pcap ~ emp, data = p86))
cor(res_gsp, res_pcap)        # correlación parcial controlando por empleo
