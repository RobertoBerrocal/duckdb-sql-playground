CREATE OR REPLACE VIEW clean.fact_operation_table AS
            SELECT
                ORDER_ID,
                STORE_ID,
                TRY_CAST(ORDER_DATE AS DATE)                 AS ORDER_DATE,
                TRY_CAST(ORDER_TIME AS TIME)                 AS ORDER_TIME,
                TRY_CAST(PAYMENT_TIMESTAMP AS TIMESTAMP)     AS PAYMENT_TIMESTAMP,
                TRY_CAST(COMPLETION_DATE AS DATE)            AS COMPLETION_DATE,
                TRY_CAST(COMPLETION_TIME AS TIME)            AS COMPLETION_TIME,
                DELIVERY_TIME,
                APPROVAL_TIME,
                CASE
                    WHEN WITHIN_SLA = 1 THEN TRUE
                    WHEN WITHIN_SLA = 0 THEN FALSE
                    ELSE NULL
                END                                          AS WITHIN_SLA,
                OPERATOR_ID,
                FLEET_ID,
                *
                EXCLUDE (
                    ORDER_ID,
                    STORE_ID,   
                    OPERATOR_ID,
                    FLEET_ID,
                    ORDER_DATE,
                    ORDER_TIME,
                    PAYMENT_TIMESTAMP,
                    COMPLETION_DATE,
                    COMPLETION_TIME,
                    DELIVERY_TIME,
                    APPROVAL_TIME,
                    WITHIN_SLA,
                    VOLUME
                )
            FROM raw.fact_operation_table
            ORDER BY ORDER_DATE DESC, ORDER_TIME