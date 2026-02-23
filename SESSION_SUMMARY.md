# Arknights Endfield Extraction Session Summary
**Date:** February 23, 2026
**Project:** FkArkEnd - Resource Extractor

---

## Session Overview

This session covered the complete extraction and analysis of Arknights Endfield game resources, including VFS extraction, config table conversion, Lua script decryption, and DPS formula analysis.

---

## 1. Environment Setup

### System Info
- OS: Ubuntu 22.04 (WSL)
- Game Location: `/mnt/c/Program Files/GRYPHLINK/games/EndField Game/`
- Output Directory: `/mnt/d/endfielddumps/`

### Install .NET 10 SDK
```bash
wget https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh
chmod +x /tmp/dotnet-install.sh
/tmp/dotnet-install.sh --channel 10.0
export PATH="$HOME/.dotnet:$PATH"

# Add to bashrc for persistence
echo 'export PATH="$HOME/.dotnet:$PATH"' >> ~/.bashrc
```

### Build Project
```bash
cd ~/FkArkEnd
dotnet build FkArkEnd.sln -c Release
```

---

## 2. VFS Extraction

### Game File Structure
```
Game Location:
/mnt/c/Program Files/GRYPHLINK/games/EndField Game/
├── GameAssembly.dll          # 350MB - IL2CPP compiled code
├── Endfield.exe              # Game executable
├── Endfield_Data/
│   ├── StreamingAssets/
│   │   └── VFS/              # All game assets here
│   │       ├── 06223FE2/     # VFS group (hash named)
│   │       │   ├── XXX.blc   # Block manifest
│   │       │   └── YYY.chk   # Chunk files (~1GB each)
│   │       └── ... (24 groups total)
│   └── il2cpp_data/
│       └── Metadata/
│           └── global-metadata.dat  # ENCRYPTED (contains "T_T T_T")
└── AntiCheatExpert/          # Anti-cheat protection
```

### Extraction Scripts

**extract_all.sh** - Simple extraction:
```bash
cd ~/FkArkEnd
./extract_all.sh
# Output: /mnt/d/endfielddumps/Data/
```

**extract_version.sh** - Versioned extraction:
```bash
cd ~/FkArkEnd
./extract_version.sh 1.0.1
# Output: /mnt/d/endfielddumps/v1.0.1/Data/
```

### Check Extraction Status
```bash
ps aux | grep extract_all.sh          # Check if running
du -sh /mnt/d/endfielddumps/          # Check size
tail -f ~/FkArkEnd/extraction.log     # Monitor progress
```

### Extraction Results
| Metric | Value |
|--------|-------|
| Total Size | ~17 GB |
| Total Files | 100,000+ |
| VFS Groups | 24 |
| Chunk Files | 385 |

---

## 3. Output Directory Structure

```
/mnt/d/endfielddumps/Data/
├── Audio/              # 2.6 GB - Wwise audio (.pck)
├── Bundles/            # 11 GB - Unity AssetBundles (.ab)
│   └── Windows/main/   # Models, textures, animations
├── DynamicStreaming/   # 106 MB - Streaming assets
├── ExtendData/         # 276 KB - Extended data
├── LuaScripts/         # 17 MB - Lua scripts
│   ├── Common/         # Shared utilities
│   ├── Const/          # Constants
│   ├── InitFile/       # Init files
│   ├── LuaSystem/      # System scripts
│   ├── Phase/          # Game phases
│   ├── UI/             # UI scripts
│   └── *.lua / *.dec.lua
├── TableCfg/           # 292 MB - Game config tables
│   └── *.bytes / *.json
└── Video/              # 3.2 GB - Video files
```

---

## 4. TableCfg Conversion

### Convert Tables to JSON
```bash
# Single table
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll \
    /mnt/d/endfielddumps/Data/TableCfg/CharacterTable.bytes

# All tables (576 total)
for f in /mnt/d/endfielddumps/Data/TableCfg/*.bytes; do
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll "$f"
done
```

### Key Tables
| Table | Contents |
|-------|----------|
| `CharacterTable.json` | Character stats, IDs (25 characters) |
| `CharLevelUpTable.json` | Level progression |
| `CharGrowthTable.json` | Stat growth curves |
| `BattleConst.json` | Core combat formulas |
| `AttributeMetaTable.json` | Attribute definitions |
| `SkillPatchTable.json` | Skill damage multipliers |
| `ItemTable.json` | Item definitions |
| `EnemyTable.json` | Enemy stats |
| `DungeonTable.json` | Dungeon info |
| `I18nTextTable_*.json` | Localization (EN, JP, KR, etc.) |

