# ============================================================
# CONFIGURACIÓN  (lo único que normalmente tienes que editar)
# ============================================================

config <- list(
  # Entrada / salida
  archivo_entrada = "data/polizas.xlsx",   # un Excel con una hoja por año de emisión
  dir_salida      = "output",

  # Nombres de columnas en TU Excel
  col_id      = "id_poliza",
  col_inicio  = "fecha_inicio",
  col_fin     = "fecha_fin",     # vacío (NA) = póliza aún vigente -> censura
  col_evento  = "evento",        # 1 = evento (siniestro/cancelación), 0 = no. Si no existe, se
                                 # asume: fecha_fin con valor = evento; fecha_fin vacía = censura

  # Fecha de corte del estudio: las pólizas vigentes se censuran aquí
  fecha_corte = as.Date("2025-12-31"),

  # Unidad de tiempo del análisis: "dias", "meses" o "anios"
  unidad_tiempo = "meses",

  # Covariables del modelo de Cox (las que no existan en los datos se ignoran con aviso)
  covariables_cox = c("anio_emision", "edad_asegurado", "tipo_poliza", "suma_asegurada"),

  # Variable para comparar curvas Kaplan-Meier (además de la curva global)
  estrato_km = "anio_emision"
)
