--
-- PostgreSQL database dump
--


-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "d.koltsov";
--
-- Name: d.koltsov; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "d.koltsov" WITH TEMPLATE = template0 ENCODING = 'UTF8' LC_COLLATE = 'C' LC_CTYPE = 'C';


\connect "d.koltsov"

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: benchmark; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.benchmark (
    benchmark_id bigint NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    lines_count integer NOT NULL,
    ir_nodes_count integer NOT NULL,
    CONSTRAINT ck_benchmark_category CHECK ((category = ANY (ARRAY['math'::text, 'physics'::text, 'dsp'::text, 'image'::text, 'graph'::text]))),
    CONSTRAINT ck_benchmark_ir_nodes_count CHECK ((ir_nodes_count > 0)),
    CONSTRAINT ck_benchmark_lines_count CHECK ((lines_count > 0)),
    CONSTRAINT ck_benchmark_name CHECK ((name ~ '^[a-z][a-z0-9_]{2,63}$'::text))
);


--
-- Name: benchmark_benchmark_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.benchmark ALTER COLUMN benchmark_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.benchmark_benchmark_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: compilation_run; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.compilation_run (
    compilation_run_id bigint NOT NULL,
    cpu_target_id bigint NOT NULL,
    benchmark_id bigint NOT NULL,
    opt_level text NOT NULL,
    run_period tstzrange NOT NULL,
    compile_time_ms integer NOT NULL,
    binary_size_bytes integer,
    cpu_cycles bigint,
    status text NOT NULL,
    error_message text,
    CONSTRAINT ck_compilation_run_binary_size_bytes CHECK (((binary_size_bytes IS NULL) OR (binary_size_bytes > 0))),
    CONSTRAINT ck_compilation_run_compile_time_ms CHECK ((compile_time_ms >= 0)),
    CONSTRAINT ck_compilation_run_cpu_cycles CHECK (((cpu_cycles IS NULL) OR (cpu_cycles > 0))),
    CONSTRAINT ck_compilation_run_error_message CHECK (((error_message IS NULL) OR ((char_length(TRIM(BOTH FROM error_message)) >= 3) AND (char_length(TRIM(BOTH FROM error_message)) <= 300)))),
    CONSTRAINT ck_compilation_run_opt_level CHECK ((opt_level = ANY (ARRAY['O0'::text, 'O2'::text, 'O3'::text, 'Oz'::text]))),
    CONSTRAINT ck_compilation_run_run_period CHECK (((NOT isempty(run_period)) AND lower_inc(run_period) AND (NOT upper_inc(run_period)))),
    CONSTRAINT ck_compilation_run_status CHECK ((status = ANY (ARRAY['success'::text, 'failed'::text, 'timeout'::text]))),
    CONSTRAINT ck_compilation_run_status_consistency CHECK ((((status = 'success'::text) AND (binary_size_bytes IS NOT NULL) AND (cpu_cycles IS NOT NULL) AND (error_message IS NULL)) OR ((status = ANY (ARRAY['failed'::text, 'timeout'::text])) AND (binary_size_bytes IS NULL) AND (cpu_cycles IS NULL) AND (error_message IS NOT NULL))))
);


--
-- Name: compilation_run_compilation_run_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.compilation_run ALTER COLUMN compilation_run_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.compilation_run_compilation_run_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cpu_target; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cpu_target (
    cpu_target_id bigint NOT NULL,
    arch_name text NOT NULL,
    vendor text NOT NULL,
    model_name text NOT NULL,
    vector_ext text NOT NULL,
    l1_cache_kb integer NOT NULL,
    CONSTRAINT ck_cpu_target_arch_name CHECK ((arch_name = ANY (ARRAY['x86_64'::text, 'aarch64'::text, 'riscv64'::text]))),
    CONSTRAINT ck_cpu_target_l1_cache_kb CHECK (((l1_cache_kb > 0) AND (l1_cache_kb <= 4096))),
    CONSTRAINT ck_cpu_target_model_name CHECK (((char_length(TRIM(BOTH FROM model_name)) >= 3) AND (char_length(TRIM(BOTH FROM model_name)) <= 80))),
    CONSTRAINT ck_cpu_target_vector_ext CHECK ((vector_ext = ANY (ARRAY['AVX-512'::text, 'AVX2'::text, 'SSE4.2'::text, 'NEON'::text, 'SVE2'::text, 'RVV-1.0'::text, 'None'::text]))),
    CONSTRAINT ck_cpu_target_vendor CHECK (((char_length(TRIM(BOTH FROM vendor)) >= 2) AND (char_length(TRIM(BOTH FROM vendor)) <= 40)))
);


