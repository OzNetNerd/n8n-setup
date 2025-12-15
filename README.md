# n8n Homelab Setup

Single-server, SQLite-based n8n deployment using Docker Compose.


## Directory layout

```
~/n8n/
├── docker-compose.yml # Service definition
├── .env # Environment variables
├── n8n.sh # Lifecycle & management script
├── backups/ # Volume backups (tar.gz)
└── README.md # This file
```

## Usage

All commands are executed via the management script `n8n.sh`.

```
| Command | Description |
|---------|-------------|
| `./n8n.sh install` | Fresh install (creates volume and starts container) |
| `./n8n.sh start` | Start the n8n container |
| `./n8n.sh stop` | Stop the container |
| `./n8n.sh restart` | Restart the container |
| `./n8n.sh status` | Show container status |
| `./n8n.sh backup` | Create a backup (verified tar.gz in `backups/`) |
| `./n8n.sh restore <file>` | Restore from a backup file |
| `./n8n.sh update` | Pull latest image, auto-backup, restart container |
| `./n8n.sh server` | Show server info: Docker version, disk usage, image info |
| `./n8n.sh -h` / `--help` | Show help message |
```

## Examples

```
# Install and start n8n
./n8n.sh install

# Create a backup
./n8n.sh backup

# Update n8n safely
./n8n.sh update

# Restore from backup
./n8n.sh restore backups/n8n_2025-12-15_12-00.tar.gz

# Check status
./n8n.sh status
```