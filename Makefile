.PHONY: dev install reset-db lint

dev:
	overmind start

install:
	cd frontend && npm install
	cd backend && uv sync

reset-db:
	rm -f backend/life_os.db

lint:
	cd frontend && npm run lint
	cd backend && uv run ruff check .

