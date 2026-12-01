.PHONY: dev test up down logs export

dev:
	bash scripts/dev.sh

test:
	go test ./...

up:
	docker compose up --build

down:
	docker compose down

logs:
	docker compose logs -f app

# Full JSON export (format: scripts/EXPORT-FORMAT.md), e.g. to import into Issue-Tracker.
export:
	docker compose exec -T db psql -U trackline -d trackline -XAt -v ON_ERROR_STOP=1 -f - < scripts/export.sql > export-1984.json
