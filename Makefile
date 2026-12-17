DB_NAME := d.koltsov
PGUSER ?= postgres
PGPASSWORD ?= postgres
PGHOST ?= localhost
PGPORT ?= 5432
export PGPASSWORD
PSQL := psql -U $(PGUSER) -h $(PGHOST) -p $(PGPORT) -v ON_ERROR_STOP=1
PG_DUMP := pg_dump -U $(PGUSER) -h $(PGHOST) -p $(PGPORT)

.PHONY: db dump check up down

db:
	$(PSQL) -d postgres -c 'DROP DATABASE IF EXISTS "$(DB_NAME)";'
	$(PSQL) -d postgres -c 'CREATE DATABASE "$(DB_NAME)" ENCODING '\''UTF8'\'' TEMPLATE template0 LC_COLLATE '\''C'\'' LC_CTYPE '\''C'\'';'
	$(PSQL) -d "$(DB_NAME)" -f db/schema.sql
	$(PSQL) -d "$(DB_NAME)" -f db/seed.sql

dump:
	@if command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}}' 2>/dev/null | grep -qx pg_d_koltsov; then \
		docker exec pg_d_koltsov pg_dump -U $(PGUSER) --no-owner --no-privileges --clean --if-exists --create -d "$(DB_NAME)"; \
	else \
		$(PG_DUMP) --no-owner --no-privileges --clean --if-exists --create -d "$(DB_NAME)"; \
	fi \
		| grep -vE '^(\\restrict|\\unrestrict|SET transaction_timeout)' \
		| sed "s/ LOCALE_PROVIDER = libc LOCALE = 'C'/ LC_COLLATE = 'C' LC_CTYPE = 'C'/g; s/ LOCALE_PROVIDER = libc LOCALE = 'C.UTF-8'/ LC_COLLATE = 'C' LC_CTYPE = 'C'/g" \
		> "$(DB_NAME).sql"

check:
	$(PSQL) -d postgres -f "$(DB_NAME).sql"
	$(PSQL) -d "$(DB_NAME)" -c '\dt'
	@for q in queries/*.sql; do \
		echo "=== Running $$q ==="; \
		$(PSQL) -d "$(DB_NAME)" -f "$$q"; \
	done
	@echo "=== Checking VIEW v_best_compilation_run ==="
	$(PSQL) -d "$(DB_NAME)" -c 'SELECT benchmark_name, cpu_model, arch_name, opt_level, cpu_cycles, cycles_per_ir_node FROM v_best_compilation_run ORDER BY benchmark_name;'

up:
	docker compose up -d --wait
	$(MAKE) db

down:
	docker compose down -v
