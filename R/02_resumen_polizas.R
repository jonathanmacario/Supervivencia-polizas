# ============================================================
# 02. Tabla resumen: inicio, fin y censura
# ============================================================

crear_resumen <- function(datos, cfg) {
  etiqueta_t <- paste0("tiempo_", cfg$unidad_tiempo)
  resumen <- datos |>
    dplyr::transmute(
      id_poliza,
      anio_emision,
      fecha_inicio,
      fecha_fin_observada = fecha_salida,
      !!etiqueta_t := round(tiempo, 2),
      evento,
      estado = dplyr::if_else(evento == 1L, "Evento", "Censurada")
    ) |>
    dplyr::arrange(fecha_inicio, id_poliza)

  # Resumen agregado por año de emisión
  por_anio <- datos |>
    dplyr::group_by(anio_emision) |>
    dplyr::summarise(
      n_polizas      = dplyr::n(),
      n_eventos      = sum(evento),
      n_censuradas   = sum(evento == 0),
      pct_censura    = round(100 * mean(evento == 0), 1),
      tiempo_mediano = round(median(tiempo), 2),
      .groups = "drop"
    )

  list(detalle = resumen, por_anio = por_anio)
}
