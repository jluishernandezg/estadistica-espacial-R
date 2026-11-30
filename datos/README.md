# Datos utilizados en las prácticas

Los archivos de datos no se incluyen en el repositorio. Descárguelos de las fuentes oficiales y guárdelos en esta carpeta con los nombres que se indican. Antes de usarlos, revise el diccionario de datos (descriptor) de cada fuente: los nombres de las variables y los códigos de «no especificado» pueden cambiar entre años.

## Archivos

| Archivo | Prácticas | Descripción | Fuente |
|---|---|---|---|
| `estados_2020.csv` | 5, 6 | Una fila por entidad federativa con población, hogares, superficie e índice de desarrollo humano | Elaboración propia con datos del Censo de Población y Vivienda 2020 (INEGI) y del índice de desarrollo humano por entidad |
| `sinac_2020.csv` | 7, 15 | Registros de nacimientos de 2020 (una fila por nacimiento) | Subsistema de Información sobre Nacimientos (SINAC), Secretaría de Salud |
| `Nacimientos_2025.csv` | 7, 15 | Registros de nacimientos de 2025, con la misma estructura que el anterior | SINAC, Secretaría de Salud |
| `nacim2025.csv` | 7 | Registros de nacimientos con 44 variables (claves de registro, residencia y ocurrencia, características de la madre, del padre y del nacimiento) | Estadísticas de natalidad, INEGI |
| `29_tlaxcala/29mun.*` | 15 a 17 | Capa de municipios de la entidad (formato shapefile: `.shp`, `.shx`, `.dbf`, `.prj`) | Marco Geoestadístico, INEGI |

Enlaces:

- INEGI. Censo de Población y Vivienda 2020: https://www.inegi.org.mx/programas/ccpv/2020/
- INEGI. Estadísticas de natalidad: https://www.inegi.org.mx/programas/natalidad/
- INEGI. Marco Geoestadístico: https://www.inegi.org.mx/temas/mg/
- Secretaría de Salud, DGIS. Datos abiertos de nacimientos (SINAC): http://www.dgis.salud.gob.mx/contenidos/basesdedatos/da_nacimientos_gobmx.html

## Variables que usan los programas

### estados_2020.csv

| Variable | Descripción |
|---|---|
| `ENTIDAD` | Clave de la entidad (1 a 32) |
| `NOMENT` | Nombre de la entidad |
| `POBTOT` | Población total |
| `TOTHOG` | Total de hogares |
| `SUPERFICIE` | Superficie en km² |
| `IDH2012` | Índice de desarrollo humano (puede tener valores perdidos) |
| `NIVELIDH2012` | Nivel del índice: Muy alto, Alto, Medio o Bajo |

### sinac_2020.csv y Nacimientos_2025.csv

| Variable | Uso |
|---|---|
| `ENTIDADRESIDENCIA`, `MUNICIPIORESIDENCIA` | Claves de residencia de la madre; con ellas se construye `CVEGEO` |
| `EDAD` | Edad de la madre |
| `NUMEROEMBARAZOS`, `HIJOSNACIDOSVIVOS`, `HIJOSSOBREVIVIENTES` | Historia reproductiva |
| `EDADPADRE` | Edad del padre |
| `EDADGESTACIONAL`, `PESO`, `TALLA` | Semanas de gestación, peso (g) y talla (cm) al nacer |

### nacim2025.csv

| Variable | Uso |
|---|---|
| `ENT_RESID`, `MUN_RESID` | Claves de entidad y municipio de residencia (se leen como texto) |
| `SEXO` | Sexo del nacido |
| `EDAD_MADN`, `EDAD_PADN` | Edad de la madre y del padre (99 = no especificado) |
| `ESCOL_MAD`, `ESCOL_PAD` | Escolaridad de la madre y del padre (códigos 1 a 8; otros = no especificado) |
| `ANO_NAC` | Año de nacimiento |

### 29mun.shp

| Variable | Uso |
|---|---|
| `CVEGEO` | Clave geoestadística municipal (5 caracteres); llave de unión con los conteos |
| `NOMGEO` | Nombre del municipio |

Para trabajar con otra entidad, descargue su capa municipal y cambie las constantes `CLAVE_ENTIDAD`, `CAPA_MUNICIPIOS` y `NOMBRE_CAPITAL` al inicio de las prácticas 7 y 15.
