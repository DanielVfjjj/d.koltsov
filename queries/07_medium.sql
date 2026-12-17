-- Успешные сборки на O3 для алгоритмов категорий math и dsp

SELECT
    r.compilation_run_id,
    b.name AS benchmark_name,
    b.category,
    c.model_name AS cpu_model,
    c.arch_name,
    r.compile_time_ms,
    r.binary_size_bytes,
    r.cpu_cycles
FROM compilation_run AS r
JOIN benchmark AS b
    ON b.benchmark_id = r.benchmark_id
JOIN cpu_target AS c
    ON c.cpu_target_id = r.cpu_target_id
WHERE r.status = 'success'
  AND r.opt_level = 'O3'
  AND b.category IN ('math', 'dsp')
ORDER BY r.cpu_cycles ASC, r.compilation_run_id ASC;
