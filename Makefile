.PHONY: help up down restart ps logs logs-apache logs-cartos logs-mock logs-nginx logs-redis logs-db logs-front \
        build build-all build-apache build-cartos build-mock build-front \
        shell-apache shell-cartos shell-mock shell-front shell-db shell-redis \
        db-cli redis-cli migrate seed fresh \
        test test-apache test-cartos test-mock test-front \
        clean docker-clean docker-prune \
        init setup submodules env healthcheck quickstart \
        dev green

.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

##@ General

help: ## Display this help message
	@echo "$(BLUE)ApprovePayment - Makefile Commands$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make $(YELLOW)<target>$(NC)\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2 } /^##@/ { printf "\n$(BLUE)%s$(NC)\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Quick Start

quickstart: submodules env build up ## Complete setup (submodules + env + build + run)
	@echo ""
	@echo "$(GREEN)✓ Quickstart complete!$(NC)"
	@echo ""
	@echo "$(BLUE)Services available at:$(NC)"
	@echo "  - App (nginx):    http://localhost:8003"
	@echo "  - Cartos:         http://localhost:3010"
	@echo "  - Frontend:       http://localhost:3000"
	@echo "  - Database:       localhost:5433"
	@echo "  - Redis:          localhost:6379"
	@echo ""
	@echo "$(YELLOW)Use 'make logs' to view logs$(NC)"

setup: submodules env ## Setup project (clone submodules + create env files)
	@echo "$(GREEN)Setup complete!$(NC)"

submodules: ## Initialize and update git submodules
	@echo "$(GREEN)Initializing git submodules...$(NC)"
	git submodule update --init --recursive
	@echo "$(GREEN)Submodules ready!$(NC)"

env: ## Create environment files from examples
	@echo "$(GREEN)Creating environment files...$(NC)"
	@test -f .env-dev || cp .env-dev.example .env-dev
	@test -f .env-local || cp .env-local.example .env-local
	@test -f .env-cartos || cp .env-cartos.example .env-cartos
	@test -f .env-front || cp .env-front.example .env-front
	@test -f .env-green || cp .env-green.example .env-green
	@mkdir -p certificates
	@echo "$(GREEN)Environment files created!$(NC)"
	@echo "$(YELLOW)Remember to update the .env files with your configuration$(NC)"

##@ Docker Compose

up: ## Start all services (detached)
	@echo "$(GREEN)Starting docker stack...$(NC)"
	docker compose up -d
	@echo ""
	@echo "$(BLUE)Services started:$(NC)"
	@echo "  App (nginx):    http://localhost:8003"
	@echo "  Cartos:         http://localhost:3010"
	@echo "  Frontend:       http://localhost:3000"
	@echo "  Database:       localhost:5433"
	@echo "  Redis:          localhost:6379"
	@echo ""
	@echo "$(YELLOW)Use 'make logs' to view logs$(NC)"

dev: up ## Alias for 'up' - start development environment
	@echo "$(GREEN)Development environment ready!$(NC)"

down: ## Stop and remove all containers
	@echo "$(YELLOW)Stopping docker stack...$(NC)"
	docker compose down
	@echo "$(GREEN)Stack stopped!$(NC)"

restart: ## Restart all services
	@echo "$(YELLOW)Restarting services...$(NC)"
	docker compose restart
	@echo "$(GREEN)Services restarted!$(NC)"

ps: ## Show running containers
	@docker compose ps

init: ## Run database migrations and seeds (init container)
	@echo "$(GREEN)Running init container for migrations and seeds...$(NC)"
	docker compose up init

##@ Build

build: ## Build all docker images
	@echo "$(GREEN)Building all docker images...$(NC)"
	docker compose build

build-all: build ## Alias for 'build'

build-apache: ## Build apache (approvepay) image
	@echo "$(GREEN)Building apache image...$(NC)"
	docker compose build apache

build-cartos: ## Build cartos image
	@echo "$(GREEN)Building cartos image...$(NC)"
	docker compose build cartos

build-mock: ## Build mock-bank image
	@echo "$(GREEN)Building mock-bank image...$(NC)"
	docker compose build mock-bank

