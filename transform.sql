-- Transform the raw date-shards into the target table. project/dataset/table and the raw
-- staging base (params.raw) both come from flow.json — nothing is derived by the platform.
INSERT INTO `{{ params.project }}.{{ params.dataset }}.{{ params.table }}` (order_id, customer_id, amount, currency, ordered_at, ingested_date)
SELECT
  order_id,
  customer_id,
  CAST(amount AS NUMERIC)             AS amount,
  UPPER(currency)                     AS currency,
  TIMESTAMP(ordered_at)               AS ordered_at,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `{{ params.raw }}_*`             -- wildcard over the raw staging's date shards
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
