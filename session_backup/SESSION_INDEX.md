# Session Backup Index

This directory contains backups for referencing this session.

## Files Created This Session

### Documentation
| File | Description |
|------|-------------|
| `README.md` | Complete project documentation (673 lines) |
| `SESSION_SUMMARY.md` | Full session summary with all commands |
| `IL2CPP_DUMP_GUIDE.md` | Guide for IL2CPP memory extraction |
| `DirList.md` | Directory listing (early session) |

### Scripts
| File | Description |
|------|-------------|
| `extract_all.sh` | Simple VFS extraction script |
| `extract_version.sh` | Versioned extraction script |
| `compare_versions.sh` | Compare two extracted versions |
| `dump_il2cpp_memory.sh` | IL2CPP memory dump helper |

## Session Backup Contents

```
session_backup/
├── opencode_sessions/     # Raw opencode session data
│   ├── 473420bc.../       # Largest session
│   └── ...
└── SESSION_INDEX.md       # This file
```

## Quick Reference

### Main Documentation
```bash
cat ~/FkArkEnd/README.md
cat ~/FkArkEnd/SESSION_SUMMARY.md
```

### Check Extraction
```bash
du -sh /mnt/d/endfielddumps/
ls /mnt/d/endfielddumps/Data/TableCfg/*.json | wc -l
find /mnt/d/endfielddumps/Data/LuaScripts -name "*.dec.lua" | wc -l
```

### Key Data Files
```bash
# Character stats
/mnt/d/endfielddumps/Data/TableCfg/CharacterTable.json

# Combat formulas
/mnt/d/endfielddumps/Data/TableCfg/BattleConst.json

# Skill multipliers
/mnt/d/endfielddumps/Data/TableCfg/SkillPatchTable.json

# Attribute definitions
/mnt/d/endfielddumps/Data/TableCfg/AttributeMetaTable.json

# Decrypted Lua scripts
/mnt/d/endfielddumps/Data/LuaScripts/Common/Utils/AttributeUtils.dec.lua
```

## How to Resume Work

1. **For extraction:** Run scripts in `~/FkArkEnd/`
2. **For analysis:** Check JSON files in `/mnt/d/endfielddumps/Data/TableCfg/`
3. **For formulas:** See `SESSION_SUMMARY.md` section 6
4. **For IL2CPP:** See `IL2CPP_DUMP_GUIDE.md`

## Session Date
February 23, 2026
