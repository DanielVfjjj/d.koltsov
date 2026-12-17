-- Наполнение тестовыми данными БД d.koltsov

BEGIN;

-- 1. Целевые процессоры (11 строк)
INSERT INTO cpu_target (arch_name, vendor, model_name, vector_ext, l1_cache_kb) VALUES
    ('x86_64',  'AMD',      'Ryzen 9 7950X',        'AVX-512', 32),
    ('x86_64',  'AMD',      'EPYC 9654',            'AVX-512', 32),
    ('x86_64',  'Intel',    'Core i9-14900K',       'AVX2',    32),
    ('x86_64',  'Intel',    'Xeon Platinum 8480+',  'AVX-512', 48),
    ('aarch64', 'Apple',    'M3 Max',               'NEON',    128),
    ('aarch64', 'Apple',    'M2 Pro',               'NEON',    128),
    ('aarch64', 'AWS',      'Graviton4',            'SVE2',    64),
    ('aarch64', 'Ampere',   'Altra Max',            'NEON',    64),
    ('riscv64', 'SiFive',   'HiFive Premier P550',  'None',    32),
    ('riscv64', 'StarFive', 'JH7110',               'None',    32),
    ('riscv64', 'SiFive',   'Performance P870',     'RVV-1.0', 64);

-- 2. Тестовые алгоритмы (11 строк)
INSERT INTO benchmark (name, category, lines_count, ir_nodes_count) VALUES
    ('matrix_mul_f64',    'math',    140, 1850),
    ('lu_decomposition',  'math',    210, 2740),
    ('nbody_verlet',      'physics', 280, 3900),
    ('rigid_body_solver', 'physics', 340, 4600),
    ('audio_fft_1024',    'dsp',     165, 2200),
    ('fir_filter_simd',   'dsp',     110, 1420),
    ('gaussian_blur_4k',  'image',   195, 2580),
    ('sobel_edge_detect', 'image',   130, 1690),
    ('dijkstra_heap',     'graph',   225, 2950),
    ('bfs_frontier',      'graph',   155, 1980),
    ('pagerank_csr',      'graph',   310, 4200);

-- 3. Проходы оптимизации (12 строк)
INSERT INTO opt_pass (name, stage, description) VALUES
    ('mem2reg',       'ir_core',    'Promote stack allocas in entry blocks to SSA virtual registers'),
    ('sroa',          'ir_core',    'Scalar replacement of aggregates into independent SSA values'),
    ('const_fold',    'ir_core',    'Evaluate constant expressions and fold static branches'),
    ('dce',           'ir_core',    'Eliminate dead instructions and unreachable basic blocks'),
    ('gvn',           'ir_core',    'Global value numbering for redundant expression elimination'),
    ('licm',          'target_ssa', 'Hoist loop-invariant computations outside hot loops'),
    ('loop_unroll',   'target_ssa', 'Unroll compact loops to reduce branch overhead and expose ILP'),
    ('slp_vectorize', 'target_ssa', 'Pack isomorphic scalar instructions into SIMD vector operations'),
    ('inline_hot',    'target_ssa', 'Inline small hot-path functions into caller basic blocks'),
    ('inst_combine',  'cpu_select', 'Peephole algebraic simplification and instruction combining'),
    ('reg_coalesce',  'cpu_select', 'Coalesce virtual registers to eliminate redundant register copies'),
    ('sched_list',    'cpu_select', 'Latency-aware list instruction scheduling for target pipeline');

