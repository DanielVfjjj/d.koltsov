-- Схема базы данных результатов компиляции и оптимизации кода (PostgreSQL 17)
-- Расширение btree_gist нужно для ограничения EXCLUDE по (cpu_target_id, run_period)
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. Целевые процессоры
CREATE TABLE cpu_target (
    cpu_target_id bigint  GENERATED ALWAYS AS IDENTITY,
    arch_name     text    NOT NULL,
    vendor        text    NOT NULL,
    model_name    text    NOT NULL,
    vector_ext    text    NOT NULL,
    l1_cache_kb   integer NOT NULL,

    CONSTRAINT pk_cpu_target PRIMARY KEY (cpu_target_id),
    CONSTRAINT uq_cpu_target_model_name UNIQUE (model_name),
    CONSTRAINT ck_cpu_target_arch_name CHECK (arch_name IN ('x86_64', 'aarch64', 'riscv64')),
    CONSTRAINT ck_cpu_target_vendor CHECK (char_length(trim(vendor)) BETWEEN 2 AND 40),
    CONSTRAINT ck_cpu_target_model_name CHECK (char_length(trim(model_name)) BETWEEN 3 AND 80),
    CONSTRAINT ck_cpu_target_vector_ext CHECK (
        vector_ext IN ('AVX-512', 'AVX2', 'SSE4.2', 'NEON', 'SVE2', 'RVV-1.0', 'None')
    ),
    CONSTRAINT ck_cpu_target_l1_cache_kb CHECK (l1_cache_kb > 0 AND l1_cache_kb <= 4096)
);

-- 2. Тестовые алгоритмы (бенчмарки)
CREATE TABLE benchmark (
    benchmark_id   bigint  GENERATED ALWAYS AS IDENTITY,
    name           text    NOT NULL,
    category       text    NOT NULL,
    lines_count    integer NOT NULL,
    ir_nodes_count integer NOT NULL,

    CONSTRAINT pk_benchmark PRIMARY KEY (benchmark_id),
    CONSTRAINT uq_benchmark_name UNIQUE (name),
    CONSTRAINT ck_benchmark_name CHECK (name ~ '^[a-z][a-z0-9_]{2,63}$'),
    CONSTRAINT ck_benchmark_category CHECK (category IN ('math', 'physics', 'dsp', 'image', 'graph')),
    CONSTRAINT ck_benchmark_lines_count CHECK (lines_count > 0),
    CONSTRAINT ck_benchmark_ir_nodes_count CHECK (ir_nodes_count > 0)
);

-- 3. Проходы оптимизации компилятора
CREATE TABLE opt_pass (
    opt_pass_id bigint GENERATED ALWAYS AS IDENTITY,
    name        text   NOT NULL,
    stage       text   NOT NULL,
    description text   NOT NULL,

    CONSTRAINT pk_opt_pass PRIMARY KEY (opt_pass_id),
    CONSTRAINT uq_opt_pass_name UNIQUE (name),
    CONSTRAINT ck_opt_pass_name CHECK (name ~ '^[a-z][a-z0-9_]{1,47}$'),
    CONSTRAINT ck_opt_pass_stage CHECK (stage IN ('ir_core', 'target_ssa', 'cpu_select')),
    CONSTRAINT ck_opt_pass_description CHECK (char_length(trim(description)) BETWEEN 5 AND 300)
);

