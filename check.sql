-- Quality check on the target: fail the flow if it came out empty.
SELECT COUNT(*) > 0
FROM `{{ params.target.project }}.{{ params.target.dataset }}.{{ params.target.table }}`
