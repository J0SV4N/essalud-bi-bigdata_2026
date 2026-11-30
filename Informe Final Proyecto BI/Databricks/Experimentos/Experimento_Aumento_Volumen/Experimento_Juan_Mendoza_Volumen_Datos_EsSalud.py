# Databricks notebook source
# MAGIC %md
# MAGIC # Explore "essalud_consulta_externa_limpia.csv"
# MAGIC
# MAGIC Generated for a selected file in Catalog Explorer. This notebook shows how to do the following: - viewing file metadata - parsing documents with ai_parse_document - analyzing images with ai_query

# COMMAND ----------


import time
from pyspark.sql import functions as F

ruta = "/Volumes/workspace/default/essalud_experimento/essalud_consulta_externa_limpia.csv"

df = spark.read \
    .option("header", "false") \
    .option("sep", ";") \
    .option("inferSchema", "true") \
    .csv(ruta)

print("Cantidad de registros:", df.count())
print("Cantidad de columnas:", len(df.columns))

display(df.limit(10))


# COMMAND ----------


import time
from statistics import mean

resultados = []

for factor in [1, 2, 4]:

    df_prueba = df

    for i in range(factor - 1):
        df_prueba = df_prueba.union(df)

    tiempos = []

    for intento in range(3):

        inicio = time.perf_counter()

        cantidad = df_prueba.count()

        fin = time.perf_counter()

        tiempos.append(fin - inicio)

    promedio = mean(tiempos)

    resultados.append((
        factor,
        cantidad,
        round(tiempos[0], 4),
        round(tiempos[1], 4),
        round(tiempos[2], 4),
        round(promedio, 4),
        round(cantidad / promedio, 2)
    ))

columnas = [
    "Factor",
    "Registros",
    "Tiempo_1_s",
    "Tiempo_2_s",
    "Tiempo_3_s",
    "Promedio_s",
    "Registros_por_segundo"
]

df_resultados = spark.createDataFrame(
    resultados, columnas
)

display(df_resultados)


# COMMAND ----------


import matplotlib.pyplot as plt

pdf = df_resultados.orderBy("Factor").toPandas()

# Grafico 1: Tiempo promedio
plt.figure(figsize=(9, 5))

plt.bar(
    pdf["Registros"].astype(str),
    pdf["Promedio_s"],
    color=["#3498db", "#2980b9", "#1a5276"]
)

plt.title("Impacto del volumen de datos en Databricks")
plt.xlabel("Cantidad de registros")
plt.ylabel("Tiempo promedio (segundos)")

for i, valor in enumerate(pdf["Promedio_s"]):
    plt.text(i, valor, f"{valor:.4f} s", ha="center", va="bottom")

plt.ylim(0, max(pdf["Promedio_s"]) * 1.2)
plt.tight_layout()
plt.show()

# Grafico 2: Rendimiento
plt.figure(figsize=(9, 5))

plt.bar(
    pdf["Registros"].astype(str),
    pdf["Registros_por_segundo"],
    color=["#2ecc71", "#27ae60", "#196f3d"]
)

plt.title("Rendimiento del procesamiento en Databricks")
plt.xlabel("Cantidad de registros")
plt.ylabel("Registros por segundo")

for i, valor in enumerate(pdf["Registros_por_segundo"]):
    plt.text(i, valor, f"{valor:,.0f}", ha="center", va="bottom")

plt.ylim(0, max(pdf["Registros_por_segundo"]) * 1.2)
plt.tight_layout()
plt.show()
