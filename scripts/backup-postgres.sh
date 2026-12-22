#!/usr/bin/env bash
set -euo pipefail

umask 077

CONTAINER="${POSTGRES_CONTAINER:-cofrinho-postgres}"
DB_USER="${POSTGRES_USER:-cofrinho}"
DB_NAME="${POSTGRES_DB:-cofrinho_db}"
BACKUP_DIR="${BACKUP_DIR:-/opt/novactrum/products/cofrinho/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"

mkdir -p "$BACKUP_DIR"

TIMESTAMP="$(date -u +%Y%m%d_%H%M%S)"
OUT_FILE="${BACKUP_DIR}/pg_${TIMESTAMP}.sql.gz"
TMP_FILE="${OUT_FILE}.tmp"

trap 'rm -f "$TMP_FILE"' EXIT

docker exec "$CONTAINER" pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$TMP_FILE"
mv "$TMP_FILE" "$OUT_FILE"

find "$BACKUP_DIR" -maxdepth 1 -name 'pg_*.sql.gz' -type f -mtime +"$RETENTION_DAYS" -delete
echo "Backup criado com sucesso: $OUT_FILE"
