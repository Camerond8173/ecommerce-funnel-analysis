import sqlite3
import pandas as pd
import glob

conn = sqlite3.connect("ecommerce.db")

files = glob.glob("../data/*.csv")

for file in files:
    print(f"Loading {file}...")
    df = pd.read_csv(file)
    df.to_sql("events", conn, if_exists="append", index=False)

conn.close()

print("Done.")