build-front: ## Build frontend image
	@echo "$(GREEN)Building frontend image...$(NC)"
	docker compose build frontend

build-no-cache: ## Build all images without cache
	@echo "$(GREEN)Building all images (no cache)...$(NC)"
	docker compose build --no-cache

##@ Logs

logs: ## View logs from all services
	docker compose logs -f

logs-apache: ## View apache (Laravel) logs
	docker compose logs -f apache

logs-cartos: ## View cartos integration logs
	docker compose logs -f cartos

logs-mock: ## View mock-bank logs
	docker compose logs -f mock-bank

logs-nginx: ## View nginx logs
	docker compose logs -f nginx

logs-redis: ## View Redis logs
	docker compose logs -f redis

logs-db: ## View database logs
	docker compose logs -f db

logs-front: ## View frontend logs
	docker compose logs -f frontend

logs-init: ## View init container logs
	docker compose logs -f init

##@ Shell Access

shell-apache: ## Get shell access to apache container
	@echo "$(GREEN)Opening shell in apache container...$(NC)"
	docker compose exec apache bash

shell-cartos: ## Get shell access to cartos container
	@echo "$(GREEN)Opening shell in cartos container...$(NC)"
	docker compose exec cartos sh

shell-mock: ## Get shell access to mock-bank container
	@echo "$(GREEN)Opening shell in mock-bank container...$(NC)"
	docker compose exec mock-bank sh

shell-front: ## Get shell access to frontend container
	@echo "$(GREEN)Opening shell in frontend container...$(NC)"
	docker compose exec frontend sh

shell-db: ## Get shell access to database container
	@echo "$(GREEN)Opening shell in database container...$(NC)"
	docker compose exec db bash

shell-redis: ## Get shell access to redis container
	@echo "$(GREEN)Opening shell in redis container...$(NC)"
	docker compose exec redis sh

##@ Database

db-cli: ## Connect to PostgreSQL CLI
	@echo "$(GREEN)Connecting to PostgreSQL...$(NC)"
	docker compose exec db psql -U approve_dev -d approvepay

redis-cli: ## Connect to Redis CLI
	@echo "$(GREEN)Connecting to Redis CLI...$(NC)"
	docker compose exec redis redis-cli

migrate: ## Run Laravel migrations
	@echo "$(GREEN)Running migrations...$(NC)"
	docker compose exec apache php artisan migrate

seed: ## Run Laravel database seeds
	@echo "$(GREEN)Running seeds...$(NC)"
	docker compose exec apache php artisan db:seed

fresh: ## Fresh migrate and seed database
	@echo "$(YELLOW)Dropping and recreating database...$(NC)"
	docker compose exec apache php artisan migrate:fresh --seed
	@echo "$(GREEN)Database refreshed!$(NC)"

##@ Laravel Commands

artisan: ## Run artisan command (use: make artisan CMD="your:command")
	@echo "$(GREEN)Running artisan command...$(NC)"
	docker compose exec apache php artisan $(CMD)

tinker: ## Open Laravel Tinker
	@echo "$(GREEN)Opening Tinker...$(NC)"
	docker compose exec apache php artisan tinker

cache-clear: ## Clear Laravel caches
	@echo "$(GREEN)Clearing caches...$(NC)"
	docker compose exec apache php artisan cache:clear
	docker compose exec apache php artisan config:clear
	docker compose exec apache php artisan route:clear
	docker compose exec apache php artisan view:clear
	@echo "$(GREEN)Caches cleared!$(NC)"

##@ Testing

test: test-apache ## Run all tests

test-apache: ## Run Laravel tests
	@echo "$(GREEN)Running Laravel tests...$(NC)"
	docker compose exec apache php artisan test

test-cartos: ## Run cartos tests
	@echo "$(GREEN)Running cartos tests...$(NC)"
	docker compose exec cartos npm test

test-mock: ## Run mock-bank tests
	@echo "$(GREEN)Running mock-bank tests...$(NC)"
	docker compose exec mock-bank npm test

test-front: ## Run frontend tests
	@echo "$(GREEN)Running frontend tests...$(NC)"
	docker compose exec frontend npm test

##@ Health & Status

