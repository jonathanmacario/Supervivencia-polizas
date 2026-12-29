# ============================================================
# 04. Modelo de riesgos proporcionales de Cox
# ============================================================

ajustar_cox <- function(datos, cfg) {
  covs <- intersect(cfg$covariables_cox, names(datos))
  omitidas <- setdiff(cfg$covariables_cox, covs)
  if (length(omitidas))
    warning("Covariables no encontradas (se omiten): ", paste(omitidas, collapse = ", "))
  if (length(covs) == 0) stop("No hay covariables válidas para el modelo de Cox.")

  # Texto -> factor; año de emisión como factor (comparación vs. el primer año)
  datos <- datos |>
    dplyr::mutate(dplyr::across(dplyr::where(is.character), as.factor))
  if ("anio_emision" %in% covs) datos$anio_emision <- factor(datos$anio_emision)

  # Solo casos completos en las covariables usadas
  datos_modelo <- datos[stats::complete.cases(datos[, c("tiempo", "evento", covs)]), ]
  if (nrow(datos_modelo) < nrow(datos))
    message("Excluidas por NA en covariables: ", nrow(datos) - nrow(datos_modelo))

  f <- stats::as.formula(paste("survival::Surv(tiempo, evento) ~", paste(covs, collapse = " + ")))
  fit <- survival::coxph(f, data = datos_modelo)
  ph  <- survival::cox.zph(fit)

  s <- summary(fit)
  tabla <- data.frame(
    variable  = rownames(s$coefficients),
    coef      = round(s$coefficients[, "coef"], 4),
    HR        = round(s$coefficients[, "exp(coef)"], 4),
    HR_ic_inf = round(s$conf.int[, "lower .95"], 4),
    HR_ic_sup = round(s$conf.int[, "upper .95"], 4),
    p_valor   = signif(s$coefficients[, "Pr(>|z|)"], 3),
    row.names = NULL
  )
  tabla_ph <- data.frame(termino = rownames(ph$table), round(ph$table, 4), row.names = NULL)

  list(fit = fit, tabla = tabla, ph = ph, tabla_ph = tabla_ph,
       concordancia = round(s$concordance[1], 4), n = fit$n, eventos = fit$nevent,
       datos_modelo = datos_modelo)
}

graficar_cox <- function(cox, cfg) {
  dir.create(file.path(cfg$dir_salida, "figuras"), showWarnings = FALSE, recursive = TRUE)

  # Residuos de Schoenfeld (supuesto de proporcionalidad)
  ruta <- file.path(cfg$dir_salida, "figuras", "cox_schoenfeld.png")
  n_terminos <- nrow(cox$ph$table) - 1
  png(ruta, width = 1800, height = 1400, res = 150)
  par(mfrow = c(ceiling(sqrt(n_terminos)), ceiling(n_terminos / ceiling(sqrt(n_terminos)))))
  plot(cox$ph)
  dev.off()
  message("Figura guardada: ", ruta)

  # Forest plot de hazard ratios
  t <- cox$tabla
  ruta <- file.path(cfg$dir_salida, "figuras", "cox_forest.png")
  g <- ggplot2::ggplot(t, ggplot2::aes(x = HR, y = stats::reorder(variable, HR))) +
    ggplot2::geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
    ggplot2::geom_errorbarh(ggplot2::aes(xmin = HR_ic_inf, xmax = HR_ic_sup), height = 0.25) +
    ggplot2::geom_point(colour = "#2E86AB", size = 2.5) +
    ggplot2::scale_x_log10() +
    ggplot2::labs(x = "Hazard Ratio (escala log, IC 95%)", y = NULL,
                  title = "Modelo de Cox: Hazard Ratios") +
    ggplot2::theme_minimal()
  ggplot2::ggsave(ruta, g, width = 8, height = 5, dpi = 150)
  message("Figura guardada: ", ruta)
}
