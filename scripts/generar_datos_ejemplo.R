# ============================================================
# Genera un Excel SINTÉTICO (datos inventados) para probar el pipeline.
# Una hoja por año de emisión. Ejecutar:  Rscript scripts/generar_datos_ejemplo.R
# ============================================================
library(openxlsx)
set.seed(2026)

anios <- 2018:2022
fecha_corte <- as.Date("2025-12-31")
wb <- createWorkbook()

for (a in anios) {
  n <- sample(150:250, 1)
  inicio <- as.Date(paste0(a, "-01-01")) + sample(0:364, n, replace = TRUE)
  edad   <- sample(25:70, n, replace = TRUE)
  tipo   <- sample(c("Individual", "Colectivo", "Fianza"), n, replace = TRUE)
  suma   <- round(rlnorm(n, meanlog = 12, sdlog = 0.7))

  # Tiempo hasta el evento (Weibull) con riesgo creciente con la edad
  lp <- 0.02 * (edad - 45) + ifelse(tipo == "Colectivo", -0.3, 0)
  t_evento <- rweibull(n, shape = 1.3, scale = 1500 * exp(-lp))
  fin_evento <- inicio + round(t_evento)

  evento <- as.integer(fin_evento <= fecha_corte)
  fecha_fin <- as.Date(ifelse(evento == 1, fin_evento, NA), origin = "1970-01-01")

  df <- data.frame(id_poliza = sprintf("P%d-%04d", a, seq_len(n)),
                   fecha_inicio = inicio, fecha_fin = fecha_fin, evento = evento,
                   edad_asegurado = edad, tipo_poliza = tipo, suma_asegurada = suma)
  addWorksheet(wb, as.character(a))
  writeData(wb, as.character(a), df)
  addStyle(wb, as.character(a), createStyle(numFmt = "yyyy-mm-dd"),
           rows = 2:(n + 1), cols = 2:3, gridExpand = TRUE)
}

dir.create("data", showWarnings = FALSE)
saveWorkbook(wb, "data/polizas.xlsx", overwrite = TRUE)
message("Datos de ejemplo guardados en data/polizas.xlsx")
