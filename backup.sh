#!/bin/bash

# ==============================
# Docker DR Project - Backup Script
# Author: Vineet Tyagi
# ==============================

set -e

# Configuration
PROJECT_DIR="/home/vineet-tyagi/docker-dr-project"
BACKUP_DIR="$PROJECT_DIR/backups"
DB_CONTAINER="db"
DB_USER="postgres"
DB_NAME="appdb"

DATE=$(date +%Y-%m-%d_%H-%M-%S)

DB_BACKUP_FILE="$BACKUP_DIR/db/db_backup_$DATE.sql"
VOLUME_BACKUP_FILE="$BACKUP_DIR/volume/volume_backup_$DATE.tar.gz"

mkdir -p "$BACKUP_DIR/db"
mkdir -p "$BACKUP_DIR/volume"

echo "========================================"
echo "[$DATE] Starting backup process..."
echo "========================================"

# ------------------------------
# 1️⃣ Database Backup
# ------------------------------

echo "Backing up database..."

if docker exec "$DB_CONTAINER" pg_dump -U "$DB_USER" "$DB_NAME" > "$DB_BACKUP_FILE"; then
    echo "[$DATE] Database backup successful: $DB_BACKUP_FILE"
else
    echo "[$DATE] ERROR: Database backup failed!"
    exit 1
fi

# ------------------------------
# 2️⃣ Volume Backup (Dynamic)
# ------------------------------

echo "Backing up postgres volume..."

VOLUME_NAME=$(docker volume ls --format "{{.Name}}" | grep docker-dr-project_postgres_data)

if [ -n "$VOLUME_NAME" ]; then
    if docker run --rm \
        -v "$VOLUME_NAME":/volume \
        -v "$BACKUP_DIR/volume":/backup \
        alpine \
        tar czf "/backup/volume_backup_$DATE.tar.gz" /volume; then
        
        echo "[$DATE] Volume backup successful: $VOLUME_BACKUP_FILE"
    else
        echo "[$DATE] ERROR: Volume backup failed!"
        exit 1
    fi
else
    echo "[$DATE] ERROR: Postgres volume not found!"
    exit 1
fi

echo "========================================"
echo "[$DATE] Backup completed successfully."
echo "========================================"
