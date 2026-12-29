# ============================================================
# 03. Kaplan-Meier (global y por estrato) + prueba log-rank
# ============================================================

ajustar_km <- function(datos, cfg) {
  km_global <- survival::survfit(survival::Surv(tiempo, evento) ~ 1, data = datos)

  km_estrato <- logrank <- NULL
  if (!is.null(cfg$estrato_km) && cfg$estrato_km %in% names(datos) &&
      dplyr::n_distinct(datos[[cfg$estrato_km]]) > 1) {
    f <- stats::as.formula(paste("survival::Surv(tiempo, evento) ~", cfg$estrato_km))
    km_estrato <- survival::survfit(f, data = datos)
    logrank    <- survival::survdiff(f, data = datos)
  }

  list(global = km_global, estrato = km_estrato, logrank = logrank)
}

tabla_km <- function(fit) {
  s <- summary(fit)
  out <- data.frame(
    tiempo = s$time, n_riesgo = s$n.risk, n_eventos = s$n.event,
    n_censurados = s$n.censor, supervivencia = round(s$surv, 4),
    ic_inf = round(s$lower, 4), ic_sup = round(s$upper, 4)
  )
  if (!is.null(s$strata)) out <- cbind(estrato = as.character(s$strata), out)
  out
}

graficar_km <- function(km, datos, cfg) {
  dir.create(file.path(cfg$dir_salida, "figuras"), showWarnings = FALSE, recursive = TRUE)
  xlab <- paste0("Tiempo (", cfg$unidad_tiempo, ")")
  usa_surv <- requireNamespace("survminer", quietly = TRUE)

  guardar <- function(fit, archivo, titulo, pval = FALSE) {
    ruta <- file.path(cfg$dir_salida, "figuras", archivo)
    if (usa_surv) {
      g <- survminer::ggsurvplot(fit, data = datos, conf.int = is.null(fit$strata),
                                 risk.table = TRUE, pval = pval, xlab = xlab,
                                 ylab = "Probabilidad de supervivencia", title = titulo,
                                 ggtheme = ggplot2::theme_minimal())
      png(ruta, width = 1600, height = 1200, res = 150); print(g); dev.off()
    } else {
      png(ruta, width = 1600, height = 1200, res = 150)
      plot(fit, xlab = xlab, ylab = "Probabilidad de supervivencia", main = titulo,
           conf.int = is.null(fit$strata), mark.time = TRUE,
           col = if (is.null(fit$strata)) "#2E86AB" else seq_along(fit$strata))
      if (!is.null(fit$strata))
        legend("bottomleft", legend = sub(".*=", "", names(fit$strata)),
               col = seq_along(fit$strata), lty = 1, bty = "n")
      dev.off()
    }
    message("Figura guardada: ", ruta)
  }

  guardar(km$global, "km_global.png", "Kaplan-Meier: todas las pólizas")
  if (!is.null(km$estrato))
    guardar(km$estrato, "km_por_estrato.png",
            paste("Kaplan-Meier por", cfg$estrato_km), pval = TRUE)
}
