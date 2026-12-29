# ============================================================
# Análisis de supervivencia de pólizas: Kaplan-Meier + Cox
# Ejecutar desde la raíz del proyecto:  Rscript main.R
# ============================================================

invisible(lapply(c("readxl", "dplyr", "survival", "openxlsx", "ggplot2"),
                 function(p) library(p, character.only = TRUE)))

source("R/00_config.R")
source("R/01_cargar_datos.R")
source("R/02_resumen_polizas.R")
source("R/03_kaplan_meier.R")
source("R/04_cox.R")
source("R/05_exportar.R")

datos   <- cargar_polizas(config)
resumen <- crear_resumen(datos, config)

km <- ajustar_km(datos, config)
print(km$global)
if (!is.null(km$logrank)) print(km$logrank)
graficar_km(km, datos, config)

cox <- ajustar_cox(datos, config)
print(summary(cox$fit))
print(cox$ph)
graficar_cox(cox, config)

exportar_excel(resumen, km, cox, config)
message("Análisis terminado.")
