-- Сводка по категориям алгоритмов: число тестов, сумма строк кода, средний и максимальный размер IR

SELECT
    category,
    count(*) AS benchmarks_count,
    sum(lines_count) AS total_lines,
    round(avg(ir_nodes_count), 1) AS avg_ir_nodes,
    max(ir_nodes_count) AS max_ir_nodes
FROM benchmark
GROUP BY category
ORDER BY benchmarks_count DESC, category ASC;