-- 4. Запуски компиляции
CREATE TABLE compilation_run (
    compilation_run_id bigint    GENERATED ALWAYS AS IDENTITY,
    cpu_target_id      bigint    NOT NULL,
    benchmark_id       bigint    NOT NULL,
    opt_level          text      NOT NULL,
    run_period         tstzrange NOT NULL,
    compile_time_ms    integer   NOT NULL,
    binary_size_bytes  integer,
    cpu_cycles         bigint,
    status             text      NOT NULL,
    error_message      text,

    CONSTRAINT pk_compilation_run PRIMARY KEY (compilation_run_id),
    CONSTRAINT fk_compilation_run_cpu_target
        FOREIGN KEY (cpu_target_id) REFERENCES cpu_target (cpu_target_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_compilation_run_benchmark
        FOREIGN KEY (benchmark_id) REFERENCES benchmark (benchmark_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_compilation_run_opt_level
        CHECK (opt_level IN ('O0', 'O2', 'O3', 'Oz')),
    CONSTRAINT ck_compilation_run_run_period
        CHECK (NOT isempty(run_period) AND lower_inc(run_period) AND NOT upper_inc(run_period)),
    CONSTRAINT ck_compilation_run_compile_time_ms
        CHECK (compile_time_ms >= 0),
    CONSTRAINT ck_compilation_run_binary_size_bytes
        CHECK (binary_size_bytes IS NULL OR binary_size_bytes > 0),
    CONSTRAINT ck_compilation_run_cpu_cycles
        CHECK (cpu_cycles IS NULL OR cpu_cycles > 0),
    CONSTRAINT ck_compilation_run_status
        CHECK (status IN ('success', 'failed', 'timeout')),
    CONSTRAINT ck_compilation_run_error_message
        CHECK (error_message IS NULL OR char_length(trim(error_message)) BETWEEN 3 AND 300),
    CONSTRAINT ck_compilation_run_status_consistency
        CHECK (
            (status = 'success' AND binary_size_bytes IS NOT NULL AND cpu_cycles IS NOT NULL AND error_message IS NULL)
            OR
            (status IN ('failed', 'timeout') AND binary_size_bytes IS NULL AND cpu_cycles IS NULL AND error_message IS NOT NULL)
        ),
    CONSTRAINT ex_compilation_run_no_overlap
        EXCLUDE USING gist (cpu_target_id WITH =, run_period WITH &&)
);

-- 5. Статистика проходов оптимизации в каждом запуске (связка M:N)
CREATE TABLE run_pass_stat (
    compilation_run_id bigint  NOT NULL,
    opt_pass_id        bigint  NOT NULL,
    execution_order    integer NOT NULL,
    time_us            integer NOT NULL,
    nodes_transformed  integer NOT NULL,
    is_beneficial      boolean NOT NULL,
    memory_delta_kb    integer NOT NULL,

    CONSTRAINT pk_run_pass_stat PRIMARY KEY (compilation_run_id, opt_pass_id),
    CONSTRAINT uq_run_pass_stat_run_order UNIQUE (compilation_run_id, execution_order),
    CONSTRAINT fk_run_pass_stat_compilation_run
        FOREIGN KEY (compilation_run_id) REFERENCES compilation_run (compilation_run_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_run_pass_stat_opt_pass
        FOREIGN KEY (opt_pass_id) REFERENCES opt_pass (opt_pass_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_run_pass_stat_execution_order CHECK (execution_order >= 1),
    CONSTRAINT ck_run_pass_stat_time_us CHECK (time_us >= 0),
    CONSTRAINT ck_run_pass_stat_nodes_transformed CHECK (nodes_transformed >= 0),
    CONSTRAINT ck_run_pass_stat_memory_delta_kb CHECK (memory_delta_kb BETWEEN -1048576 AND 1048576)
);

-- Индексы по внешним ключам (для run_pass_stat.compilation_run_id индекс уже покрывается PK)
CREATE INDEX ix_compilation_run_cpu_target_id
    ON compilation_run (cpu_target_id);

CREATE INDEX ix_compilation_run_benchmark_id
    ON compilation_run (benchmark_id);

CREATE INDEX ix_run_pass_stat_opt_pass_id
    ON run_pass_stat (opt_pass_id);

-- Частичные индексы для аналитических запросов по успешным сборкам
CREATE INDEX ix_compilation_run_success_bench_cycles
    ON compilation_run (benchmark_id, cpu_cycles ASC)
    WHERE status = 'success';

CREATE INDEX ix_compilation_run_success_compile_time
    ON compilation_run (compile_time_ms ASC, compilation_run_id ASC)
    WHERE status = 'success';

-- Представление с лучшими успешными сборками по каждому алгоритму (минимум cpu_cycles)
CREATE VIEW v_best_compilation_run AS
WITH ranked_runs AS (
    SELECT
        r.compilation_run_id,
        b.benchmark_id,
        b.name AS benchmark_name,
        b.category AS benchmark_category,
        c.cpu_target_id,
        c.vendor AS cpu_vendor,
        c.model_name AS cpu_model,
        c.arch_name,
        c.vector_ext,
        r.opt_level,
        r.compile_time_ms,
        r.binary_size_bytes,
        r.cpu_cycles,
        round(r.cpu_cycles::numeric / b.ir_nodes_count, 2) AS cycles_per_ir_node,
        rank() OVER (
            PARTITION BY r.benchmark_id
            ORDER BY r.cpu_cycles ASC, r.binary_size_bytes ASC
        ) AS perf_rank
    FROM compilation_run AS r
    JOIN benchmark AS b ON b.benchmark_id = r.benchmark_id
    JOIN cpu_target AS c ON c.cpu_target_id = r.cpu_target_id
    WHERE r.status = 'success'
)
SELECT
    compilation_run_id,
    benchmark_id,
    benchmark_name,
    benchmark_category,
    cpu_target_id,
    cpu_vendor,
    cpu_model,
    arch_name,
    vector_ext,
    opt_level,
    compile_time_ms,
    binary_size_bytes,
    cpu_cycles,
    cycles_per_ir_node
FROM ranked_runs
WHERE perf_rank = 1;
