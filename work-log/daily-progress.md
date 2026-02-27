# Daily Progress Log for ShopMicro Project

## Date: 20-02-2026

### Progress Summary:
- **Initialized project repository**: Set up the basic structure for the ShopMicro project.
- **Configured local development environment**: Installed necessary tools including Docker, Docker Compose, Terraform, and Ansible.
- **Containerized services**: Created Dockerfiles for backend, ML service, and frontend.
- **Set up Docker Compose**: Defined services in `docker-compose.yml` for local orchestration.
- **Kubernetes setup**: Created initial Kubernetes manifests in the `k8s/` directory.
- **Infrastructure as Code (IaC)**: Started defining Terraform configurations in the `infrastructure/terraform/` directory.
- **Configuration as Code (CaC)**: Began setting up Ansible roles and playbooks in the `infrastructure/ansible/` directory.
- **Observability**: Initiated observability configurations in the `observability/` directory.

### Key Commands Used:
- `docker-compose up` - To start local services.
- `kubectl apply -f k8s/namespace.yaml` - To create the Kubernetes namespace.
- `terraform init` - To initialize Terraform configuration.
- `ansible-playbook -i infrastructure/ansible/inventory/hosts.yml infrastructure/ansible/playbooks/configure-nodes.yml` - To configure nodes using Ansible.

### Outcome:
- Successfully set up the local development environment and verified that all services can communicate with each other.
- Initial Kubernetes resources created and ready for further configuration.
- Terraform and Ansible configurations are in progress.

### Next Steps:
- Complete the Kubernetes manifests for all services.
- Implement observability features including metrics and logging.
- Finalize Terraform and Ansible configurations for deployment.

---

## 2026-02-23 - Kubernetes Deployment on Minikube
- Started Minikube cluster (already running)
- Loaded 3 Docker images into Minikube (backend, frontend, ml-service)
- Applied all K8s manifests: namespace, secrets, configmaps, postgres, redis, backend, ml-service, frontend, ingress, hpa
- Enabled ingress and metrics-server addons
- Fixed backend Redis hang (added cache.isReady guard)
- Fixed frontend: switched to multi-stage nginx Dockerfile (Vite dev server EMFILE crash + allowedHosts)
- All 6/6 K8s endpoint tests passing via port-forward
- Ingress routing verified: shopmicro.local -> frontend (192.168.49.2)
- HPA tracking CPU/memory for backend, frontend, ml-service

---

## 2026-02-23 - Phase 3: CI/CD, IaC, Tooling, Documentation

### CI/CD Workflows Fixed
- Rewrote `.github/workflows/ci.yml`: 3-job pipeline (lint-and-build, docker-build-push, integration-test) with actions v4/v5
- Rewrote `.github/workflows/deploy.yml`: workflow_run trigger, kubectl v4, rollout verification with 120s timeout
- Rewrote `.github/workflows/drift-check.yml`: weekly cron + manual dispatch, terraform plan -detailed-exitcode, OPA policy check

### Infrastructure
- Fixed root `Makefile`: correct image names, `docker compose` syntax
- Fixed Terraform: removed duplicate provider/outputs from main.tf, added required_providers block, updated outputs.tf (removed non-existent redis resource), ran `terraform fmt`
- `terraform init -backend=false && terraform validate` -- PASS
- Fixed Ansible inventory `hosts.yml`: corrected YAML structure to proper groups/children format
- `ansible-playbook --syntax-check` -- PASS

### Policy & Tooling
- Updated OPA policy `no-public-ssh.rego` to v1 syntax (`if`/`contains` keywords)
- OPA eval test: POST denied, GET allowed -- PASS
- Fixed Go healthcheck `go.mod` module path, built and smoke-tested binary
- `go build` + HTTP test -- PASS

### Documentation
- Wrote comprehensive `CAPSTONE_REPORT.md` covering all 17 sections
- Updated this daily progress log

### Key Commands
- `terraform init -backend=false && terraform validate`
- `opa eval -d no-public-ssh.rego -i /dev/stdin 'data.main.deny'`
- `go build -o healthcheck .`
- `ansible-playbook --syntax-check playbooks/configure-nodes.yml`

### Verification Summary
All components validated: Docker Compose (10/10), K8s (6/6), Terraform, Ansible, OPA, Go, CI/CD workflows.
