.PHONY: setup start stop logs console backup whitelist status

setup:
	@if [ ! -f .env ]; then \
		cp .env.example .env && chmod 600 .env && \
		echo "Archivo .env creado (chmod 600). Edita RCON_PASSWORD antes de iniciar."; \
	else \
		echo ".env ya existe."; \
	fi
	@mkdir -p data mods

start:
	docker compose up -d

stop:
	docker compose down

logs:
	docker compose logs -f --tail=100

console:
	./scripts/console.sh

backup:
	./scripts/backup.sh

whitelist:
	./scripts/reload-whitelist.sh

status:
	docker compose ps
