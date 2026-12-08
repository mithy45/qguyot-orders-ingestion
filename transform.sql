-- Transform the raw date-shards into the modelled target table.
INSERT INTO `sales.orders` (order_id, customer_id, amount, currency, ordered_at, ingested_date)
SELECT
  order_id,
  customer_id,
  CAST(amount AS NUMERIC)             AS amount,
  UPPER(currency)                     AS currency,
  TIMESTAMP(ordered_at)               AS ordered_at,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `sales_raw.orders_*`             -- wildcard over the raw date-shards
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
