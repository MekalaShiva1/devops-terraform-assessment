#!/usr/bin/env bash
set -euo pipefail

DB_CONTAINER="terraform-assessment-postgres"
DB_NAME="appdb"
DB_USER="appuser"

BACKUP_DIR="./backups"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql"

echo "Creating backup..."

docker exec "$DB_CONTAINER" \
    pg_dump \
    -U "$DB_USER" \
    -d "$DB_NAME" \
    --format=plain \
    --no-owner \
    --no-privileges \
    > "$BACKUP_FILE"

echo "===================================="
echo "Backup completed successfully!"
echo "Backup file: $BACKUP_FILE"
echo "===================================="