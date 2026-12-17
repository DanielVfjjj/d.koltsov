-- Уникальные сочетания архитектуры и векторных расширений среди всех процессоров

SELECT DISTINCT
    arch_name,
    vector_ext
FROM cpu_target
ORDER BY arch_name ASC, vector_ext ASC;