healthcheck: ## Check health of all services
	@echo "$(BLUE)Checking service health...$(NC)"
	@echo ""
	@echo "$(GREEN)Database:$(NC)"
	@docker compose exec -T db pg_isready -U approve_dev -d approvepay && echo "$(GREEN)Database is up$(NC)" || echo "$(RED)Database is down$(NC)"
	@echo ""
	@echo "$(GREEN)Redis:$(NC)"
	@docker compose exec -T redis redis-cli ping || echo "$(RED)Redis is down$(NC)"
	@echo ""
	@echo "$(GREEN)Apache (Laravel):$(NC)"
	@curl -s http://localhost:8003/approvepay/public/api/health > /dev/null && echo "$(GREEN)Apache is up$(NC)" || echo "$(YELLOW)Apache health endpoint not responding$(NC)"
	@echo ""
	@echo "$(GREEN)Cartos:$(NC)"
	@curl -s http://localhost:3010/health > /dev/null && echo "$(GREEN)Cartos is up$(NC)" || echo "$(YELLOW)Cartos health endpoint not responding$(NC)"
	@echo ""
	@echo "$(GREEN)Mock Bank:$(NC)"
	@curl -s http://localhost:4000/health > /dev/null && echo "$(GREEN)Mock Bank is up$(NC)" || echo "$(YELLOW)Mock Bank health endpoint not responding$(NC)"

status: ps ## Alias for 'ps'

##@ Blue/Green Deployment

green: ## Start green deployment profile (for testing)
	@echo "$(GREEN)Starting green deployment...$(NC)"
	docker compose --profile test up -d apache-green cartos-green redis-green
	@echo ""
	@echo "$(BLUE)Green services started:$(NC)"
	@echo "  Apache Green: http://localhost:8100"
	@echo "  Cartos Green: http://localhost:3001"

green-down: ## Stop green deployment
	@echo "$(YELLOW)Stopping green deployment...$(NC)"
	docker compose --profile test stop apache-green cartos-green redis-green
	@echo "$(GREEN)Green deployment stopped!$(NC)"

green-logs: ## View green deployment logs
	docker compose --profile test logs -f apache-green cartos-green

##@ Dev Tools

redis-commander: ## Start Redis Commander (dev profile)
	@echo "$(GREEN)Starting Redis Commander...$(NC)"
	docker compose --profile dev up -d redis-commander
	@echo ""
	@echo "$(BLUE)Redis Commander:$(NC) http://localhost:8081"

open-app: ## Open application in browser
	@echo "$(GREEN)Opening application...$(NC)"
	@which xdg-open > /dev/null && xdg-open http://localhost:8003 || \
	which open > /dev/null && open http://localhost:8003 || \
	echo "$(YELLOW)Application available at: http://localhost:8003$(NC)"

open-front: ## Open frontend in browser
	@echo "$(GREEN)Opening frontend...$(NC)"
	@which xdg-open > /dev/null && xdg-open http://localhost:3000 || \
	which open > /dev/null && open http://localhost:3000 || \
	echo "$(YELLOW)Frontend available at: http://localhost:3000$(NC)"

##@ Cleanup

clean: down ## Stop services and clean up
	@echo "$(YELLOW)Cleaning up...$(NC)"
	@echo "$(GREEN)Cleanup complete!$(NC)"

docker-clean: ## Remove all containers, networks, and volumes
	@echo "$(RED)WARNING: This will remove all containers, networks, and volumes!$(NC)"
	@echo "Press Ctrl+C to cancel, or wait 5 seconds to continue..."
	@sleep 5
	docker compose down -v --remove-orphans
	@echo "$(GREEN)Cleanup complete!$(NC)"

docker-prune: ## Clean up unused Docker resources
	@echo "$(YELLOW)Cleaning up Docker system...$(NC)"
	docker system prune -f
	@echo "$(GREEN)Docker system cleaned!$(NC)"

##@ Git Submodules

pull-all: ## Pull latest changes in all submodules
	@echo "$(GREEN)Pulling latest changes...$(NC)"
	git submodule foreach git pull origin main
	@echo "$(GREEN)All submodules updated!$(NC)"

submodule-status: ## Show status of all submodules
	@echo "$(BLUE)Submodule status:$(NC)"
	git submodule status
