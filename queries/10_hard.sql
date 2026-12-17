-- Рейтинг проходов оптимизации по числу полезных применений в успешных O3-сборках

SELECT
    rank() OVER (ORDER BY count(*) DESC, sum(s.nodes_transformed) DESC) AS pass_rank,
    p.opt_pass_id,
    p.name AS pass_name,
    p.stage,
    count(*) AS beneficial_uses,
    sum(s.nodes_transformed) AS total_nodes
FROM compilation_run AS r
JOIN run_pass_stat AS s
    ON s.compilation_run_id = r.compilation_run_id
JOIN opt_pass AS p
    ON p.opt_pass_id = s.opt_pass_id
WHERE r.status = 'success'
  AND r.opt_level = 'O3'
  AND s.is_beneficial = true
GROUP BY p.opt_pass_id, p.name, p.stage
ORDER BY pass_rank ASC, p.opt_pass_id ASC;
