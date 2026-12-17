-- Рейтинг процессоров по среднему времени успешной сборки на O2 и O3 (от 2 запусков)

WITH target_stats AS (
    SELECT
        c.cpu_target_id,
        c.arch_name,
        c.vendor,
        c.model_name,
        count(*) AS opt_runs_count,
        round(avg(r.compile_time_ms), 1) AS avg_compile_time_ms,
        min(r.cpu_cycles) AS best_cpu_cycles
    FROM compilation_run AS r
    JOIN cpu_target AS c
        ON c.cpu_target_id = r.cpu_target_id
    WHERE r.status = 'success'
      AND r.opt_level IN ('O2', 'O3')
    GROUP BY c.cpu_target_id, c.arch_name, c.vendor, c.model_name
    HAVING count(*) >= 2
)
SELECT
    rank() OVER (ORDER BY avg_compile_time_ms ASC) AS speed_rank,
    arch_name,
    vendor,
    model_name,
    opt_runs_count,
    avg_compile_time_ms,
    best_cpu_cycles
FROM target_stats
ORDER BY speed_rank ASC, arch_name ASC, model_name ASC;
