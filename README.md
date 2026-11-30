# Estadística espacial con R: programas del manual de prácticas

Conjunto de programas en R que acompaña al *Manual de prácticas: Estadística espacial con R*. Cada práctica del manual tiene un programa en la carpeta `scripts/` que reproduce el código presentado en el apartado «Desarrollo en R», desde los fundamentos de R hasta el análisis exploratorio de datos espaciales (índice de Moran global, indicadores LISA y Getis-Ord Gi\*).

- **Autor: José Luis Hernández González 
- ** Institución: TecNM/Instituto Tecnológico de Apizaco
- **Versión:** 1.0 (noviembre de 2026)
- **Lenguaje:** R (versión 4.3 o posterior)

## Contenido

| Archivo | Práctica | Contenido |
|---|---|---|
| `scripts/00_instalar_paquetes.R` | — | Instala los paquetes del manual que falten |
| `scripts/practica01_instalacion_consola.R` | 1 | Operaciones básicas en la consola de R |
| `scripts/practica02_r_calculadora.R` | 2 | R como calculadora y administración de la memoria |
| `scripts/practica03_vectores.R` | 3 | Creación de vectores, posición, selección y valores faltantes |
| `scripts/practica04_estructuras_datos.R` | 4 | Matrices, listas, data frames y factores |
| `scripts/practica05_lectura_exportacion.R` | 5 | Lectura y exportación de datos |
| `scripts/practica06_seleccion_filtrado.R` | 6 | Selección, filtrado y ordenamiento de datos |
| `scripts/practica07_depuracion_registros.R` | 7 | Depuración de registros administrativos de nacimientos |
| `scripts/practica08_descriptiva_medidas.R` | 8 | Medidas descriptivas y tablas de frecuencia |
| `scripts/practica09_descriptiva_graficos.R` | 9 | Visualización de datos con R base y ggplot2 |
| `scripts/practica10_probabilidad_discretas.R` | 10 | Probabilidad y distribuciones discretas |
| `scripts/practica11_distribuciones_continuas.R` | 11 | Distribuciones normal, uniforme y exponencial |
| `scripts/practica12_inferencia.R` | 12 | Estimación y pruebas de hipótesis |
| `scripts/practica13_regresion.R` | 13 | Regresión simple, múltiple y polinomial |
| `scripts/practica14_correlacion.R` | 14 | Correlación de Pearson, Spearman y Kendall |
| `scripts/practica15_datos_espaciales_mapas.R` | 15 | ESDA (I): cartografía, mapas temáticos y descripción |
| `scripts/practica16_moran_global.R` | 16 | ESDA (II): matriz de pesos, Moran global y diagrama de dispersión |
| `scripts/practica17_lisa_getis_ord.R` | 17 | ESDA (III): indicadores locales LISA y Getis-Ord Gi\* |
| `extras/figuras_conceptuales_esda.R` | 16, 17 | Figuras conceptuales con datos simulados |

## Estructura del repositorio

```
estadistica-espacial-R/
├── README.md
├── estadistica-espacial-R.Rproj   proyecto de RStudio
├── datos/                         archivos de datos (no incluidos; ver datos/README.md)
├── salidas/                       resultados que generan los programas
├── scripts/                       un programa por práctica
└── extras/                        figuras conceptuales
```

## Uso

1. Instale R (https://cran.r-project.org/) y RStudio Desktop (https://posit.co/download/rstudio-desktop/).
2. Descargue o clone este repositorio y abra `estadistica-espacial-R.Rproj` en RStudio. Así, la carpeta de trabajo es la raíz del proyecto y las rutas relativas de los programas funcionan sin cambios.
3. Ejecute una vez `scripts/00_instalar_paquetes.R`.
4. Copie en la carpeta `datos/` los archivos que se describen en `datos/README.md`.
5. Abra el programa de la práctica y ejecútelo completo (botón *Source*) o paso a paso (Ctrl + Enter).

La práctica 15 genera el archivo `salidas/mapa_nacimientos.rds`, que leen las prácticas 16 y 17; por ello debe ejecutarse antes. Las prácticas 1 a 4 y 8 a 14 no requieren archivos externos (la 9 lee un archivo de internet y la 13 y la 14 usan la base `Produc` del paquete plm).

## Convenciones de los programas

- Encabezado con el título del manual, la práctica, el archivo, los autores, la versión, la descripción, las entradas, las salidas, los paquetes y los requisitos.
- Secciones `# ---- Paso N. Título ----`, que coinciden con los pasos del manual y aparecen en el índice del editor de RStudio.
- Rutas relativas con `file.path("datos", ...)` y `file.path("salidas", ...)`.
- Constantes en mayúsculas al inicio (por ejemplo, `CLAVE_ENTIDAD`, `CAPA_MUNICIPIOS`, `VARIABLE`) para adaptar el análisis a otra entidad o variable.

## Licencia

Los derechos de autor corresponden a los autores del manual. La licencia de uso y distribución del código la definen los autores.