--
-- Name: cpu_target_cpu_target_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cpu_target ALTER COLUMN cpu_target_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.cpu_target_cpu_target_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: opt_pass; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.opt_pass (
    opt_pass_id bigint NOT NULL,
    name text NOT NULL,
    stage text NOT NULL,
    description text NOT NULL,
    CONSTRAINT ck_opt_pass_description CHECK (((char_length(TRIM(BOTH FROM description)) >= 5) AND (char_length(TRIM(BOTH FROM description)) <= 300))),
    CONSTRAINT ck_opt_pass_name CHECK ((name ~ '^[a-z][a-z0-9_]{1,47}$'::text)),
    CONSTRAINT ck_opt_pass_stage CHECK ((stage = ANY (ARRAY['ir_core'::text, 'target_ssa'::text, 'cpu_select'::text])))
);


--
-- Name: opt_pass_opt_pass_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.opt_pass ALTER COLUMN opt_pass_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.opt_pass_opt_pass_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: run_pass_stat; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.run_pass_stat (
    compilation_run_id bigint NOT NULL,
    opt_pass_id bigint NOT NULL,
    execution_order integer NOT NULL,
    time_us integer NOT NULL,
    nodes_transformed integer NOT NULL,
    is_beneficial boolean NOT NULL,
    memory_delta_kb integer NOT NULL,
    CONSTRAINT ck_run_pass_stat_execution_order CHECK ((execution_order >= 1)),
    CONSTRAINT ck_run_pass_stat_memory_delta_kb CHECK (((memory_delta_kb >= '-1048576'::integer) AND (memory_delta_kb <= 1048576))),
    CONSTRAINT ck_run_pass_stat_nodes_transformed CHECK ((nodes_transformed >= 0)),
    CONSTRAINT ck_run_pass_stat_time_us CHECK ((time_us >= 0))
);


--
-- Name: v_best_compilation_run; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_best_compilation_run AS
 WITH ranked_runs AS (
         SELECT r.compilation_run_id,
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
            round(((r.cpu_cycles)::numeric / (b.ir_nodes_count)::numeric), 2) AS cycles_per_ir_node,
            rank() OVER (PARTITION BY r.benchmark_id ORDER BY r.cpu_cycles, r.binary_size_bytes) AS perf_rank
           FROM ((public.compilation_run r
             JOIN public.benchmark b ON ((b.benchmark_id = r.benchmark_id)))
             JOIN public.cpu_target c ON ((c.cpu_target_id = r.cpu_target_id)))
          WHERE (r.status = 'success'::text)
        )
 SELECT compilation_run_id,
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
  WHERE (perf_rank = 1);


--
-- Data for Name: benchmark; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.benchmark (benchmark_id, name, category, lines_count, ir_nodes_count) FROM stdin;
1	matrix_mul_f64	math	140	1850
2	lu_decomposition	math	210	2740
3	nbody_verlet	physics	280	3900
4	rigid_body_solver	physics	340	4600
5	audio_fft_1024	dsp	165	2200
6	fir_filter_simd	dsp	110	1420
7	gaussian_blur_4k	image	195	2580
8	sobel_edge_detect	image	130	1690
9	dijkstra_heap	graph	225	2950
10	bfs_frontier	graph	155	1980
11	pagerank_csr	graph	310	4200
\.


