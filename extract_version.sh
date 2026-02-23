#!/bin/bash

# Arknights Endfield Versioned Extraction Script
# Usage: ./extract_version.sh [version]
# Example: ./extract_version.sh 1.0.1

set -e

export PATH="$HOME/.dotnet:$PATH"

VERSION="${1:-$(date +%Y%m%d)}"
VFS_PATH="/mnt/c/Program Files/GRYPHLINK/games/EndField Game/Endfield_Data/StreamingAssets/VFS"
BASE_DIR="/mnt/d/endfielddumps"
OUTPUT_DIR="$BASE_DIR/v$VERSION"
TOOL="$HOME/FkArkEnd/Beyond.VFS/bin/Release/net10.0/ResConv.dll"
RESCONV="$HOME/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll"

echo "=== Arknights Endfield Extraction v$VERSION ==="
echo "Source: $VFS_PATH"
echo "Output: $OUTPUT_DIR"
echo ""

# Check if version folder exists
if [ -d "$OUTPUT_DIR" ]; then
    echo "Warning: $OUTPUT_DIR already exists!"
    read -p "Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted."
        exit 1
    fi
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Create version info file
echo "version=$VERSION" > "$OUTPUT_DIR/version.txt"
echo "date=$(date -Iseconds)" >> "$OUTPUT_DIR/version.txt"
echo "game_path=$VFS_PATH" >> "$OUTPUT_DIR/version.txt"

# Step 1: Dump all .blc files
echo "=== Step 1: Dumping .blc manifests ==="
count=0
total=$(find "$VFS_PATH" -name "*.blc" | wc -l)

for blc in "$VFS_PATH"/*/*.blc; do
    count=$((count + 1))
    echo "[$count/$total] Processing $(basename "$blc")"
    dotnet "$TOOL" "$blc" 2>&1 | grep -v "^$"
done

# Step 2: Extract all .chk files
echo ""
echo "=== Step 2: Extracting .chk files ==="
count=0
total=$(find "$VFS_PATH" -name "*.chk" | wc -l)

for chk in "$VFS_PATH"/*/*.chk; do
    count=$((count + 1))
    echo "[$count/$total] Extracting $(basename "$chk")..."
    dotnet "$TOOL" "$chk" "$OUTPUT_DIR" 2>&1 | tail -1
done

# Step 3: Convert TableCfg to JSON
echo ""
echo "=== Step 3: Converting TableCfg to JSON ==="
TABLE_COUNT=0
for f in "$OUTPUT_DIR"/Data/TableCfg/*.bytes 2>/dev/null; do
    if [ -f "$f" ]; then
        dotnet "$RESCONV" "$f" 2>/dev/null &
        TABLE_COUNT=$((TABLE_COUNT + 1))
        if (( TABLE_COUNT % 10 == 0 )); then
            echo "Converted $TABLE_COUNT tables..."
        fi
        if (( $(jobs -r | wc -l) >= 8 )); then
            wait -n
        fi
    fi
done
wait
echo "Converted $TABLE_COUNT tables"

# Step 4: Summary
echo ""
echo "=== Extraction Complete ==="
echo "Version: $VERSION"
echo "Output: $OUTPUT_DIR"
du -sh "$OUTPUT_DIR"
find "$OUTPUT_DIR" -type f | wc -l
echo "files extracted"

# Step 5: Generate comparison if previous version exists
PREV_VERSION=$(ls -1 "$BASE_DIR" | grep "^v" | grep -v "v$VERSION" | sort -V | tail -1)
if [ -n "$PREV_VERSION" ] && [ -d "$BASE_DIR/$PREV_VERSION" ]; then
    echo ""
    echo "=== Comparison with $PREV_VERSION ==="
    echo "Previous: $BASE_DIR/$PREV_VERSION"
    echo "Comparing TableCfg..."
    
    # Compare TableCfg file counts
    PREV_COUNT=$(ls "$BASE_DIR/$PREV_VERSION/Data/TableCfg"/*.bytes 2>/dev/null | wc -l)
    NEW_COUNT=$(ls "$OUTPUT_DIR/Data/TableCfg"/*.bytes 2>/dev/null | wc -l)
    echo "Tables: $PREV_COUNT -> $NEW_COUNT"
    
    # List new tables
    echo ""
    echo "New tables in v$VERSION:"
    diff <(ls "$BASE_DIR/$PREV_VERSION/Data/TableCfg"/*.bytes 2>/dev/null | xargs -n1 basename | sort) \
         <(ls "$OUTPUT_DIR/Data/TableCfg"/*.bytes 2>/dev/null | xargs -n1 basename | sort) \
         2>/dev/null | grep "^>" || echo "None"
fi
