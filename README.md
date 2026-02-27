# ShopMicro Project

## Problem Statement
ShopMicro is a microservices-based e-commerce platform designed to provide a seamless shopping experience. The platform consists of multiple services, including a frontend built with React, a backend API using Node.js and Express, a machine learning recommendation service developed in Python with Flask, and a PostgreSQL database for data storage, complemented by Redis for caching.

## Architecture Summary
The architecture of ShopMicro is designed to be scalable, secure, and maintainable. It utilizes Docker for containerization, Kubernetes for orchestration, and Terraform and Ansible for infrastructure and configuration management. Observability is achieved through metrics, logs, and traces, ensuring that the platform is monitored effectively.

### High-Level Architecture Diagram
```
+------------------+       +------------------+       +------------------+
|   Frontend       |       |   Backend API    |       |   ML Service     |
|   (React)        |       |   (Node.js)     |       |   (Python)       |
+------------------+       +------------------+       +------------------+
          |                          |                          |
          +--------------------------+--------------------------+
                                         |
                                   +------------------+
                                   |   PostgreSQL     |
                                   +------------------+
                                         |
                                   +------------------+
                                   |      Redis       |
                                   +------------------+
```

## Prerequisites and Tooling Versions
- Docker: 20.10.0 or higher
- Docker Compose: 1.29.0 or higher
- Kubernetes: v1.21.0 or higher
- Terraform: 1.0.0 or higher
- Ansible: 2.10 or higher
- Node.js: 14.x or higher
- Python: 3.8 or higher
- Go: 1.16 or higher

## Exact Deploy Commands
1. Build and start the services locally:
   ```
   docker-compose up --build
   ```
2. Deploy to Kubernetes:
   ```
   kubectl apply -f k8s/namespace.yaml
   kubectl apply -f k8s/
   ```

## Exact Test/Verification Commands
1. Verify the backend service:
   ```
   curl http://localhost:8080/health
   ```
2. Verify the ML service:
   ```
   curl http://localhost:5000/health
   ```

## Observability Usage Guide
To view metrics, logs, and traces:
1. Access Grafana at `http://localhost:3000`.
2. Use the provided dashboards for insights into service health and performance.

## Rollback Procedure
To rollback a deployment in Kubernetes:
1. Identify the deployment:
   ```
   kubectl get deployments -n shopmicro
   ```
2. Rollback to the previous revision:
   ```
   kubectl rollout undo deployment/backend -n shopmicro
   ```

## Security Controls Implemented
- Secrets management using Kubernetes Secrets.
- Environment variables for sensitive configurations.
- Network policies to enforce least-privilege access.

## Backup/Restore Procedure
To backup the PostgreSQL database:
```
docker exec -t <postgres_container_name> pg_dumpall -c -U postgres > backup.sql
```
To restore the database:
```
cat backup.sql | docker exec -i <postgres_container_name> psql -U postgres
```

## Known Limitations and Next Improvements
- Currently, the application does not support multi-tenancy.
- Future improvements could include implementing a more robust CI/CD pipeline and enhancing observability features.