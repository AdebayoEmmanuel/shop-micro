# ShopMicro Capstone Report

## 1. Project Overview

ShopMicro is a microservices-based e-commerce platform deployed on Kubernetes (Minikube). The system consists of five services: a React frontend, a Node.js/Express backend API, a Python/Flask ML recommendation service, PostgreSQL for persistent storage, and Redis for caching.

The project demonstrates end-to-end DevOps practices including containerization, orchestration, infrastructure as code, configuration management, CI/CD pipelines, policy enforcement, and observability.

---

## 2. Architecture

```
                        Ingress (shopmicro.local)
                        nginx-ingress @ 192.168.49.2
                               |
            +------------------+------------------+
            |                  |                  |
         /  path           /api path          /ml path
            |                  |                  |
    +-------+------+   +------+------+   +-------+------+
    |  Frontend    |   |  Backend    |   |  ML Service  |
    |  nginx:3000  |   |  express:   |   |  flask:5000  |
    |  (React SPA) |   |  8080       |   |  (Python)    |
    +--------------+   +------+------+   +--------------+
                              |
                 +------------+------------+
                 |                         |
          +------+------+          +------+------+
          |  PostgreSQL |          |    Redis    |
          |  :5432      |          |    :6379    |
          |  (PVC 1Gi)  |          |  (cache)    |
          +-------------+          +-------------+
```

All services run in the `shopmicro` Kubernetes namespace with HorizontalPodAutoscalers configured for backend (1-10 replicas), frontend (1-5), and ml-service (1-5), scaling on CPU and memory utilization at 50% threshold.

---

## 3. Technology Stack

| Component          | Technology                  | Version   |
|--------------------|-----------------------------|-----------|
| Container Runtime  | Docker                      | 29.1.3    |
| Orchestration      | Kubernetes (Minikube)       | 1.37.0    |
| IaC                | Terraform                   | 1.14.5    |
| CaC                | Ansible                     | 2.16.3    |
| Policy Engine      | Open Policy Agent (OPA)     | 1.13.2    |
| Custom Tooling     | Go healthcheck              | 1.22      |
| Frontend           | React + Vite (nginx serve)  | -         |
| Backend            | Node.js + Express           | 24.x      |
| ML Service         | Python + Flask              | 3.12      |
| Database           | PostgreSQL                  | 15        |
| Cache              | Redis                       | 7-alpine  |
| Observability      | Prometheus + Grafana        | -         |

---

## 4. Containerization (Docker Compose)

All services are containerized and orchestrated locally via Docker Compose:

- **Backend**: Node.js image, health check via `curl http://localhost:8080/health`
- **Frontend**: Multi-stage build (node build -> nginx:alpine serve on port 3000)
- **ML Service**: Python/Flask image with CORS support
- **PostgreSQL**: Official image with init SQL script, `service_healthy` dependency
- **Redis**: Official image with health check, `service_healthy` dependency
- **Prometheus**: Scrapes backend (:8080/metrics) and ml-service (:5000/metrics)
- **Grafana**: Dashboards with Prometheus datasource on port 3001

All 10/10 endpoint tests pass locally (health, products, recommendations, metrics).

### Build and Run
```bash
docker compose build
docker compose up -d
# Verification
curl http://localhost:8080/health
curl http://localhost:8080/products
curl http://localhost:5000/health
curl http://localhost:3000
```

---

## 5. Kubernetes Deployment

### Resources Deployed
- Namespace: `shopmicro`
- Secrets: `shopmicro-secrets` (DB credentials, base64-encoded)
- ConfigMaps: `shopmicro-config` (DB_HOST, DB_NAME, REDIS_URL), `postgres-init` (init.sql)
- Deployments: postgres, redis, backend, frontend, ml-service
- Services: ClusterIP for all 5 services
- PVC: 1Gi for PostgreSQL data
- Ingress: nginx-ingress with host `shopmicro.local`
- HPAs: backend (1-10), frontend (1-5), ml-service (1-5)