### Characters Found
```
chr_0002_endminm   - Endmin (M)
chr_0003_endminf   - Endmin (F)
chr_0004_pelica    - Pelica
chr_0005_chen      - Chen
chr_0006_wolfgd    - Wolfgd
chr_0007_ikut      - Ikut
chr_0009_azrila    - Azrila
chr_0011_seraph    - Seraph
chr_0012_avywen    - Avywen
chr_0013_aglina    - Aglina
chr_0014_aurora    - Aurora
chr_0015_lifeng    - Lifeng
chr_0016_laevat    - Laevat
chr_0017_yvonne    - Yvonne
chr_0018_dapan     - Dapan
chr_0019_karin     - Karin
chr_0020_meurs     - Meurs
chr_0021_whiten    - Whiten
chr_0022_bounda    - Bounda
chr_0023_antal     - Antal
chr_0024_deepfin   - Deepfin
chr_0025_ardelia   - Ardelia
chr_0026_lastrite  - Lastrite
chr_0029_pograni   - Pograni
```

---

## 5. Lua Script Decryption

### Decrypt All Lua Scripts
```bash
# Decrypt all (1092 scripts)
find /mnt/d/endfielddumps/Data/LuaScripts -name "*.lua" ! -name "*.dec.lua" -exec \
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll {} \;

# Output: Creates .dec.lua files
```

### Important Decrypted Files
- `Common/Utils/AttributeUtils.dec.lua` - Attribute calculations
- `Common/Utils/CharInfoUtils.dec.lua` - Character utilities
- `Const/Const.dec.lua` - Game constants
- `Const/UIConst.dec.lua` - UI constants

---

## 6. DPS Calculations & Game Mechanics

### Where Game Logic Is Stored
| Location | Contents | Format |
|----------|----------|--------|
| `TableCfg/BattleConst.json` | Core combat formulas | JSON |
| `TableCfg/AttributeMetaTable.json` | Attribute definitions | JSON |
| `TableCfg/SkillPatchTable.json` | Skill damage multipliers | JSON |
| `LuaScripts/*.dec.lua` | Stat calculations | Lua |
| `GameAssembly.dll` | Core combat engine | IL2CPP (encrypted) |

### Core Combat Constants (BattleConst.json)
```json
{
  "atkRateOfMain": 0.005,           // Main attr → ATK (0.5%)
  "atkRateOfSub": 0.002,            // Sub attr → ATK (0.2%)
  "efficiencyOfSTR": 5.0,           // STR efficiency
  "efficiencyOfDEF": 0.01,          // DEF efficiency
  "efficiencyOfAGI": 0.001,         // AGI efficiency
  "efficiencyOfWISD": 0.001,        // Wisdom efficiency
  "charDmgResistMinValue": 0.1,     // Min damage resist (10%)
  "maxUltimateSp": 100.0,           // Max ultimate SP
  "criticalDamageBase": 0.5         // Base crit damage (50%)
}
```

### Attribute System
| Attribute | Description | Default |
|-----------|-------------|---------|
| `MaxHp` | Max Health | 1 |
| `Atk` | Attack Power | 10 |
| `Def` | Defense | 0 |
| `CriticalRate` | Crit chance | 0% |
| `CriticalDamageIncrease` | Crit damage bonus | 50% |
| `PhysicalDamageTakenScalar` | Physical dmg mult | 1.0 |
| `FireDamageTakenScalar` | Fire dmg mult | 1.0 |
| `PulseDamageTakenScalar` | Pulse dmg mult | 1.0 |
| `CrystDamageTakenScalar` | Cryst dmg mult | 1.0 |
| `MoveSpeedScalar` | Move speed | 1.0 |

### Stat Conversion Formulas
```
ATK from Main Attr = MainAttr × 0.005 (0.5%)
ATK from Sub Attr = SubAttr × 0.002 (0.2%)

STR → MaxHP (5.0x multiplier)
DEF → Damage Reduction (0.01 efficiency)
AGI → Physical Resist (0.001)
WISD → Fire Resist (0.001)
WILL → Heal Received (0.001)
```

### Skill Damage (SkillPatchTable.json)
```json
{
  "chr_0012_avywen_plunging_attack_end": {
    "blackboard": [
      { "key": "atk_scale", "value": 0.8 }  // 80% of ATK
    ]
  }
}
```

### Damage Formula Pattern
```
1. Base ATK = Base_Stat_ATK + (Main_Attr × 0.005) + (Sub_Attr × 0.002)
2. Skill Damage = ATK × atk_scale × Element_Multiplier
3. Crit Damage = Skill_Damage × (1 + CriticalDamageIncrease)
4. Final Damage = Damage × (1 - Target_DEF × 0.01) × Damage_Taken_Scalar
```

