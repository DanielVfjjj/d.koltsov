-- Процессоры с кэшем L1 от 32 до 128 КБ и поддержкой векторных расширений

SELECT
    cpu_target_id,
    arch_name,
    vendor,
    model_name,
    vector_ext,
    l1_cache_kb
FROM cpu_target
WHERE l1_cache_kb BETWEEN 32 AND 128
  AND vector_ext <> 'None'
ORDER BY l1_cache_kb DESC, arch_name ASC, model_name ASC;
