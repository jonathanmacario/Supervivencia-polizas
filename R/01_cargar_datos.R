# ============================================================
# 01. Cargar todas las hojas del Excel y construir tiempo/censura
# ============================================================

cargar_polizas <- function(cfg) {
  if (!file.exists(cfg$archivo_entrada))
    stop("No se encontró el archivo: ", cfg$archivo_entrada,
         "\nColócalo en data/ o corre scripts/generar_datos_ejemplo.R")

  hojas <- readxl::excel_sheets(cfg$archivo_entrada)
  message("Hojas encontradas: ", paste(hojas, collapse = ", "))

  datos <- dplyr::bind_rows(lapply(hojas, function(h) {
    df <- readxl::read_excel(cfg$archivo_entrada, sheet = h)
    df$hoja_origen <- h
    df
  }))

  # Renombrar a nombres estándar internos
  renombres <- c(id_poliza = cfg$col_id, fecha_inicio = cfg$col_inicio, fecha_fin = cfg$col_fin)
  faltan <- setdiff(unname(renombres), names(datos))
  if (length(faltan)) stop("Faltan columnas en el Excel: ", paste(faltan, collapse = ", "))
  datos <- dplyr::rename(datos, !!!renombres)

  tiene_evento <- cfg$col_evento %in% names(datos)
  if (tiene_evento) datos <- dplyr::rename(datos, evento_raw = !!cfg$col_evento)

  divisor <- switch(cfg$unidad_tiempo, dias = 1, meses = 30.4375, anios = 365.25,
                    stop("unidad_tiempo debe ser 'dias', 'meses' o 'anios'"))

  datos <- datos |>
    dplyr::mutate(
      fecha_inicio = as.Date(fecha_inicio),
      fecha_fin    = as.Date(fecha_fin),
      anio_emision = as.integer(format(fecha_inicio, "%Y")),
      # evento: usa la columna si existe; si no, fecha_fin con valor = evento
      evento = if (tiene_evento) as.integer(evento_raw == 1 & !is.na(fecha_fin))
               else as.integer(!is.na(fecha_fin)),
      # fecha de salida de observación: fin real si hubo evento, si no la fecha de corte
      fecha_salida = dplyr::if_else(evento == 1L, fecha_fin,
                                    pmin(dplyr::coalesce(fecha_fin, cfg$fecha_corte), cfg$fecha_corte)),
      tiempo = as.numeric(fecha_salida - fecha_inicio) / divisor
    )

  # Depuración con reporte
  invalidos <- datos |> dplyr::filter(is.na(fecha_inicio) | is.na(tiempo) | tiempo <= 0)
  if (nrow(invalidos) > 0) {
    warning(nrow(invalidos), " registros con fechas inválidas o duración <= 0 fueron excluidos.")
    datos <- datos |> dplyr::filter(!(is.na(fecha_inicio) | is.na(tiempo) | tiempo <= 0))
  }
  duplicados <- sum(duplicated(datos$id_poliza))
  if (duplicados > 0) warning(duplicados, " id_poliza duplicados (revisa tus datos).")

  message("Pólizas cargadas: ", nrow(datos),
          " | Eventos: ", sum(datos$evento), " | Censuradas: ", sum(datos$evento == 0))
  datos
}