### Deploy Commands
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/configmaps.yaml
kubectl apply -f k8s/postgres.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/ml-service.yaml
kubectl apply -f k8s/frontend.yaml
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/hpa.yaml
```

### Verification
```bash
kubectl get pods -n shopmicro    # All 5 pods Running
kubectl get svc -n shopmicro     # All services with ClusterIPs
kubectl get hpa -n shopmicro     # HPAs tracking CPU/memory
curl -H "Host: shopmicro.local" http://192.168.49.2/           # Frontend
curl -H "Host: shopmicro.local" http://192.168.49.2/api/health # Backend
```

All 6/6 Kubernetes endpoint tests pass.

---

## 6. Infrastructure as Code (Terraform)

Terraform configurations in `infrastructure/terraform/` provision AWS resources:

- **VPC** with configurable CIDR block
- **Subnet** in us-east-1a
- **Security Group** allowing HTTP (80), HTTPS (443), all egress
- **RDS PostgreSQL** instance (db.t2.micro, 20GB)
- **DB Subnet Group** for RDS placement

Provider versions pinned: AWS ~> 5.0, Random ~> 3.0. S3 backend configured for remote state (placeholder bucket).

### Validation
```bash
cd infrastructure/terraform
terraform init -backend=false
terraform validate    # Success! The configuration is valid.
terraform fmt -check  # Passes
```

---

## 7. Configuration Management (Ansible)

Ansible playbooks in `infrastructure/ansible/` automate node configuration:

- **Playbook**: `configure-nodes.yml` - installs system packages, Docker, Kubernetes tools, Python/pip
- **Inventory**: `hosts.yml` - defines app_servers, db_servers, cache_servers groups
- **Roles**: common (base packages), docker (runtime), k8s-tools (kubectl, kubelet, kubeadm)

### Validation
```bash
cd infrastructure/ansible
ansible-playbook --syntax-check playbooks/configure-nodes.yml  # Passes
```

---

## 8. CI/CD Pipelines

Three GitHub Actions workflows in `.github/workflows/`:

### ci.yml (Continuous Integration)
Triggered on push/PR to main. Three jobs:
1. **lint-and-build** - Checkout, Node.js setup, backend lint/build, Python lint, Go build
2. **docker-build-push** - Builds and pushes images to DockerHub (imetroduck/) with SHA tags
3. **integration-test** - Spins up Docker Compose, runs health check curls

### deploy.yml (Continuous Deployment)
Triggered by CI workflow completion. Deploys all K8s manifests to cluster, verifies rollout with 120s timeout.

### drift-check.yml (Infrastructure Drift Detection)
Weekly schedule (Monday 06:00 UTC) + manual dispatch:
1. **terraform-drift** - `terraform plan -detailed-exitcode` to detect config drift
2. **opa-policy-check** - Evaluates OPA deny rules against test input

---

## 9. Policy Enforcement (OPA)

OPA policy at `infrastructure/policies/no-public-ssh.rego` denies POST requests to `/ssh/public`:

```rego
package main

deny contains {"msg": msg} if {
    input.method == "POST"
    input.path == ["ssh", "public"]
    msg := "Public SSH access is not allowed."
}
```

### Validation
```bash
# Denied (POST /ssh/public)
echo '{"method":"POST","path":["ssh","public"]}' | opa eval -d no-public-ssh.rego -i /dev/stdin 'data.main.deny'
# Result: [{"msg": "Public SSH access is not allowed."}]