--
-- Data for Name: compilation_run; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.compilation_run (compilation_run_id, cpu_target_id, benchmark_id, opt_level, run_period, compile_time_ms, binary_size_bytes, cpu_cycles, status, error_message) FROM stdin;
1	1	1	O0	["2026-03-01 09:00:00+00","2026-03-01 09:00:05+00")	55	38400	920000	success	\N
2	1	1	O3	["2026-03-01 09:00:10+00","2026-03-01 09:00:18+00")	190	46200	215000	success	\N
3	1	3	O2	["2026-03-01 09:00:25+00","2026-03-01 09:00:32+00")	150	54100	480000	success	\N
4	1	5	O3	["2026-03-01 09:00:40+00","2026-03-01 09:00:50+00")	230	41800	260000	success	\N
5	2	1	O3	["2026-03-01 09:00:00+00","2026-03-01 09:00:12+00")	220	47500	208000	success	\N
6	2	2	O2	["2026-03-01 09:00:20+00","2026-03-01 09:00:28+00")	140	49200	395000	success	\N
7	2	4	O3	["2026-03-01 09:00:35+00","2026-03-01 09:00:48+00")	240	61400	510000	success	\N
8	2	7	Oz	["2026-03-01 09:01:00+00","2026-03-01 09:01:09+00")	185	31200	440000	success	\N
9	3	2	O3	["2026-03-01 09:00:00+00","2026-03-01 09:00:15+00")	245	52800	340000	success	\N
10	3	5	O2	["2026-03-01 09:00:20+00","2026-03-01 09:00:29+00")	175	39400	295000	success	\N
11	3	6	O3	["2026-03-01 09:00:35+00","2026-03-01 09:00:49+00")	270	34900	175000	success	\N
12	3	9	O3	["2026-03-01 09:01:00+00","2026-03-01 09:01:30+00")	5100	\N	\N	timeout	Pass sched_list exceeded 5000ms budget
13	4	3	O3	["2026-03-01 09:02:00+00","2026-03-01 09:02:18+00")	320	58900	410000	success	\N
14	4	6	O2	["2026-03-01 09:02:25+00","2026-03-01 09:02:38+00")	260	33100	198000	success	\N
15	4	10	O3	["2026-03-01 09:02:45+00","2026-03-01 09:02:55+00")	112	\N	\N	failed	Register allocation failed for AVX-512
16	5	1	O3	["2026-03-01 09:00:00+00","2026-03-01 09:00:11+00")	200	44100	224000	success	\N
17	5	5	O3	["2026-03-01 09:00:15+00","2026-03-01 09:00:27+00")	230	40500	242000	success	\N
18	5	7	O2	["2026-03-01 09:00:35+00","2026-03-01 09:00:44+00")	170	45600	310000	success	\N
19	5	8	Oz	["2026-03-01 09:00:50+00","2026-03-01 09:00:58+00")	135	24800	285000	success	\N
20	6	4	O3	["2026-03-01 09:01:00+00","2026-03-01 09:01:16+00")	290	57200	495000	success	\N
21	6	8	O2	["2026-03-01 09:01:25+00","2026-03-01 09:01:36+00")	210	29700	215000	success	\N
22	6	9	O0	["2026-03-01 09:01:45+00","2026-03-01 09:01:50+00")	68	41200	740000	success	\N
23	7	3	O3	["2026-03-01 09:03:00+00","2026-03-01 09:03:14+00")	250	55300	425000	success	\N
24	7	7	O3	["2026-03-01 09:03:20+00","2026-03-01 09:03:32+00")	180	43900	275000	success	\N
25	7	10	O2	["2026-03-01 09:03:40+00","2026-03-01 09:03:46+00")	95	\N	\N	failed	Vectorization assertion failed on SVE2
26	8	2	O2	["2026-03-01 09:04:00+00","2026-03-01 09:04:14+00")	260	51100	430000	success	\N
27	8	9	O3	["2026-03-01 09:04:20+00","2026-03-01 09:04:40+00")	360	48600	390000	success	\N
28	8	10	O3	["2026-03-01 09:04:50+00","2026-03-01 09:05:05+00")	280	36400	315000	success	\N
29	9	6	O3	["2026-03-01 09:05:00+00","2026-03-01 09:05:22+00")	390	37200	310000	success	\N
30	9	4	O3	["2026-03-01 09:05:30+00","2026-03-01 09:06:00+00")	5400	\N	\N	timeout	Target scheduling timed out on riscv64
31	10	8	O0	["2026-03-01 09:06:00+00","2026-03-01 09:06:07+00")	88	32500	620000	success	\N
32	10	1	O2	["2026-03-01 09:06:15+00","2026-03-01 09:06:22+00")	130	\N	\N	failed	Unsupported FMA instruction on scalar riscv64
\.


