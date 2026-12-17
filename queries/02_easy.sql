-- Топ-5 самых быстрых успешных сборок по времени компиляции

SELECT
    compilation_run_id,
    cpu_target_id,
    benchmark_id,
    opt_level,
    compile_time_ms,
    binary_size_bytes,
    cpu_cycles
FROM compilation_run
WHERE status = 'success'
ORDER BY compile_time_ms ASC, compilation_run_id ASC
LIMIT 5;