---

## 7. IL2CPP Code Extraction (Advanced)

### Problem
- `global-metadata.dat` is encrypted by AntiCheatExpert
- Standard tools (Il2CppDumper, Cpp2IL) fail

### Solution: Memory Dump During Runtime

**Tools Downloaded:**
```bash
~/endfield_tools/
├── Il2CppDumper-net7/     # IL2CPP dumper
├── Cpp2IL                 # Alternative dumper
└── dump_il2cpp.js         # Frida script
```

**Method 1: Process Hacker (Easiest)**
1. Download Process Hacker: https://processhacker.sourceforge.io/
2. Start Endfield on Windows
3. Open Process Hacker as Admin
4. Find Endfield.exe → Properties → Memory
5. Search bytes: `AF 1B B1 FA` (IL2CPP magic)
6. Dump region → save as `metadata.bin`
7. In WSL:
```bash
cd ~/endfield_tools/Il2CppDumper-net7
export PATH="$HOME/.dotnet:$PATH"
dotnet Il2CppDumper.dll \
    "/mnt/c/Program Files/GRYPHLINK/games/EndField Game/GameAssembly.dll" \
    "/mnt/c/path/to/metadata.bin" \
    ~/endfield_tools/il2cpp_output
```

**Method 2: Frida Hook**
```bash
# Install Frida
pip3 install frida-tools

# On Windows, run with game active:
frida -n Endfield.exe -l dump_il2cpp.js
```

### Detection Risk
| Activity | Risk |
|----------|------|
| VFS extraction | ✅ None |
| TableCfg conversion | ✅ None |
| Lua decryption | ✅ None |
| Memory dumping | ⚠️ Possible |

**Recommendation:** The extracted data is ~80% of game logic. IL2CPP dump only needed for exact damage formula code.

---

## 8. Scripts Created

| Script | Location | Purpose |
|--------|----------|---------|
| `extract_all.sh` | `~/FkArkEnd/` | Simple extraction |
| `extract_version.sh` | `~/FkArkEnd/` | Versioned extraction |
| `compare_versions.sh` | `~/FkArkEnd/` | Compare versions |
| `dump_il2cpp_memory.sh` | `~/FkArkEnd/` | Memory dump helper |

---

## 9. Documentation Created

| File | Contents |
|------|----------|
| `README.md` | Complete project documentation (673 lines) |
| `IL2CPP_DUMP_GUIDE.md` | IL2CPP extraction guide |
| `SESSION_SUMMARY.md` | This file |

---

## 10. Quick Reference Commands

```bash
# Check .NET SDK
dotnet --list-sdks

# Check extraction status
ps aux | grep extract_all.sh
du -sh /mnt/d/endfielddumps/
tail -f ~/FkArkEnd/extraction.log

# Convert tables
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll <file.bytes>

# Decrypt Lua
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll <file.lua>

# View character data
cat /mnt/d/endfielddumps/Data/TableCfg/CharacterTable.json | jq .

# Search for strings in GameAssembly
strings "/mnt/c/Program Files/GRYPHLINK/games/EndField Game/GameAssembly.dll" | grep -i "damage"
```

---

## 11. File Locations Summary

| Type | Location |
|------|----------|
| Project | `~/FkArkEnd/` |
| Extraction Output | `/mnt/d/endfielddumps/` |
| Tools | `~/endfield_tools/` |
| Game Files | `/mnt/c/Program Files/GRYPHLINK/games/EndField Game/` |
| Logs | `~/FkArkEnd/extraction.log` |

---

## 12. What We Have vs What's Missing

### ✅ Extracted (Available)
- All VFS assets (17GB)
- 576 config tables (JSON)
- 1092 Lua scripts (decrypted)
- Character stats
- Skill multipliers
- Combat constants
- Attribute definitions
- Localization text

### ❌ Not Extracted (Encrypted)
- IL2CPP compiled code
- Exact damage formula implementation
- Anti-cheat protected metadata

### 📊 Coverage Estimate
- **~80%** of game logic available from extracted data
- **~20%** locked in encrypted IL2CPP (actual damage calculation code)

---

## 13. Tips for Future Use

1. **For game updates:** Use `extract_version.sh` with new version number
2. **Compare versions:** Use `compare_versions.sh` to see what changed
3. **DPS calculators:** Use BattleConst + SkillPatchTable + CharacterTable
4. **Asset extraction:** Use AssetStudio on `.ab` files
5. **More analysis:** Focus on Lua scripts and tables - they contain most logic

---

*End of Session Summary*