--
-- Data for Name: cpu_target; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cpu_target (cpu_target_id, arch_name, vendor, model_name, vector_ext, l1_cache_kb) FROM stdin;
1	x86_64	AMD	Ryzen 9 7950X	AVX-512	32
2	x86_64	AMD	EPYC 9654	AVX-512	32
3	x86_64	Intel	Core i9-14900K	AVX2	32
4	x86_64	Intel	Xeon Platinum 8480+	AVX-512	48
5	aarch64	Apple	M3 Max	NEON	128
6	aarch64	Apple	M2 Pro	NEON	128
7	aarch64	AWS	Graviton4	SVE2	64
8	aarch64	Ampere	Altra Max	NEON	64
9	riscv64	SiFive	HiFive Premier P550	None	32
10	riscv64	StarFive	JH7110	None	32
11	riscv64	SiFive	Performance P870	RVV-1.0	64
\.


--
-- Data for Name: opt_pass; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.opt_pass (opt_pass_id, name, stage, description) FROM stdin;
1	mem2reg	ir_core	Promote stack allocas in entry blocks to SSA virtual registers
2	sroa	ir_core	Scalar replacement of aggregates into independent SSA values
3	const_fold	ir_core	Evaluate constant expressions and fold static branches
4	dce	ir_core	Eliminate dead instructions and unreachable basic blocks
5	gvn	ir_core	Global value numbering for redundant expression elimination
6	licm	target_ssa	Hoist loop-invariant computations outside hot loops
7	loop_unroll	target_ssa	Unroll compact loops to reduce branch overhead and expose ILP
8	slp_vectorize	target_ssa	Pack isomorphic scalar instructions into SIMD vector operations
9	inline_hot	target_ssa	Inline small hot-path functions into caller basic blocks
10	inst_combine	cpu_select	Peephole algebraic simplification and instruction combining
11	reg_coalesce	cpu_select	Coalesce virtual registers to eliminate redundant register copies
12	sched_list	cpu_select	Latency-aware list instruction scheduling for target pipeline
\.


--
-- Data for Name: run_pass_stat; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.run_pass_stat (compilation_run_id, opt_pass_id, execution_order, time_us, nodes_transformed, is_beneficial, memory_delta_kb) FROM stdin;
1	1	1	320	45	t	-12
1	4	2	140	0	f	0
2	1	1	410	118	t	-24
2	6	2	690	84	t	-16
2	8	3	920	142	t	32
2	10	4	380	39	t	-8
2	12	5	540	18	f	12
3	1	1	510	160	t	-30
3	3	2	290	64	t	-18
3	5	3	640	95	t	-22
3	11	4	470	42	t	-10
4	2	1	480	110	t	-20
4	6	2	730	92	t	-14
4	7	3	860	136	t	64
4	8	4	990	158	t	28
4	12	5	610	26	t	-4
5	1	1	395	122	t	-26
5	6	2	650	90	t	-18
5	7	3	780	96	t	48
5	8	4	890	164	t	24
5	11	5	430	31	t	-6
5	12	6	520	0	f	8
6	1	1	460	145	t	-28
6	4	2	220	58	t	-36
6	5	3	580	88	t	-16
7	2	1	620	190	t	-42
7	6	2	840	125	t	-20
7	9	3	710	112	t	80
7	10	4	490	67	t	-12
8	3	1	260	74	t	-22
8	4	2	310	115	t	-64
9	1	1	490	152	t	-32
9	5	2	670	104	t	-24
9	6	3	750	88	t	-16
9	8	4	910	76	f	40
9	10	5	420	54	t	-10
11	1	1	310	86	t	-18
11	6	2	520	64	t	-12
11	8	3	740	128	t	16
11	10	4	295	44	t	-8
11	12	5	360	19	t	-4
12	1	1	480	130	t	-20
12	7	2	1150	62	f	96
13	2	1	590	175	t	-36
13	6	2	810	118	t	-22
13	8	3	1040	192	t	36
13	9	4	680	85	f	54
13	12	5	550	34	t	-6
17	1	1	380	105	t	-22
17	6	2	640	94	t	-16
17	7	3	720	112	t	44
17	8	4	880	150	t	20
17	11	5	410	28	t	-8
20	2	1	610	184	t	-38
20	5	2	730	116	t	-26
20	9	3	690	98	t	72
20	10	4	450	61	t	-14
24	1	1	420	134	t	-28
24	6	2	680	96	t	-18
24	8	3	850	140	t	24
24	12	4	490	22	f	10
27	4	1	340	92	t	-40
27	9	2	790	108	t	68
28	1	1	390	112	t	-20
28	6	2	610	78	t	-14
\.


