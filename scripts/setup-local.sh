#!/bin/bash
set -e

# This script sets up the local development environment for the ShopMicro project.

# Step 1: Build Docker images for all services
echo "Building Docker images..."
docker compose build

# Step 2: Start the services using Docker Compose
echo "Starting services..."
docker compose up -d

# Step 3: Wait for PostgreSQL to initialize
echo "Waiting for PostgreSQL to initialize..."
until docker exec shopmicro-postgres pg_isready -U postgres; do
  sleep 2
done

# Step 4: Display the status of the services
echo "Services are up and running!"
docker compose ps

# Step 5: Provide access URLs
echo ""
echo "Access the application at:"
echo "  Frontend:    http://localhost:3000"
echo "  Backend API: http://localhost:8080"
echo "  ML Service:  http://localhost:5000"
echo "  Grafana:     http://localhost:3001 (admin/admin)"
echo "  Prometheus:  http://localhost:9090"