-- 4. Запуски компиляции (32 строки)
INSERT INTO compilation_run (
    cpu_target_id, benchmark_id, opt_level, run_period,
    compile_time_ms, binary_size_bytes, cpu_cycles, status, error_message
) VALUES
    -- Ryzen 9 7950X
    (1,  1, 'O0', tstzrange('2026-03-01 09:00:00+00', '2026-03-01 09:00:05+00', '[)'),  55,  38400, 920000, 'success', NULL),
    (1,  1, 'O3', tstzrange('2026-03-01 09:00:10+00', '2026-03-01 09:00:18+00', '[)'), 190,  46200, 215000, 'success', NULL),
    (1,  3, 'O2', tstzrange('2026-03-01 09:00:25+00', '2026-03-01 09:00:32+00', '[)'), 150,  54100, 480000, 'success', NULL),
    (1,  5, 'O3', tstzrange('2026-03-01 09:00:40+00', '2026-03-01 09:00:50+00', '[)'), 230,  41800, 260000, 'success', NULL),

    -- EPYC 9654
    (2,  1, 'O3', tstzrange('2026-03-01 09:00:00+00', '2026-03-01 09:00:12+00', '[)'), 220,  47500, 208000, 'success', NULL),
    (2,  2, 'O2', tstzrange('2026-03-01 09:00:20+00', '2026-03-01 09:00:28+00', '[)'), 140,  49200, 395000, 'success', NULL),
    (2,  4, 'O3', tstzrange('2026-03-01 09:00:35+00', '2026-03-01 09:00:48+00', '[)'), 240,  61400, 510000, 'success', NULL),
    (2,  7, 'Oz', tstzrange('2026-03-01 09:01:00+00', '2026-03-01 09:01:09+00', '[)'), 185,  31200, 440000, 'success', NULL),

    -- Core i9-14900K
    (3,  2, 'O3', tstzrange('2026-03-01 09:00:00+00', '2026-03-01 09:00:15+00', '[)'), 245,  52800, 340000, 'success', NULL),
    (3,  5, 'O2', tstzrange('2026-03-01 09:00:20+00', '2026-03-01 09:00:29+00', '[)'), 175,  39400, 295000, 'success', NULL),
    (3,  6, 'O3', tstzrange('2026-03-01 09:00:35+00', '2026-03-01 09:00:49+00', '[)'), 270,  34900, 175000, 'success', NULL),
    (3,  9, 'O3', tstzrange('2026-03-01 09:01:00+00', '2026-03-01 09:01:30+00', '[)'), 5100, NULL, NULL, 'timeout', 'Pass sched_list exceeded 5000ms budget'),

    -- Xeon Platinum 8480+
    (4,  3, 'O3', tstzrange('2026-03-01 09:02:00+00', '2026-03-01 09:02:18+00', '[)'), 320,  58900, 410000, 'success', NULL),
    (4,  6, 'O2', tstzrange('2026-03-01 09:02:25+00', '2026-03-01 09:02:38+00', '[)'), 260,  33100, 198000, 'success', NULL),
    (4, 10, 'O3', tstzrange('2026-03-01 09:02:45+00', '2026-03-01 09:02:55+00', '[)'), 112,  NULL, NULL, 'failed', 'Register allocation failed for AVX-512'),

    -- Apple M3 Max
    (5,  1, 'O3', tstzrange('2026-03-01 09:00:00+00', '2026-03-01 09:00:11+00', '[)'), 200,  44100, 224000, 'success', NULL),
    (5,  5, 'O3', tstzrange('2026-03-01 09:00:15+00', '2026-03-01 09:00:27+00', '[)'), 230,  40500, 242000, 'success', NULL),
    (5,  7, 'O2', tstzrange('2026-03-01 09:00:35+00', '2026-03-01 09:00:44+00', '[)'), 170,  45600, 310000, 'success', NULL),
    (5,  8, 'Oz', tstzrange('2026-03-01 09:00:50+00', '2026-03-01 09:00:58+00', '[)'), 135,  24800, 285000, 'success', NULL),

    -- Apple M2 Pro
    (6,  4, 'O3', tstzrange('2026-03-01 09:01:00+00', '2026-03-01 09:01:16+00', '[)'), 290,  57200, 495000, 'success', NULL),
    (6,  8, 'O2', tstzrange('2026-03-01 09:01:25+00', '2026-03-01 09:01:36+00', '[)'), 210,  29700, 215000, 'success', NULL),
    (6,  9, 'O0', tstzrange('2026-03-01 09:01:45+00', '2026-03-01 09:01:50+00', '[)'),  68,  41200, 740000, 'success', NULL),

    -- AWS Graviton4
    (7,  3, 'O3', tstzrange('2026-03-01 09:03:00+00', '2026-03-01 09:03:14+00', '[)'), 250,  55300, 425000, 'success', NULL),
    (7,  7, 'O3', tstzrange('2026-03-01 09:03:20+00', '2026-03-01 09:03:32+00', '[)'), 180,  43900, 275000, 'success', NULL),
    (7, 10, 'O2', tstzrange('2026-03-01 09:03:40+00', '2026-03-01 09:03:46+00', '[)'),  95,  NULL, NULL, 'failed', 'Vectorization assertion failed on SVE2'),

    -- Ampere Altra Max
    (8,  2, 'O2', tstzrange('2026-03-01 09:04:00+00', '2026-03-01 09:04:14+00', '[)'), 260,  51100, 430000, 'success', NULL),
    (8,  9, 'O3', tstzrange('2026-03-01 09:04:20+00', '2026-03-01 09:04:40+00', '[)'), 360,  48600, 390000, 'success', NULL),
    (8, 10, 'O3', tstzrange('2026-03-01 09:04:50+00', '2026-03-01 09:05:05+00', '[)'), 280,  36400, 315000, 'success', NULL),

    -- SiFive HiFive Premier P550
    (9,  6, 'O3', tstzrange('2026-03-01 09:05:00+00', '2026-03-01 09:05:22+00', '[)'), 390,  37200, 310000, 'success', NULL),
    (9,  4, 'O3', tstzrange('2026-03-01 09:05:30+00', '2026-03-01 09:06:00+00', '[)'), 5400, NULL, NULL, 'timeout', 'Target scheduling timed out on riscv64'),

    -- StarFive JH7110
    (10, 8, 'O0', tstzrange('2026-03-01 09:06:00+00', '2026-03-01 09:06:07+00', '[)'),  88,  32500, 620000, 'success', NULL),
    (10, 1, 'O2', tstzrange('2026-03-01 09:06:15+00', '2026-03-01 09:06:22+00', '[)'), 130,  NULL, NULL, 'failed', 'Unsupported FMA instruction on scalar riscv64');

