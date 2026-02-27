# Troubleshooting Notes for ShopMicro Project

## Issue: Docker Container Fails to Start
- **Description**: The backend service container fails to start due to missing environment variables.
- **Resolution**: Ensure that the `.env` file is correctly configured with all required environment variables. Verify that the `docker-compose.yml` file references the `.env` file correctly.

## Issue: Database Connection Error
- **Description**: The backend service cannot connect to the PostgreSQL database.
- **Resolution**: Check the database service in `docker-compose.yml` to ensure it is running. Verify the connection parameters (host, user, password) in the backend service configuration.

## Issue: Redis Connection Timeout
- **Description**: The backend service times out when trying to connect to Redis.
- **Resolution**: Ensure that the Redis service is up and running. Check the Redis URL in the backend service environment variables.

## Issue: Kubernetes Deployment Fails
- **Description**: The deployment for the backend service fails with an image pull error.
- **Resolution**: Verify that the Docker image is correctly pushed to Docker Hub. Check the image name and tag in the Kubernetes deployment manifest.

## Issue: Ingress Not Routing Traffic
- **Description**: The Ingress resource does not route traffic to the services.
- **Resolution**: Ensure that the Ingress controller is installed and running in the cluster. Check the Ingress resource configuration for correct service names and paths.

## Issue: Health Check Failing
- **Description**: The health check endpoint returns a non-200 status code.
- **Resolution**: Review the application logs for errors. Ensure that the application is running and that the health check endpoint is correctly implemented.

## Issue: Environment Variables Not Loaded
- **Description**: The application does not recognize environment variables defined in the `.env` file.
- **Resolution**: Ensure that the application is configured to load environment variables from the `.env` file. Check the Dockerfile and entrypoint scripts for proper loading mechanisms.

## Issue: CI/CD Pipeline Fails
- **Description**: The CI/CD pipeline fails during the build stage.
- **Resolution**: Review the pipeline logs for specific error messages. Ensure that all dependencies are correctly defined in the `package.json` and `requirements.txt` files.

## Issue: Insufficient Resource Limits
- **Description**: The application experiences performance issues under load.
- **Resolution**: Review and adjust the resource requests and limits in the Kubernetes deployment manifests. Consider implementing Horizontal Pod Autoscaling (HPA) for better scalability.

## Issue: Secrets Not Applied
- **Description**: Kubernetes secrets are not being applied correctly.
- **Resolution**: Verify the secrets manifest and ensure that it is applied to the correct namespace. Check for any errors during the `kubectl apply` command.

## Issue: Backup Script Fails
- **Description**: The PostgreSQL backup script fails to execute.
- **Resolution**: Check the script for correct database connection parameters. Ensure that the PostgreSQL service is running and accessible from the script's execution context.

---

# Actual Issues Encountered and Resolved During Development

## Issue: Backend .dockerignore excludes package.json
- **Root Cause**: `*.json` glob in .dockerignore also matches `package.json`, causing `npm install` to fail during Docker build.
- **Resolution**: Removed `*.json` and `*.yml`/`*.yaml` overly broad patterns from `.dockerignore`.

## Issue: Frontend EMFILE crash in Docker container
- **Root Cause**: Vite dev server opens too many file watchers in container (exceeds inotify limit).
- **Resolution**: Switched frontend Dockerfile to multi-stage build: `node:20-alpine` for `vite build`, then `nginx:alpine` to serve static files on port 3000.

## Issue: Backend /products endpoint hangs indefinitely
- **Root Cause**: Redis client blocks on `cache.get()` when Redis is not yet connected (no timeout or readiness check).
- **Resolution**: Added `cache.isReady` guard in the /products handler. Falls through to direct PostgreSQL query if Redis is not ready.

## Issue: Port 6379 conflict with host redis-server
- **Root Cause**: Ubuntu's system redis-server was listening on port 6379, conflicting with Docker Compose redis port mapping.
- **Resolution**: Removed port mapping from redis service in docker-compose.yml (only internal container access needed).

## Issue: Empty product list from database
- **Root Cause**: Stale PostgreSQL volume without init.sql data (volume created before init script was added).
- **Resolution**: `docker compose down -v` to destroy and recreate volumes with fresh init data.

## Issue: HPA autoscaling/v2beta2 API version removed
- **Root Cause**: Kubernetes 1.26+ removed `autoscaling/v2beta2`. Minikube running newer K8s.
- **Resolution**: Changed to `autoscaling/v2` in hpa.yaml.

## Issue: Terraform duplicate provider/outputs
- **Root Cause**: `provider "aws"` and outputs defined in both `main.tf` and dedicated `providers.tf`/`outputs.tf` files.
- **Resolution**: Removed duplicates from main.tf, kept them in their dedicated files. Added `required_providers` block.

## Issue: Terraform outputs reference non-existent resource
- **Root Cause**: `outputs.tf` referenced `aws_elasticache_cluster.shopmicro_redis` which was never defined.
- **Resolution**: Removed the `redis_endpoint` output from outputs.tf.

## Issue: OPA v1.x rego parse errors
- **Root Cause**: OPA v1.x requires `if` keyword before rule body and `contains` keyword for partial set rules.
- **Resolution**: Updated `no-public-ssh.rego` from `deny[{"msg": msg}] {` to `deny contains {"msg": msg} if {`, and `=` to `==` for comparison.

## Issue: Go module path prevents build
- **Root Cause**: Module path `tools/healthcheck` uses forward slash which can cause issues with some Go toolchain versions.
- **Resolution**: Changed module path to `github.com/shopmicro/healthcheck`.

## Issue: Minikube not loading updated Docker images
- **Root Cause**: Minikube caches images by tag. Rebuilding with same tag doesn't update the cached image.
- **Resolution**: Used unique tags (v2, v3) when rebuilding and used `kubectl set image` to update deployments.

## Issue: Docker credential store error
- **Root Cause**: WSL2 `~/.docker/config.json` had `credsStore: "desktop"` referencing Windows Docker Desktop credential helper.
- **Resolution**: Replaced config.json content with `{}`.

## Issue: Ansible inventory YAML structure invalid
- **Root Cause**: hosts.yml had hosts nested directly under `hosts:` key instead of proper group/children hierarchy.
- **Resolution**: Restructured to use `all:` top-level key with `children:` for app_servers, db_servers, cache_servers groups.