--
-- Name: benchmark_benchmark_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.benchmark_benchmark_id_seq', 11, true);


--
-- Name: compilation_run_compilation_run_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.compilation_run_compilation_run_id_seq', 32, true);


--
-- Name: cpu_target_cpu_target_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cpu_target_cpu_target_id_seq', 11, true);


--
-- Name: opt_pass_opt_pass_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.opt_pass_opt_pass_id_seq', 12, true);


--
-- Name: compilation_run ex_compilation_run_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compilation_run
    ADD CONSTRAINT ex_compilation_run_no_overlap EXCLUDE USING gist (cpu_target_id WITH =, run_period WITH &&);


--
-- Name: benchmark pk_benchmark; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark
    ADD CONSTRAINT pk_benchmark PRIMARY KEY (benchmark_id);


--
-- Name: compilation_run pk_compilation_run; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compilation_run
    ADD CONSTRAINT pk_compilation_run PRIMARY KEY (compilation_run_id);


--
-- Name: cpu_target pk_cpu_target; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cpu_target
    ADD CONSTRAINT pk_cpu_target PRIMARY KEY (cpu_target_id);


--
-- Name: opt_pass pk_opt_pass; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opt_pass
    ADD CONSTRAINT pk_opt_pass PRIMARY KEY (opt_pass_id);


--
-- Name: run_pass_stat pk_run_pass_stat; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_pass_stat
    ADD CONSTRAINT pk_run_pass_stat PRIMARY KEY (compilation_run_id, opt_pass_id);


--
-- Name: benchmark uq_benchmark_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark
    ADD CONSTRAINT uq_benchmark_name UNIQUE (name);


--
-- Name: cpu_target uq_cpu_target_model_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cpu_target
    ADD CONSTRAINT uq_cpu_target_model_name UNIQUE (model_name);


--
-- Name: opt_pass uq_opt_pass_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opt_pass
    ADD CONSTRAINT uq_opt_pass_name UNIQUE (name);


--
-- Name: run_pass_stat uq_run_pass_stat_run_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_pass_stat
    ADD CONSTRAINT uq_run_pass_stat_run_order UNIQUE (compilation_run_id, execution_order);


--
-- Name: ix_compilation_run_benchmark_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_compilation_run_benchmark_id ON public.compilation_run USING btree (benchmark_id);


--
-- Name: ix_compilation_run_cpu_target_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_compilation_run_cpu_target_id ON public.compilation_run USING btree (cpu_target_id);


--
-- Name: ix_compilation_run_success_bench_cycles; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_compilation_run_success_bench_cycles ON public.compilation_run USING btree (benchmark_id, cpu_cycles) WHERE (status = 'success'::text);


--
-- Name: ix_compilation_run_success_compile_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_compilation_run_success_compile_time ON public.compilation_run USING btree (compile_time_ms, compilation_run_id) WHERE (status = 'success'::text);


--
-- Name: ix_run_pass_stat_opt_pass_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_run_pass_stat_opt_pass_id ON public.run_pass_stat USING btree (opt_pass_id);


--
-- Name: compilation_run fk_compilation_run_benchmark; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compilation_run
    ADD CONSTRAINT fk_compilation_run_benchmark FOREIGN KEY (benchmark_id) REFERENCES public.benchmark(benchmark_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: compilation_run fk_compilation_run_cpu_target; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compilation_run
    ADD CONSTRAINT fk_compilation_run_cpu_target FOREIGN KEY (cpu_target_id) REFERENCES public.cpu_target(cpu_target_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: run_pass_stat fk_run_pass_stat_compilation_run; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_pass_stat
    ADD CONSTRAINT fk_run_pass_stat_compilation_run FOREIGN KEY (compilation_run_id) REFERENCES public.compilation_run(compilation_run_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: run_pass_stat fk_run_pass_stat_opt_pass; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_pass_stat
    ADD CONSTRAINT fk_run_pass_stat_opt_pass FOREIGN KEY (opt_pass_id) REFERENCES public.opt_pass(opt_pass_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--


