# scripts/spark/payments_e2e.py
#
# Runs against the watsonx.data Lite Spark engine.
# Does the whole A1 + A2 in one pass:
#   1. CREATE SCHEMA iceberg_finance.raw
#   2. CREATE TABLE iceberg_finance.raw.payments (Iceberg v2)
#   3. INSERT a handful of synthetic rows
#   4. SELECT them back + show summary stats
#   5. Iceberg housekeeping: snapshot history + a partition listing
#
# Submitted via:
#   cpdctl wx-data sparkjob create \
#     --engine-id spark0 --instance-id "$WX_DATA_INSTANCE_CRN" \
#     --local-path  scripts/spark/payments_e2e.py \
#     --bucket-name wxd-dev-finance-a0f7d9ce \
#     --api-key     "$IBM_API_KEY"

from datetime import datetime, timedelta
from decimal import Decimal
import random

from pyspark.sql import SparkSession, Row
from pyspark.sql.types import (
    StructType, StructField, LongType, DecimalType, TimestampType, StringType
)

CATALOG = "iceberg_finance"
SCHEMA  = "raw"
TABLE   = f"{CATALOG}.{SCHEMA}.payments"

spark = (SparkSession.builder
         .appName("payments_e2e")
         .enableHiveSupport()
         .getOrCreate())

# --- 1. Schema --------------------------------------------------------------
spark.sql(f"CREATE SCHEMA IF NOT EXISTS {CATALOG}.{SCHEMA}")
print(f"OK  schema {CATALOG}.{SCHEMA} ready")

# --- 2. Table (Iceberg v2, day-partitioned) --------------------------------
spark.sql(f"""
CREATE TABLE IF NOT EXISTS {TABLE} (
    payment_id   BIGINT,
    customer_id  BIGINT,
    amount       DECIMAL(12,2),
    paid_at      TIMESTAMP,
    source       STRING
) USING iceberg
  PARTITIONED BY (days(paid_at))
  TBLPROPERTIES (
    'format-version' = '2',
    'write.parquet.compression-codec' = 'zstd'
  )
""")
print(f"OK  table  {TABLE} created/verified")

# --- 3. Insert 100 synthetic rows ------------------------------------------
random.seed(42)
now = datetime(2026, 5, 19, 12, 0, 0)
rows = [
    Row(
        payment_id  = 1_000_000 + i,
        customer_id = 1 + (i % 25),
        amount      = Decimal(f"{random.uniform(5, 999):.2f}"),
        paid_at     = now - timedelta(hours=i),
        source      = random.choice(["web", "mobile", "api", "csv-import"]),
    )
    for i in range(100)
]
schema = StructType([
    StructField("payment_id",  LongType(),       False),
    StructField("customer_id", LongType(),       False),
    StructField("amount",      DecimalType(12,2),False),
    StructField("paid_at",     TimestampType(),  False),
    StructField("source",      StringType(),     False),
])
df = spark.createDataFrame(rows, schema=schema)
df.writeTo(TABLE).append()
print(f"OK  inserted {df.count()} rows")

# --- 4. Read back + summary ------------------------------------------------
print(f"\nFIRST 5 ROWS of {TABLE}:")
spark.sql(f"SELECT * FROM {TABLE} ORDER BY paid_at DESC LIMIT 5").show(truncate=False)

print(f"\nAGGREGATE BY SOURCE:")
spark.sql(f"""
SELECT source,
       COUNT(*)     AS n,
       SUM(amount)  AS total,
       AVG(amount)  AS avg
FROM   {TABLE}
GROUP  BY source
ORDER  BY total DESC
""").show(truncate=False)

# --- 5. Iceberg housekeeping (proves it's a real Iceberg table) ------------
print(f"\nICEBERG SNAPSHOTS:")
spark.sql(f"SELECT * FROM {CATALOG}.{SCHEMA}.`payments$snapshots`").show(truncate=False)

print(f"\nICEBERG PARTITIONS:")
spark.sql(f"SELECT partition, record_count, file_count FROM {CATALOG}.{SCHEMA}.`payments$partitions` ORDER BY 1").show(truncate=False)

spark.stop()
print("DONE")
