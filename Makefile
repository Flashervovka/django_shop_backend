.PHONY: check makemigrations migrate full-migrate verify up down logs reset-full build-django
# Прод-сборка и запуск (использует prod-конфиг)
PROD_FILE = docker-compose.prod.yml

# Проверка системных проверок Django (без миграций)
check:
	docker compose run --rm django python manage.py check

# Создание миграций только для приложения core
makemigrations:
	docker compose run --rm django python manage.py makemigrations core

# Применение всех миграций к БД
migrate:
	docker compose run --rm django python manage.py migrate

# Полный цикл: проверка → создание миграций → применение
full-migrate:
	make check
	make makemigrations
	make migrate

# Для CI и перед коммитом: убедиться, что нет изменений без миграций
verify:
	docker compose run --rm django python manage.py makemigrations --check --dry-run

# Быстрый запуск всех сервисов
up:
	docker compose up -d

# Остановка всех сервисов
down:
	docker compose down

# Просмотр логов Django в реальном времени
logs:
	docker compose logs -f django
# Полный сброс и пересоздание окружения
reset-full:
	@echo "Full environment reset: stopping, migrating, starting..."
	make down
	make full-migrate
	make up

# Пересборка образа django(например когда добавил новые пакеты в requirements)
build-django:
	docker compose build django

# создать пользователя с правами админа
create-super-user:
	docker compose run --rm django python manage.py createsuperuser

# ---------- Production ----------

prod-up:
	docker compose -f $(PROD_FILE) up -d --build

prod-down:
	docker compose -f $(PROD_FILE) down

prod-logs:
	docker compose -f $(PROD_FILE) logs -f django

prod-migrate:
	docker compose -f $(PROD_FILE) run --rm django python manage.py migrate

prod-collectstatic:
	docker compose -f $(PROD_FILE) run --rm django python manage.py collectstatic --noinput

prod-logs-nginx:
	docker compose -f $(PROD_FILE) logs -f nginx