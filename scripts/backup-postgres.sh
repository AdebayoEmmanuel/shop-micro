#!/bin/bash

# Backup PostgreSQL database
# Usage: ./backup-postgres.sh <backup_file>

set -e

BACKUP_FILE=${1:-"backup_$(date +%Y%m%d%H%M%S).sql"}

# Define PostgreSQL connection parameters
DB_HOST=${DB_HOST:-"localhost"}
DB_USER=${DB_USER:-"postgres"}
DB_NAME=${DB_NAME:-"shopmicro"}
DB_PORT=${DB_PORT:-5432}

# Perform the backup
pg_dump -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -p "$DB_PORT" -F c -f "$BACKUP_FILE"

echo "Backup completed: $BACKUP_FILE"