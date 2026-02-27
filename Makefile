# Makefile for ShopMicro Project

BACKEND_IMAGE = shop-micro-backend
ML_SERVICE_IMAGE = shop-micro-ml-service
FRONTEND_IMAGE = shop-micro-frontend

.PHONY: all build build-backend build-ml-service build-frontend up down clean logs test deploy-k8s help

all: build

build: build-backend build-ml-service build-frontend

build-backend:
	docker build -t $(BACKEND_IMAGE) ./backend

build-ml-service:
	docker build -t $(ML_SERVICE_IMAGE) ./ml-service

build-frontend:
	docker build -t $(FRONTEND_IMAGE) ./frontend

up:
	docker compose up -d

down:
	docker compose down

clean:
	docker rmi $(BACKEND_IMAGE) $(ML_SERVICE_IMAGE) $(FRONTEND_IMAGE) || true

logs:
	docker compose logs -f

test:
	@echo "Running endpoint health checks..."
	@curl -sf http://localhost:8080/health > /dev/null && echo "[PASS] Backend" || echo "[FAIL] Backend"
	@curl -sf http://localhost:5000/health > /dev/null && echo "[PASS] ML Service" || echo "[FAIL] ML Service"
	@curl -sf http://localhost:3000 > /dev/null && echo "[PASS] Frontend" || echo "[FAIL] Frontend"

deploy-k8s:
	bash scripts/deploy-k8s.sh

help:
	@echo "Makefile commands:"
	@echo "  build          - Build all Docker images"
	@echo "  up             - Start services via Docker Compose"
	@echo "  down           - Stop all services"
	@echo "  clean          - Remove Docker images"
	@echo "  logs           - Tail service logs"
	@echo "  test           - Health check all endpoints"
	@echo "  deploy-k8s     - Deploy to Kubernetes"
