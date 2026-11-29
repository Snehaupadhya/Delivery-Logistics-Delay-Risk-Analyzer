
import pandas as pd
import mysql.connector
from getpass import getpass
import re

# 1. Load the cleaned dataset
file_path = "data/cleaned_supply_chain.csv"

df = pd.read_csv(file_path, encoding="utf-8")

print("Dataset loaded:", df.shape)


# 2. Convert date columns
date_columns = [
    "order date (DateOrders)",
    "shipping date (DateOrders)"
]

for column in date_columns:
    df[column] = pd.to_datetime(df[column], errors="coerce")


# 3. Create safe SQL column names
original_columns = df.columns.tolist()

sql_columns = [
    re.sub(r"[^a-z0-9]+", "_", column.lower()).strip("_")
    for column in original_columns
]


# 4. Ask for MySQL password
password = getpass("Enter your MySQL root password: ")


# 5. Connect to MySQL
connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=password,
    database="delivery_logistics_analyzer",
    charset="utf8mb4"
)

cursor = connection.cursor()

print("Connected to MySQL successfully!")


# 6. Create a table for the complete dataset
table_name = "supply_chain_raw"

column_definitions = []

for original, sql_name in zip(original_columns, sql_columns):

    if original in date_columns:
        data_type = "DATETIME"
    elif pd.api.types.is_integer_dtype(df[original]):
        data_type = "BIGINT"
    elif pd.api.types.is_numeric_dtype(df[original]):
        data_type = "DOUBLE"
    else:
        data_type = "TEXT"

    column_definitions.append(
        f"`{sql_name}` {data_type}"
    )

create_table_query = f"""
CREATE TABLE IF NOT EXISTS {table_name} (
    {", ".join(column_definitions)}
)
"""

cursor.execute(create_table_query)

# Clear previous rows if this script is run again
cursor.execute(f"TRUNCATE TABLE {table_name}")


# 7. Prepare the insert query
columns_sql = ", ".join(f"`{col}`" for col in sql_columns)
placeholders = ", ".join(["%s"] * len(sql_columns))

insert_query = f"""
INSERT INTO {table_name} ({columns_sql})
VALUES ({placeholders})
"""


# 8. Insert records in batches
batch_size = 2000
total_records = len(df)

for start in range(0, total_records, batch_size):

    batch = df.iloc[start:start + batch_size]

    records = []

    for row in batch.itertuples(index=False, name=None):
        clean_row = tuple(
            None if pd.isna(value)
            else value.to_pydatetime()
            if isinstance(value, pd.Timestamp)
            else value.item()
            if hasattr(value, "item")
            else value
            for value in row
        )
        records.append(clean_row)

    cursor.executemany(insert_query, records)
    connection.commit()

    print(
        f"Imported {min(start + batch_size, total_records)} "
        f"of {total_records} records"
    )


# 9. Close the connection
cursor.close()
connection.close()

print("\nImport completed successfully!")
print("Total records imported:", total_records)
