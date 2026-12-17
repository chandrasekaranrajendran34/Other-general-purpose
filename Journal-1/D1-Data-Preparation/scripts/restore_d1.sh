#!/bin/bash
set -euo pipefail
umask 077

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 /path/to/D1_backup.tar.gz"
    exit 1
fi

ARCHIVE="$(readlink -f -- "$1")"

if [[ ! -f "$ARCHIVE" ]]; then
    echo "ERROR: Backup archive not found."
    exit 1
fi

CHECKSUM="${ARCHIVE}.sha256"

if [[ ! -f "$CHECKSUM" ]]; then
    echo "ERROR: SHA-256 checksum file not found."
    exit 1
fi

echo "Verifying backup checksum..."
(
    cd "$(dirname "$ARCHIVE")"
    sha256sum -c "$(basename "$CHECKSUM")"
)

echo "Checking archive contents..."
tar -tzf "$ARCHIVE" | awk '
{
    if ($0 ~ /^\// || $0 !~ /^D1(\/|$)/ ||
        $0 ~ /(^|\/)\.\.(\/|$)/) {
        print "Unsafe archive path:", $0
        bad=1
    }
}
END { exit bad }
'

STAMP="$(date -u +%Y%m%d_%H%M%S)"
RESTORE_BASE="/home/D1_Restores"
DEST="$RESTORE_BASE/D1_RESTORED_${STAMP}"

mkdir -p "$RESTORE_BASE"

if [[ -e "$DEST" ]]; then
    echo "ERROR: Restore destination already exists."
    exit 1
fi

mkdir -m 700 "$DEST"

echo "Restoring into: $DEST"
tar -xzf "$ARCHIVE" -C "$DEST"

if [[ ! -d "$DEST/D1" ]]; then
    echo "ERROR: Restored D1 directory is missing."
    exit 1
fi

echo
echo "RESTORE SUCCESSFUL"
echo "Restored package: $DEST/D1"
echo "Original D1 directory was not modified."
