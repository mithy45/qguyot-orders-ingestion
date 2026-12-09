-- Transform the raw date-shards into the target table. target and source both come from
-- flow.json's sql_params — nothing is derived by the platform.
INSERT INTO `{{ params.target.project }}.{{ params.target.dataset }}.{{ params.target.table }}` (order_id, customer_id, amount, currency, ordered_at, ingested_date)
SELECT
  order_id,
  customer_id,
  CAST(amount AS NUMERIC)             AS amount,
  UPPER(currency)                     AS currency,
  TIMESTAMP(ordered_at)               AS ordered_at,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `{{ params.source.project }}.{{ params.source.dataset }}.{{ params.source.table }}`
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
