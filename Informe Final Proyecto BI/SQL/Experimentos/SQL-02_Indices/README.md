# Experimento 02 – Optimización mediante índices en SQL Server

En este experimento se evaluó el rendimiento de las consultas de la base de datos EsSalud BI utilizando tres escenarios: sin índice adicional, con índice simple y con índice de cobertura.

Se realizaron tres mediciones por cada escenario, considerando el tiempo de ejecución y las lecturas lógicas.

## Archivos

- Scripts SQL utilizados durante el experimento.
- Capturas de evidencia.
- Resultados en formato CSV.
- Gráficos comparativos.
- Documentación del experimento.

## Ejecución

Restaurar la base de datos como `DB_EsSalud_BI_REPLICA` y ejecutar los scripts del 01 al 05 en orden desde SQL Server Management Studio. Utilizar una réplica sin los índices experimentales.

## Conclusión

El índice de cobertura permitió reducir las lecturas lógicas y mejorar el rendimiento de la consulta en comparación con los otros escenarios.
