# Instala los paquetes necesarios (ejecutar una sola vez)
paquetes <- c("readxl", "dplyr", "survival", "openxlsx", "ggplot2")
opcionales <- c("survminer")   # gráficas más bonitas; si falla, se usan gráficas base

faltan <- setdiff(paquetes, rownames(installed.packages()))
if (length(faltan)) install.packages(faltan)

for (p in opcionales) {
  if (!requireNamespace(p, quietly = TRUE)) {
    try(install.packages(p), silent = TRUE)
  }
}
message("Listo.")
