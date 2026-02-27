# Database Outage Incident Runbook

## Purpose
This document serves as a runbook for handling database outages in the ShopMicro application. It outlines the steps to diagnose, mitigate, and recover from database-related issues.

## Symptoms of Database Outage
- Application errors related to database connectivity.
- Slow response times or timeouts when accessing data.
- Logs indicating failed database queries or connection errors.

## Immediate Actions
1. **Check Database Status**
   - Verify if the PostgreSQL service is running.
   - Use the command: `kubectl get pods -n shopmicro` to check the status of the PostgreSQL pod.

2. **Inspect Logs**
   - Check the logs of the PostgreSQL pod for any error messages.
   - Use the command: `kubectl logs <postgres-pod-name> -n shopmicro`.

3. **Verify Connectivity**
   - Ensure that the backend service can connect to the PostgreSQL database.
   - Use a health check endpoint or a direct database query from the backend service.

## Mitigation Steps
1. **Restart Database Pod**
   - If the PostgreSQL pod is not running, restart it using:
     ```
     kubectl delete pod <postgres-pod-name> -n shopmicro
     ```

2. **Check Resource Limits**
   - Ensure that the PostgreSQL pod has sufficient resources (CPU and memory).
   - Adjust resource requests/limits in the `k8s/postgres.yaml` file if necessary.

3. **Scale Database**
   - If the database is under heavy load, consider scaling the database deployment.

## Recovery Steps
1. **Restore from Backup**
   - If data corruption is suspected, restore the database from the latest backup.
   - Use the backup script located in `scripts/backup-postgres.sh`.

2. **Monitor Application Health**
   - After recovery, monitor the application for any further issues.
   - Check the health endpoints of the backend and ML services.

## Post-Incident Review
- Document the incident in `work-log/troubleshooting-notes.md`.
- Analyze the root cause of the outage and implement preventive measures.
- Update this runbook with any new findings or procedures.

## Contacts
- **DevOps Team:** [DevOps Team Email]
- **Database Administrator:** [DBA Email]

This runbook should be reviewed regularly and updated as necessary to ensure it remains relevant and effective.