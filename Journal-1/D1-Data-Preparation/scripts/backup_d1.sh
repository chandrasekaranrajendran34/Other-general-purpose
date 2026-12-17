#!/bin/bash
set -euo pipefail
umask 077

SOURCE="/root/RCS/DataPrep/D1"
BACKUP_DIR="/home/D1_Backups"
STAMP="$(date -u +%Y%m%d_%H%M%S)"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

ARCHIVE="$BACKUP_DIR/D1_${STAMP}.tar.gz"
TEMP="$BACKUP_DIR/.D1_${STAMP}.tmp"

if [[ ! -d "$SOURCE" ]]; then
    echo "ERROR: D1 source directory not found."
    exit 1
fi

echo "Creating D1 backup..."
tar -czf "$TEMP" -C /root/RCS/DataPrep D1

echo "Checking archive..."
tar -tzf "$TEMP" >/dev/null
mv "$TEMP" "$ARCHIVE"

cd "$BACKUP_DIR"
sha256sum "$(basename "$ARCHIVE")" \
    > "$(basename "$ARCHIVE").sha256"

sha256sum -c "$(basename "$ARCHIVE").sha256"

echo
echo "BACKUP SUCCESSFUL"
echo "Archive: $ARCHIVE"
echo "Checksum: $ARCHIVE.sha256"
echo "Size:"
du -h "$ARCHIVE"
