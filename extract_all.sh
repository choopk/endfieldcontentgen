#!/bin/bash

# Arknights Endfield Full Extraction Script
# Extracts all game assets to D:\endfielddumps

set -e

export PATH="$HOME/.dotnet:$PATH"

VFS_PATH="/mnt/c/Program Files/GRYPHLINK/games/EndField Game/Endfield_Data/StreamingAssets/VFS"
OUTPUT_DIR="/mnt/d/endfielddumps"
TOOL="$HOME/FkArkEnd/Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll"

echo "=== Arknights Endfield Extraction ==="
echo "Source: $VFS_PATH"
echo "Output: $OUTPUT_DIR"
echo ""

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Step 1: Dump all .blc files to generate manifests
echo "=== Step 1: Dumping .blc manifests ==="
count=0
total=$(find "$VFS_PATH" -name "*.blc" | wc -l)

for blc in "$VFS_PATH"/*/*.blc; do
    count=$((count + 1))
    echo "[$count/$total] Processing $(basename "$blc")"
    dotnet "$TOOL" "$blc" 2>&1 | grep -v "^$"
done

echo ""
echo "=== Step 2: Extracting .chk files ==="
count=0
total=$(find "$VFS_PATH" -name "*.chk" | wc -l)

for chk in "$VFS_PATH"/*/*.chk; do
    count=$((count + 1))
    echo "[$count/$total] Extracting $(basename "$chk")..."
    dotnet "$TOOL" "$chk" "$OUTPUT_DIR" 2>&1 | tail -1
done

echo ""
echo "=== Extraction Complete ==="
echo "Output: $OUTPUT_DIR"
du -sh "$OUTPUT_DIR"
