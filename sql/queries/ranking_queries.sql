-- EXAMPLE OF JOINS AND WINDOW FUNCTIONS ON ORDERS DATA

-- ORDERS SUMMARY BY DENOMINATION AND STORE WITH RANKINGS

WITH orders_by_denomination_store AS (
    SELECT DENOMINATION, STORE_NAME, COUNT(ORDER_ID) AS TOTAL_ORDERS
    FROM (
        SELECT
            FOP.ORDER_ID
            , FOP.STORE_ID
            , FOP.ORDER_DATE
            , FOP.ORDER_TIME
            , SM.STORE_NAME
            , SM.PREFIX
            , SM.DENOMINATION
        FROM clean.fact_operation_table as FOP
        LEFT JOIN clean.store_master as SM
            ON FOP.STORE_ID = SM.STORE_ID
        WHERE TRUE
        AND FOP.ORDER_STATE_FINAL = 'Valid'
        AND STORE_NAME IS NOT NULL
    )
    GROUP BY DENOMINATION, STORE_NAME
)
SELECT *,
  ROW_NUMBER() OVER (PARTITION BY DENOMINATION ORDER BY TOTAL_ORDERS DESC) AS rn,
  RANK()       OVER (PARTITION BY DENOMINATION ORDER BY TOTAL_ORDERS DESC) AS rnk,
  DENSE_RANK() OVER (PARTITION BY DENOMINATION ORDER BY TOTAL_ORDERS DESC) AS drnk
FROM orders_by_denomination_store

;

-- EXAMPLE OF COMPLEX QUERY WITH JOINS AND WINDOW FUNCTIONS ON MULTI LEVEL GROUPINGS

-- TOP N STORES BY ORDERS PER MONTH AND DENOMINATION WITH PERCENTAGES

WITH orders_grouped_by_store AS (
    SELECT
        ORDER_YEAR as YEAR
        , ORDER_MONTH as MONTH
        , ORDER_MONTH_NAME as MONTH_NAME
        , DENOMINATION
        , STORE_NAME
        , COUNT(ORDER_ID) AS TOTAL_ORDERS
    FROM (
        SELECT
            FOP.ORDER_ID
            , FOP.STORE_ID
            , FOP.ORDER_DATE
            , date_part('year', FOP.ORDER_DATE) AS ORDER_YEAR
            , date_part('month', FOP.ORDER_DATE) AS ORDER_MONTH
            , monthname(FOP.ORDER_DATE) AS ORDER_MONTH_NAME
            , FOP.ORDER_TIME
            , FOD.ORDER_TIMESTAMP
            , SM.STORE_NAME
            , SM.PREFIX
            , SM.DENOMINATION
        FROM clean.fact_operation_table as FOP
        LEFT JOIN (
            SELECT
                ORDER_ID,
                MIN(ORDER_TIMESTAMP) AS ORDER_TIMESTAMP
            FROM clean.fact_order_table
            GROUP BY ORDER_ID
        ) AS FOD
            ON FOP.ORDER_ID = FOD.ORDER_ID
        LEFT JOIN clean.store_master as SM
            ON FOP.STORE_ID = SM.STORE_ID
        WHERE TRUE
        AND FOP.ORDER_STATE_FINAL = 'Valid'
        AND STORE_NAME IS NOT NULL
    )
    GROUP BY YEAR, MONTH, MONTH_NAME, DENOMINATION, STORE_NAME
)
,
ranked_orders AS (
  SELECT
    *,
    DENSE_RANK() OVER (
      PARTITION BY YEAR, MONTH, DENOMINATION
      ORDER BY TOTAL_ORDERS DESC
    ) AS drnk,
    -- total of the FULL group (all stores)
    SUM(TOTAL_ORDERS) OVER (
      PARTITION BY YEAR, MONTH, DENOMINATION
    ) AS group_total
  FROM orders_grouped_by_store
),
topn AS (
  SELECT *
  FROM ranked_orders
  WHERE drnk <= 5
    AND YEAR = 2024
),
scored AS (
  SELECT
    *,
    -- total of the TOP N group (because the window now sees only those rows)
    SUM(TOTAL_ORDERS) OVER (
      PARTITION BY YEAR, MONTH, DENOMINATION
    ) AS window_group_total,

    -- % vs whole group total
    ROUND((TOTAL_ORDERS::DECIMAL / group_total::DECIMAL) * 100, 2) AS pct_of_group_total,

    -- % vs total of Top N
    ROUND((
      TOTAL_ORDERS::DECIMAL
      / SUM(TOTAL_ORDERS) OVER (PARTITION BY YEAR, MONTH, DENOMINATION)::DECIMAL
    ) * 100, 2) AS pct_of_window_group_total
  FROM topn
)
SELECT
  *
  EXCLUDE (YEAR, group_total, window_group_total)
FROM scored
ORDER BY YEAR DESC, MONTH DESC, DENOMINATION, drnk ASC;