#!/bin/bash

# ==============================
# Docker DR Project - Restore Script
# Author: Vineet Tyagi
# ==============================

set -e

PROJECT_DIR="/home/vineet-tyagi/docker-dr-project"
BACKUP_DIR="$PROJECT_DIR/backups/db"
DB_CONTAINER="db"
DB_USER="postgres"
DB_NAME="appdb"

echo "========================================"
echo "Starting Disaster Recovery Process..."
echo "========================================"

cd $PROJECT_DIR

# ------------------------------
# 1️⃣ Stop Containers
# ------------------------------
echo "Stopping containers..."
docker-compose down

# ------------------------------
# 2️⃣ Remove Old DB Volume (Dynamic)
# ------------------------------
echo "Removing old DB volume..."

VOLUME_NAME=$(docker volume ls --format "{{.Name}}" | grep postgres_data)

if [ -n "$VOLUME_NAME" ]; then
  docker volume rm $VOLUME_NAME
  echo "Old volume removed."
else
  echo "No existing volume found."
fi

# ------------------------------
# 3️⃣ Start DB Container Only
# ------------------------------
echo "Starting fresh DB container..."
docker-compose up -d db

echo "Waiting for DB to initialize..."
sleep 10

# ------------------------------
# 4️⃣ Find Latest Backup File
# ------------------------------
LATEST_BACKUP=$(ls -t $BACKUP_DIR/db_backup_*.sql 2>/dev/null | head -n 1)

if [ -z "$LATEST_BACKUP" ]; then
  echo "No backup file found! Exiting..."
  exit 1
fi

echo "Latest backup found: $LATEST_BACKUP"

# ------------------------------
# 5️⃣ Restore Database
# ------------------------------
echo "Restoring database..."

cat $LATEST_BACKUP | docker exec -i $DB_CONTAINER psql -U $DB_USER $DB_NAME

echo "Database restored successfully."

# ------------------------------
# 6️⃣ Start All Containers
# ------------------------------
echo "Starting all services..."
docker-compose up -d

sleep 5

# ------------------------------
# 7️⃣ Health Check
# ------------------------------
echo "Checking application health..."

STATUS=$(curl -s http://localhost:5000/health)

if [[ "$STATUS" == "Backend OK" ]]; then
  echo "========================================"
  echo "Application recovered successfully!"
  echo "========================================"
else
  echo "Application health check failed!"
  exit 1
fi
