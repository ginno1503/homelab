#!/bin/bash
set -euo pipefail
umask 077

DEST=/var/backups/ubuntu-dmz
FILE="$DEST/config-$(date +%F_%H%M).tar.gz"

mkdir -p "$DEST"
tar -czf "$FILE" -C / etc home/lab
find "$DEST" -name 'config-*.tar.gz' -mtime +7 -delete
echo "$(date '+%F %T') OK $FILE" >> /var/log/backup-config.log
