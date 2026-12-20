
#!/usr/bin/env bash
# =============================================================================
# recovery_lab.sh - Lost Data Retrieval Lab
# Arch Technologies - Cyber Security Internship Task 3
#
# Creates a FAT32 disk image, copies sample files, simulates deletion,
# recovers deleted files using Sleuth Kit, PhotoRec and Foremost,
# and verifies recovered files using MD5 checksums.
#
# Safe: Works only with the disposable image in ./lab/usb.img.
#
# Requirements:
# sudo apt install dosfstools mtools sleuthkit testdisk foremost
#
# Usage:
# bash recovery_lab.sh
# =============================================================================

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

LAB="lab"
IMG="$LAB/usb.img"
SAMPLES="sample_files"
RECOVERED="recovered"

export MTOOLS_SKIP_CHECK=1

echo "[1] Checking required tools..."

for tool in dd mkfs.vfat mcopy mdir mdel fls tsk_recover photorec foremost md5sum; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: Required tool '$tool' is not installed."
        exit 1
    fi
done

mkdir -p "$LAB" "$RECOVERED"

if [ ! -d "$SAMPLES" ]; then
    echo "Error: sample_files directory not found."
    exit 1
fi

echo "[2] Creating a 48 MB FAT32 disk image..."

dd if=/dev/zero of="$IMG" bs=1M count=48 status=none
mkfs.vfat -F 32 -n ARCH_USB "$IMG" >/dev/null

echo "[3] Checking original sample files..."

shopt -s nullglob
FILES=("$SAMPLES"/*)

if [ ${#FILES[@]} -eq 0 ]; then
    echo "Error: No sample files found."
    exit 1
fi

echo "[4] Recording original MD5 checksums..."

md5sum "${FILES[@]}" > "$SAMPLES/original_md5.txt"

echo "[5] Copying sample files to the FAT32 image..."

for file in "${FILES[@]}"; do
    [ -f "$file" ] || continue
    mcopy -i "$IMG" "$file" ::/
done

mdir -i "$IMG" ::/

echo "[6] Simulating accidental file deletion..."

for file in "${FILES[@]}"; do
    [ -f "$file" ] || continue
    filename="$(basename "$file")"
    mdel -i "$IMG" "::/$filename" || true
done

echo "Directory after deletion:"
mdir -i "$IMG" ::/ || true

echo "[7] Recovery A - The Sleuth Kit..."

rm -rf "$RECOVERED/sleuthkit"
mkdir -p "$RECOVERED/sleuthkit"

fls -r -d "$IMG"
tsk_recover -e "$IMG" "$RECOVERED/sleuthkit"

echo "[8] Recovery B - PhotoRec..."

rm -rf "$RECOVERED/photorec"
mkdir -p "$RECOVERED/photorec"

photorec /log /d "$PROJECT_DIR/$RECOVERED/photorec" /cmd "$PROJECT_DIR/$IMG" partition_none,search

echo "[9] Recovery C - Foremost..."

rm -rf "$RECOVERED/foremost"

foremost -v -i "$IMG" -o "$RECOVERED/foremost"

echo "[10] Generating recovered-file MD5 checksums..."

find "$RECOVERED/sleuthkit" -type f -exec md5sum {} + \
    > recovered_md5.txt

find "$RECOVERED/photorec" -type f -exec md5sum {} + \
    > photorec_md5.txt

find "$RECOVERED/foremost" -type f -exec md5sum {} + \
    > foremost_md5.txt

echo "[11] Verifying Sleuth Kit recovered files..."

while read -r hash original; do
    filename="$(basename "$original")"

    match=""

    while IFS= read -r recovered_file; do
        if [ -f "$recovered_file" ] &&
           [ "$(md5sum "$recovered_file" | awk '{print $1}')" = "$hash" ]; then
            match="$recovered_file"
            break
        fi
    done < <(find "$RECOVERED/sleuthkit" -type f)

    if [ -n "$match" ]; then
        echo "MATCH: $filename"
    else
        echo "NOT MATCHED: $filename"
    fi
done < "$SAMPLES/original_md5.txt"

echo "[done] Recovery lab completed."
echo "Sleuth Kit: $RECOVERED/sleuthkit"
echo "PhotoRec:   $RECOVERED/photorec"
echo "Foremost:   $RECOVERED/foremost"
echo "MD5 files:  $SAMPLES/original_md5.txt and project root"
