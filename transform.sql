-- Transform the raw date-shards into the target table. The platform injects
-- project/dataset/table, so the destination is never hard-coded here.
INSERT INTO `{{ params.project }}.{{ params.dataset }}.{{ params.table }}` (order_id, customer_id, amount, currency, ordered_at, ingested_date)
SELECT
  order_id,
  customer_id,
  CAST(amount AS NUMERIC)             AS amount,
  UPPER(currency)                     AS currency,
  TIMESTAMP(ordered_at)               AS ordered_at,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `{{ params.raw }}`               -- the date-sharded raw staging, fully resolved by the platform
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
