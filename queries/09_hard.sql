-- Успешные сборки, которые быстрее среднего числа тактов по своему алгоритму

WITH bench_window AS (
    SELECT
        r.compilation_run_id,
        b.name AS benchmark_name,
        c.arch_name,
        c.model_name AS cpu_model,
        r.opt_level,
        r.cpu_cycles,
        round(avg(r.cpu_cycles) OVER (PARTITION BY r.benchmark_id), 0) AS avg_bench_cycles
    FROM compilation_run AS r
    JOIN benchmark AS b
        ON b.benchmark_id = r.benchmark_id
    JOIN cpu_target AS c
        ON c.cpu_target_id = r.cpu_target_id
    WHERE r.status = 'success'
)
SELECT
    compilation_run_id,
    benchmark_name,
    arch_name,
    cpu_model,
    opt_level,
    cpu_cycles,
    avg_bench_cycles
FROM bench_window
WHERE cpu_cycles < avg_bench_cycles
ORDER BY benchmark_name ASC, cpu_cycles ASC, compilation_run_id ASC;
