# Loads the World Bank Pink Sheet CSV from a Databricks volume as a raw table.
# Values stay as text, including missing markers, so cleaning happens in SQL.
# Run in a Databricks notebook. Replace the <...> placeholders with your names.
import csv, re

path = "/Volumes/<catalog>/<schema>/<volume>/CMO-Historical-Data-Monthly_-_Monthly_Prices.csv"
table = "<catalog>.<schema>.pink_sheet_raw"

with open(path, encoding="utf-8", newline="") as f:
    rows = list(csv.reader(f))

def clean_name(name):
    name = name.replace("**", "").strip()
    name = re.sub(r"[^A-Za-z0-9]+", "_", name).strip("_").lower()
    return name or "month"

columns = [clean_name(h) for h in rows[4]]   # row 5: commodity names
data = rows[6:]                              # skip row 6: units

df = spark.createDataFrame(data, schema=columns)
df.write.mode("overwrite").saveAsTable(table)
print(df.count(), "rows,", len(df.columns), "columns")
