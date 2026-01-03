CREATE OR REPLACE VIEW clean.store_master AS
SELECT
    STORE_ID,
    STORE_NAME,
    PREFIX,
    DENOMINATION
FROM raw.store_master