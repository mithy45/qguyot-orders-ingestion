-- Quality check on the target: fail the flow if it came out empty.
SELECT COUNT(*) > 0
FROM `sales.orders`
