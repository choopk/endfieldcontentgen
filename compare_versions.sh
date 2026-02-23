#!/bin/bash

# Compare two extraction versions
# Usage: ./compare_versions.sh v1.0 v1.1

set -e

BASE_DIR="/mnt/d/endfielddumps"
OLD_VER="$1"
NEW_VER="$2"

if [ -z "$OLD_VER" ] || [ -z "$NEW_VER" ]; then
    echo "Usage: ./compare_versions.sh <old_version> <new_version>"
    echo "Available versions:"
    ls -1 "$BASE_DIR" | grep "^v"
    exit 1
fi

OLD_DIR="$BASE_DIR/$OLD_VER"
NEW_DIR="$BASE_DIR/$NEW_VER"

if [ ! -d "$OLD_DIR" ]; then
    echo "Error: $OLD_DIR not found"
    exit 1
fi

if [ ! -d "$NEW_DIR" ]; then
    echo "Error: $NEW_DIR not found"
    exit 1
fi

echo "=== Comparing $OLD_VER -> $NEW_VER ==="
echo ""

# Size comparison
echo "=== Size ==="
echo "$OLD_VER: $(du -sh "$OLD_DIR" | cut -f1)"
echo "$NEW_VER: $(du -sh "$NEW_DIR" | cut -f1)"
echo ""

# File count
echo "=== File Count ==="
echo "$OLD_VER: $(find "$OLD_DIR" -type f | wc -l) files"
echo "$NEW_VER: $(find "$NEW_DIR" -type f | wc -l) files"
echo ""

# TableCfg comparison
echo "=== TableCfg Changes ==="
OLD_TABLES=$(ls "$OLD_DIR/Data/TableCfg"/*.bytes 2>/dev/null | xargs -n1 basename | sort)
NEW_TABLES=$(ls "$NEW_DIR/Data/TableCfg"/*.bytes 2>/dev/null | xargs -n1 basename | sort)

echo "Removed tables:"
diff <(echo "$OLD_TABLES") <(echo "$NEW_TABLES") 2>/dev/null | grep "^<" | sed 's/^< //' || echo "None"
echo ""

echo "New tables:"
diff <(echo "$OLD_TABLES") <(echo "$NEW_TABLES") 2>/dev/null | grep "^>" | sed 's/^> //' || echo "None"
echo ""

# Check specific tables for content changes
echo "=== Content Changes in Key Tables ==="
KEY_TABLES="CharacterTable ItemTable EnemyTable DungeonTable CharSkillTable"
for table in $KEY_TABLES; do
    OLD_FILE="$OLD_DIR/Data/TableCfg/${table}.json"
    NEW_FILE="$NEW_DIR/Data/TableCfg/${table}.json"
    
    if [ -f "$OLD_FILE" ] && [ -f "$NEW_FILE" ]; then
        if ! diff -q "$OLD_FILE" "$NEW_FILE" > /dev/null 2>&1; then
            echo "CHANGED: $table.json"
        else
            echo "unchanged: $table.json"
        fi
    elif [ -f "$NEW_FILE" ] && [ ! -f "$OLD_FILE" ]; then
        echo "NEW: $table.json"
    fi
done

# Lua scripts comparison
echo ""
echo "=== Lua Scripts ==="
OLD_LUA=$(find "$OLD_DIR/Data/LuaScripts" -name "*.lua" 2>/dev/null | wc -l)
NEW_LUA=$(find "$NEW_DIR/Data/LuaScripts" -name "*.lua" 2>/dev/null | wc -l)
echo "Lua files: $OLD_LUA -> $NEW_LUA"

# Asset bundle comparison
echo ""
echo "=== Asset Bundles ==="
OLD_AB=$(find "$OLD_DIR/Data/Bundles" -name "*.ab" 2>/dev/null | wc -l)
NEW_AB=$(find "$NEW_DIR/Data/Bundles" -name "*.ab" 2>/dev/null | wc -l)
echo "Asset bundles: $OLD_AB -> $NEW_AB"
