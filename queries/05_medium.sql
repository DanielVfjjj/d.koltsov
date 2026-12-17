-- Число сборок по каждому процессору (включая стенды без запусков)

SELECT
    c.cpu_target_id,
    c.arch_name,
    c.vendor,
    c.model_name,
    count(r.compilation_run_id) AS total_runs
FROM cpu_target AS c
LEFT JOIN compilation_run AS r
    ON r.cpu_target_id = c.cpu_target_id
GROUP BY c.cpu_target_id, c.arch_name, c.vendor, c.model_name
ORDER BY total_runs DESC, c.cpu_target_id ASC;
