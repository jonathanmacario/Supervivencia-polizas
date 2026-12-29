# ============================================================
# 05. Exportar resultados a Excel
# ============================================================

exportar_excel <- function(resumen, km, cox, cfg, archivo = "resultados_supervivencia.xlsx") {
  dir.create(cfg$dir_salida, showWarnings = FALSE, recursive = TRUE)
  wb <- openxlsx::createWorkbook()

  est_head <- openxlsx::createStyle(fontName = "Arial", fontSize = 11, textDecoration = "bold",
                                    fgFill = "#2E86AB", fontColour = "white",
                                    halign = "center", border = "Bottom")
  est_ev  <- openxlsx::createStyle(fontName = "Arial", fontSize = 10, fontColour = "#C0392B")
  est_cen <- openxlsx::createStyle(fontName = "Arial", fontSize = 10, fontColour = "#27AE60")
  est_fecha <- openxlsx::createStyle(numFmt = "yyyy-mm-dd")

  agregar <- function(nombre, df) {
    openxlsx::addWorksheet(wb, nombre)
    openxlsx::writeData(wb, nombre, df, withFilter = TRUE)
    openxlsx::addStyle(wb, nombre, est_head, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
    openxlsx::setColWidths(wb, nombre, cols = seq_len(ncol(df)), widths = "auto")
    openxlsx::freezePane(wb, nombre, firstRow = TRUE)
  }

  # 1) Resumen de pólizas: inicio, fin y censura
  agregar("Resumen_Polizas", resumen$detalle)
  d <- resumen$detalle
  cols_fecha <- which(names(d) %in% c("fecha_inicio", "fecha_fin_observada"))
  openxlsx::addStyle(wb, "Resumen_Polizas", est_fecha, rows = 2:(nrow(d) + 1),
                     cols = cols_fecha, gridExpand = TRUE, stack = TRUE)
  openxlsx::addStyle(wb, "Resumen_Polizas", est_ev,
                     rows = which(d$evento == 1L) + 1, cols = seq_len(ncol(d)),
                     gridExpand = TRUE, stack = TRUE)
  openxlsx::addStyle(wb, "Resumen_Polizas", est_cen,
                     rows = which(d$evento == 0L) + 1, cols = seq_len(ncol(d)),
                     gridExpand = TRUE, stack = TRUE)

  agregar("Resumen_por_Anio", resumen$por_anio)

  # 2) Kaplan-Meier
  agregar("KM_Global", tabla_km(km$global))
  if (!is.null(km$estrato)) {
    agregar("KM_por_Estrato", tabla_km(km$estrato))
    agregar("LogRank", data.frame(
      chi_cuadrada = round(km$logrank$chisq, 4),
      gl = length(km$logrank$n) - 1,
      p_valor = signif(1 - stats::pchisq(km$logrank$chisq, length(km$logrank$n) - 1), 3)))
  }

  # 3) Cox
  agregar("Cox_Coeficientes", cox$tabla)
  agregar("Cox_Proporcionalidad", cox$tabla_ph)
  agregar("Cox_Ajuste", data.frame(n = cox$n, eventos = cox$eventos,
                                   concordancia = cox$concordancia))

  ruta <- file.path(cfg$dir_salida, archivo)
  openxlsx::saveWorkbook(wb, ruta, overwrite = TRUE)
  message("Excel guardado: ", ruta)
  invisible(ruta)
}
