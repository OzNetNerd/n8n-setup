#!/usr/bin/env bash
set -euo pipefail

# ------------------------------
# Configuration
# ------------------------------
BASE_DIR="$HOME/n8n"
BACKUP_DIR="$BASE_DIR/backups"
COMPOSE_FILE="$BASE_DIR/docker-compose.yml"
VOLUME_NAME="n8n_n8n_data"
IMAGE="docker.n8n.io/n8nio/n8n"

# ------------------------------
# Helpers
# ------------------------------
die() {
  echo "ERROR: $1"
  exit 1
}

require() {
  command -v "$1" >/dev/null 2>&1 || die "$1 not installed"
}

header() {
  echo
  echo "==> $1"
}

preflight() {
  require docker
  docker compose version >/dev/null 2>&1 || die "docker compose not available"
  [ -f "$COMPOSE_FILE" ] || die "docker-compose.yml missing"
  mkdir -p "$BACKUP_DIR"
}

container_exists() {
  docker compose ps -a --services | grep -q n8n
}

container_running() {
  docker compose ps --status running | grep -q n8n
}

# ------------------------------
# Actions
# ------------------------------
install() {
  header "Installing n8n"

  preflight

  if container_exists; then
    die "n8n already exists — refusing to overwrite"
  fi

  docker volume create "$VOLUME_NAME" >/dev/null 2>&1 || true

  docker compose up -d

  echo "n8n installed and started."
  echo "Open http://localhost:5678"
}

start() {
  header "Starting n8n"
  preflight
  docker compose up -d
}

stop() {
  header "Stopping n8n"
  preflight
  docker compose down
}

restart() {
  header "Restarting n8n"
  preflight
  docker compose down
  docker compose up -d
}

status() {
  header "n8n status"
  preflight
  docker compose ps
}

backup() {
  header "Creating backup"
  preflight

  TS=$(date +"%Y-%m-%d_%H-%M")
  FILE="$BACKUP_DIR/n8n_$TS.tar.gz"

  docker run --rm \
    -v "$VOLUME_NAME":/data \
    -v "$BACKUP_DIR":/backup \
    alpine \
    tar czf "/backup/$(basename "$FILE")" -C /data .

  echo "Verifying backup..."
  tar tzf "$FILE" >/dev/null || die "Backup verification failed"

  echo "Backup OK: $FILE"
}

restore() {
  preflight

  FILE="${1:-}"
  [ -f "$FILE" ] || die "Backup file not found"

  header "Restoring from $FILE"

  tar tzf "$FILE" >/dev/null || die "Invalid backup archive"

  docker compose down

  docker run --rm \
    -v "$VOLUME_NAME":/data \
    -v "$(dirname "$FILE")":/backup \
    alpine \
    sh -c "rm -rf /data/* && tar xzf /backup/$(basename "$FILE") -C /data"

  docker compose up -d

  echo "Restore complete."
}

update() {
  header "Updating n8n"
  preflight

  echo "Running safety backup..."
  backup

  docker compose pull
  docker compose up -d

  docker image prune -f

  echo "Update complete."
}

server() {
  header "Server checks"

  echo "Docker:"
  docker --version

  echo
  echo "Compose:"
  docker compose version

  echo
  echo "Disk usage:"
  df -h "$HOME"

  echo
  echo "n8n image:"
  docker images "$IMAGE"
}

help() {
  echo "Usage: $0 {install|start|stop|restart|status|backup|restore <file>|update|server|-h|--help}"
  echo
  echo "Commands:"
  echo "  install          Fresh install and start container"
  echo "  start            Start container"
  echo "  stop             Stop container"
  echo "  restart          Restart container"
  echo "  status           Show container status"
  echo "  backup           Create a verified backup"
  echo "  restore <file>   Restore from a backup file"
  echo "  update           Pull latest image with pre-backup and restart"
  echo "  server           Show Docker and disk info"
  echo "  -h, --help       Show this help message"
}

# ------------------------------
# CLI
# ------------------------------
case "${1:-}" in
  install) install ;;
  start) start ;;
  stop) stop ;;
  restart) restart ;;
  status) status ;;
  backup) backup ;;
  restore) restore "$2" ;;
  update) update ;;
  server) server ;;
  -h|--help) help ;;
  *)
    help
    exit 1
    ;;
esac