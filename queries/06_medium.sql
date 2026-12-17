-- Проходы оптимизации с числом вызовов от 5 и суммой преобразованных узлов больше 100

SELECT
    p.opt_pass_id,
    p.name,
    p.stage,
    count(*) AS invocations_count,
    sum(s.nodes_transformed) AS total_nodes_transformed
FROM run_pass_stat AS s
JOIN opt_pass AS p
    ON p.opt_pass_id = s.opt_pass_id
GROUP BY p.opt_pass_id, p.name, p.stage
HAVING count(*) >= 5
   AND sum(s.nodes_transformed) > 100
ORDER BY total_nodes_transformed DESC, invocations_count DESC, p.opt_pass_id ASC;
