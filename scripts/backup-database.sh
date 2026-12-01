
#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$PROJECT_ROOT/backups"
BACKUP_DATE="$(date +%F)"
BACKUP_FILE="$BACKUP_DIR/shopsphere-app-$BACKUP_DATE.dump"

cd "$PROJECT_ROOT"
mkdir -p "$BACKUP_DIR"
umask 077

if [[ -e "$BACKUP_FILE" ]]; then
  echo "Backup already exists: $BACKUP_FILE"
  exit 1
fi

trap 'unset SUPABASE_DB_PASSWORD' EXIT
read -rsp "Enter Supabase database password: " SUPABASE_DB_PASSWORD
echo


if docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$BACKUP_DIR:/backup" \
  -e PGPASSWORD="$SUPABASE_DB_PASSWORD" \
  -e PGSSLMODE=require \
  postgres:17-alpine \
  pg_dump \
    -h aws-0-ap-southeast-1.pooler.supabase.com \
    -p 5432 \
    -U postgres.ewuvujdotjeooosnmwil \
    -d postgres \
    --schema=public \
    --format=custom \
    --no-owner \
    --no-acl \
    --file="/backup/shopsphere-app-$BACKUP_DATE.dump"
then
  chmod 600 "$BACKUP_FILE"
  echo "Backup created: $BACKUP_FILE"
  ls -lh "$BACKUP_FILE"
else
  echo "Backup failed."
  rm -f "$BACKUP_FILE"
  exit 1
fi

unset SUPABASE_DB_PASSWORD
