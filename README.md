# Análisis de supervivencia de pólizas (Kaplan-Meier + Cox)

Pipeline en R que lee un Excel de pólizas (una hoja por año de emisión), construye la
tabla de **inicio / fin / censura**, estima curvas **Kaplan-Meier** y ajusta un
**modelo de riesgos proporcionales de Cox**. Exporta tablas a Excel y figuras a PNG.

## Estructura

```
.
├── main.R                       # punto de entrada
├── requirements.R               # instala paquetes
├── R/
│   ├── 00_config.R              # ÚNICO archivo a editar: rutas, columnas, covariables
│   ├── 01_cargar_datos.R        # lectura de hojas, tiempo y censura
│   ├── 02_resumen_polizas.R     # tabla inicio / fin / censura
│   ├── 03_kaplan_meier.R        # KM global, por estrato y log-rank
│   ├── 04_cox.R                 # Cox, supuesto de proporcionalidad, forest plot
│   └── 05_exportar.R            # Excel de resultados
├── scripts/generar_datos_ejemplo.R   # datos sintéticos para probar
├── data/                        # tu Excel (ignorado por git)
└── output/                      # resultados (ignorado por git)
```

## Uso rápido

```bash
Rscript requirements.R
Rscript scripts/generar_datos_ejemplo.R   # genera los datos sintéticos
Rscript main.R
```

Los datos de ejemplo son sintéticos (inventados) y no representan ninguna cartera real.

## Formato esperado del Excel

Una hoja por año de emisión, con columnas (los nombres se configuran en `00_config.R`):

| Columna | Descripción |
|---|---|
| `id_poliza` | Identificador |
| `fecha_inicio` | Inicio de la póliza |
| `fecha_fin` | Fin observado; **vacía si la póliza sigue vigente** |
| `evento` | (opcional) 1 = evento, 0 = no. Si no existe: con `fecha_fin` = evento, vacía = censura |
| covariables | p. ej. `edad_asegurado`, `tipo_poliza`, `suma_asegurada` |

## Definición de censura

- **Evento** (`evento = 1`): la póliza terminó por el evento de interés en `fecha_fin`.
- **Censurada** (`evento = 0`): no se observó el evento; el tiempo se mide hasta
  `fecha_fin` o hasta la `fecha_corte` del estudio, lo que ocurra primero (censura por la derecha).

## Salidas (`output/`)

`resultados_supervivencia.xlsx` con las hojas: `Resumen_Polizas`, `Resumen_por_Anio`,
`KM_Global`, `KM_por_Estrato`, `LogRank`, `Cox_Coeficientes`, `Cox_Proporcionalidad`,
`Cox_Ajuste`; y en `output/figuras/`: curvas KM, residuos de Schoenfeld y forest plot.

## Notas

- `survminer` es opcional; si no está instalado se usan gráficas base de R.
- **No subas datos reales a GitHub.** `data/` y `output/` están en `.gitignore`.
- Si el contraste de Schoenfeld rechaza proporcionalidad, considera `strata()` o
  covariables dependientes del tiempo.

## Licencia

MIT