# Allowed (GET /ssh/public)
echo '{"method":"GET","path":["ssh","public"]}' | opa eval -d no-public-ssh.rego -i /dev/stdin 'data.main.deny'
# Result: []
```

---

## 10. Custom Tooling (Go)

A Go-based healthcheck HTTP server at `tools/healthcheck/main.go`:
- Listens on configurable PORT (default 8080)
- Returns `{"status": "healthy"}` on GET /health
- Builds cleanly: `go build -o healthcheck .`
- Tested: starts, responds, exits cleanly

---

## 11. Observability

### Metrics
- **Prometheus** scrapes backend (:8080/metrics) and ml-service (:5000/metrics) every 15s
- Backend exposes `/metrics` endpoint with request counter

### Dashboards
- **Grafana** configured with Prometheus datasource
- Dashboard provisioning via `observability/dashboards/`

### Alerting Rules (observability/alerts.yml)
| Alert          | Condition                                     | Severity |
|----------------|-----------------------------------------------|----------|
| HighErrorRate  | >5% HTTP 500 rate over 5min                  | Critical |
| HighLatency    | P95 latency >0.5s over 5min                  | Warning  |
| ServiceDown    | Backend up == 0 for 5min                      | Critical |

### SLIs and SLOs (observability/sli-slo.md)
| SLI          | Target                             | SLO Window |
|--------------|------------------------------------|------------|
| Availability | 99.9% successful responses         | 30 days    |
| Latency      | 95% of requests within 200ms       | 30 days    |
| Error Rate   | <1% failed requests                | 30 days    |

---

## 12. Security Controls

- Kubernetes Secrets for database credentials (base64-encoded)
- Environment variables injected via ConfigMaps (no hardcoded secrets in code)
- Security Group restricts ingress to HTTP/HTTPS only
- OPA policy blocks unauthorized SSH access patterns
- Docker images use minimal base images (alpine variants)
- `.dockerignore` prevents sensitive files from entering images

---

## 13. Rollback Procedure

```bash
# View deployment history
kubectl rollout history deployment/backend -n shopmicro

# Rollback to previous revision
kubectl rollout undo deployment/backend -n shopmicro

# Rollback to specific revision
kubectl rollout undo deployment/backend -n shopmicro --to-revision=2

# Verify
kubectl rollout status deployment/backend -n shopmicro
```

---

## 14. Backup and Restore

### Backup PostgreSQL
```bash
kubectl exec -n shopmicro deploy/postgres -- pg_dumpall -c -U postgres > backup.sql
```

### Restore PostgreSQL
```bash
cat backup.sql | kubectl exec -i -n shopmicro deploy/postgres -- psql -U postgres
```

---

## 15. Issues Encountered and Resolved

| Issue | Root Cause | Fix |
|-------|-----------|-----|
| Backend .dockerignore excluded package.json | `*.json` pattern too broad | Removed `*.json` from .dockerignore |
| Frontend EMFILE crash in container | Vite dev server opens too many file watchers | Switched to multi-stage nginx build |
| Backend hanging on /products | Redis client blocking when not connected | Added `cache.isReady` guard |
| Port 6379 conflict | Host redis-server running | Removed port mapping from compose |
| Empty product list from DB | Stale postgres volume without init data | `docker compose down -v` to rebuild |
| HPA API version error | `autoscaling/v2beta2` removed in K8s 1.26+ | Changed to `autoscaling/v2` |
| Terraform duplicate errors | Outputs/provider in both main.tf and dedicated files | Removed duplicates from main.tf |
| OPA parse errors | OPA v1.x requires `if`/`contains` keywords | Updated rego syntax |
| Minikube image not updating | Cached image with same tag | Used unique tags (v2, v3) |

---

## 16. Known Limitations

- No TLS termination configured on ingress (HTTP only)
- No network policies between pods (all pods can communicate)
- Terraform backend uses placeholder S3 bucket (not connected to real AWS)
- Ansible inventory uses localhost placeholders (no remote nodes)
- No persistent volume backup automation
- Single-replica database (no HA/replication)

---

## 17. Verification Summary

| Component | Test | Result |
|-----------|------|--------|
| Docker Compose (local) | 10 endpoint tests | PASS |
| Kubernetes (Minikube) | 6 pod/service tests | PASS |
| Ingress routing | curl via Host header | PASS |
| HPA scaling | metrics-server tracking | PASS |
| Terraform | init + validate + fmt | PASS |
| Ansible | syntax-check | PASS |
| OPA policy | deny/allow eval | PASS |
| Go healthcheck | build + HTTP test | PASS |
| CI/CD workflows | YAML valid | PASS |