-- 5. Статистика проходов оптимизации (65 строк)
INSERT INTO run_pass_stat (
    compilation_run_id, opt_pass_id, execution_order,
    time_us, nodes_transformed, is_beneficial, memory_delta_kb
) VALUES
    -- Запуск 1 (O0, Ryzen 9)
    (1,  1,  1,  320,  45, true,  -12),
    (1,  4,  2,  140,   0, false,   0),

    -- Запуск 2 (O3, Ryzen 9, matrix_mul_f64)
    (2,  1,  1,  410, 118, true,  -24),
    (2,  6,  2,  690,  84, true,  -16),
    (2,  8,  3,  920, 142, true,   32),
    (2, 10,  4,  380,  39, true,   -8),
    (2, 12,  5,  540,  18, false,  12),

    -- Запуск 3 (O2, Ryzen 9, nbody_verlet)
    (3,  1,  1,  510, 160, true,  -30),
    (3,  3,  2,  290,  64, true,  -18),
    (3,  5,  3,  640,  95, true,  -22),
    (3, 11,  4,  470,  42, true,  -10),

    -- Запуск 4 (O3, Ryzen 9, audio_fft_1024)
    (4,  2,  1,  480, 110, true,  -20),
    (4,  6,  2,  730,  92, true,  -14),
    (4,  7,  3,  860, 136, true,   64),
    (4,  8,  4,  990, 158, true,   28),
    (4, 12,  5,  610,  26, true,   -4),

    -- Запуск 5 (O3, EPYC 9654, matrix_mul_f64)
    (5,  1,  1,  395, 122, true,  -26),
    (5,  6,  2,  650,  90, true,  -18),
    (5,  7,  3,  780,  96, true,   48),
    (5,  8,  4,  890, 164, true,   24),
    (5, 11,  5,  430,  31, true,   -6),
    (5, 12,  6,  520,   0, false,   8),

    -- Запуск 6 (O2, EPYC 9654, lu_decomposition)
    (6,  1,  1,  460, 145, true,  -28),
    (6,  4,  2,  220,  58, true,  -36),
    (6,  5,  3,  580,  88, true,  -16),

    -- Запуск 7 (O3, EPYC 9654, rigid_body_solver)
    (7,  2,  1,  620, 190, true,  -42),
    (7,  6,  2,  840, 125, true,  -20),
    (7,  9,  3,  710, 112, true,   80),
    (7, 10,  4,  490,  67, true,  -12),

    -- Запуск 8 (Oz, EPYC 9654, gaussian_blur_4k)
    (8,  3,  1,  260,  74, true,  -22),
    (8,  4,  2,  310, 115, true,  -64),

    -- Запуск 9 (O3, Core i9, lu_decomposition)
    (9,  1,  1,  490, 152, true,  -32),
    (9,  5,  2,  670, 104, true,  -24),
    (9,  6,  3,  750,  88, true,  -16),
    (9,  8,  4,  910,  76, false,  40),
    (9, 10,  5,  420,  54, true,  -10),

    -- Запуск 11 (O3, Core i9, fir_filter_simd)
    (11, 1,  1,  310,  86, true,  -18),
    (11, 6,  2,  520,  64, true,  -12),
    (11, 8,  3,  740, 128, true,   16),
    (11, 10, 4,  295,  44, true,   -8),
    (11, 12, 5,  360,  19, true,   -4),

    -- Запуск 12 (таймаут на Core i9)
    (12, 1,  1,  480, 130, true,  -20),
    (12, 7,  2, 1150,  62, false,  96),

    -- Запуск 13 (O3, Xeon, nbody_verlet)
    (13, 2,  1,  590, 175, true,  -36),
    (13, 6,  2,  810, 118, true,  -22),
    (13, 8,  3, 1040, 192, true,   36),
    (13, 9,  4,  680,  85, false,  54),
    (13, 12, 5,  550,  34, true,   -6),

    -- Запуск 17 (O3, M3 Max, audio_fft_1024)
    (17, 1,  1,  380, 105, true,  -22),
    (17, 6,  2,  640,  94, true,  -16),
    (17, 7,  3,  720, 112, true,   44),
    (17, 8,  4,  880, 150, true,   20),
    (17, 11, 5,  410,  28, true,   -8),

    -- Запуск 20 (O3, M2 Pro, rigid_body_solver)
    (20, 2,  1,  610, 184, true,  -38),
    (20, 5,  2,  730, 116, true,  -26),
    (20, 9,  3,  690,  98, true,   72),
    (20, 10, 4,  450,  61, true,  -14),

    -- Запуск 24 (O3, Graviton4, gaussian_blur_4k)
    (24, 1,  1,  420, 134, true,  -28),
    (24, 6,  2,  680,  96, true,  -18),
    (24, 8,  3,  850, 140, true,   24),
    (24, 12, 4,  490,  22, false,  10),

    -- Запуск 27 (O3, Altra Max, dijkstra_heap)
    (27, 4,  1,  340,  92, true,  -40),
    (27, 9,  2,  790, 108, true,   68),

    -- Запуск 28 (O3, Altra Max, bfs_frontier)
    (28, 1,  1,  390, 112, true,  -20),
    (28, 6,  2,  610,  78, true,  -14);

COMMIT;

ANALYZE;
