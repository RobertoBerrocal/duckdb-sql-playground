# Local Data

Place the source Parquet files in `data/parquet/` before running the setup.

Expected files:

- `PRODUCT_MASTER.parquet`
- `STORE_MASTER.parquet`
- `USER_MASTER.parquet`
- `FACT_OPERATION_TABLE.fixed.parquet`
- `FACT_ORDER_TABLE.fixed.parquet`

The Parquet files are intentionally ignored by git because they are large and
should be downloaded separately from the source dataset.
