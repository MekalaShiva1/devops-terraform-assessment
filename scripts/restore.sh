#!/usr/bin/env bash
set -euo pipefail

DB_CONTAINER="terraform-assessment-postgres"
DB_NAME="appdb"
DB_USER="appuser"

BACKUP_DIR="./backups"

RESTORE_FILE=$(ls -1t "$BACKUP_DIR"/*.sql 2>/dev/null | head -n 1)

if [[ -z "$RESTORE_FILE" ]]; then
    echo "No backup file found in $BACKUP_DIR"
    exit 1
fi

echo "Restoring from: $RESTORE_FILE"

docker exec "$DB_CONTAINER" \
    psql -U "$DB_USER" -d "$DB_NAME" \
    -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"

cat "$RESTORE_FILE" | docker exec -i "$DB_CONTAINER" \
    psql -U "$DB_USER" -d "$DB_NAME"

echo "===================================="
echo "Restore completed successfully!"
echo "===================================="