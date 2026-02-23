# FkArkEnd - Arknights Endfield Resource Extractor

My ArchiveTools of Arknights: Endfield GameVersion 1.0

## Requirements

- .NET 10 SDK

### Installing .NET 10 SDK

```bash
# Download and run the install script
wget https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh
chmod +x /tmp/dotnet-install.sh
/tmp/dotnet-install.sh --channel 10.0

# Add to PATH (add to ~/.bashrc for persistence)
export PATH="$HOME/.dotnet:$PATH"
```

## Building

```bash
dotnet build FkArkEnd.sln -c Release
```

## Tools

### 1. Beyond.VFS - Virtual File System Extractor

Extracts game assets from Endfield's custom VFS format.

**Usage:**

```bash
# With output directory (recommended)
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll <file> [outputDir]

# Examples:
# Step 1: Dump .blc file to generate manifest (JSON)
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll /path/to/XXX.blc

# Step 2: Extract .chk file to get actual assets
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll /path/to/YYYY.chk D:/endfielddumps
```

**File Types:**
- `.blc` - Block manifest file (metadata about chunks)
- `.chk` - Chunk file (actual encrypted/decrypted game data)

**Output:**
- `.blc` → generates a JSON manifest with file information
- `.chk` → extracts Unity AssetBundles (`.ab` files)

### 2. ResConv - Resource Converter

**Only tested on a few files. Bugs may exist and will not be fixed.**

**Usage:**

```bash
dotnet ResConv/bin/Release/net10.0/ResConv.dll <file>
```

**Supported File Types:**
| Extension | Description |
|-----------|-------------|
| `.pck` | Wwise audio pack files |
| `.bytes` | TableCfg serialized data (SparkBuffer) |
| `.lua` | Encrypted Lua scripts |
| `.hgmmap` | Manifest files |
| `.bin` | StringPathHash binary files |

## Extraction Results

After full extraction, the output directory contains:

```
D:/endfielddumps/
├── Data/
│   ├── Audio/              # Audio files (.pck)
│   ├── Bundles/            # Unity AssetBundles (.ab)
│   │   └── Windows/main/   # Main game assets
│   ├── DynamicStreaming/   # Streaming assets
│   ├── ExtendData/         # Extended game data
│   ├── LuaScripts/         # Lua scripts (some encrypted)
│   ├── TableCfg/           # Game config tables (.bytes)
│   └── Video/              # Video files
```

### Data Types Found

#### TableCfg (Game Configuration Data)

These `.bytes` files contain game stats and configuration. Use ResConv to convert to JSON.

**Character Data:**
| File | Contents |
|------|----------|
| `CharacterTable.bytes` | Character definitions, stats, IDs |
| `CharProfessionTable.bytes` | Character classes/professions |
| `CharLevelUpTable.bytes` | Level up requirements and stats |
| `CharGrowthTable.bytes` | Character growth curves |
| `CharBreakNodeTable.bytes` | Breakthrough/limit break nodes |
| `CharBreakStageTable.bytes` | Breakthrough stages |
| `CharBreakTable.bytes` | Breakthrough data |
| `CharacterPotentialTable.bytes` | Character potentials |
| `CharPresetTable.bytes` | Character presets |
| `CharTeamTable.bytes` | Team configurations |
| `CharBattleTagTable.bytes` | Battle tags |
| `CharGachaConst.bytes` | Gacha constants |
| `CharId2DungeonIdTable.bytes` | Character to dungeon mapping |

**Skills & Combat:**
| File | Contents |
|------|----------|
| `CharSkillTable.bytes` | Character skills |
| `CharWpnSkillRecommendTable.bytes` | Weapon skill recommendations |
| `CharWpnRecommendTable.bytes` | Weapon recommendations |

**Items & Equipment:**
| File | Contents |
|------|----------|
| `ItemTable.bytes` | Item definitions |
| `EquipTable.bytes` | Equipment data |
| `WeaponTable.bytes` | Weapon data |

**Progression:**
| File | Contents |
|------|----------|
| `AdventureLevelTable.bytes` | Adventure level data |
| `AdventureWorldLevelTable.bytes` | World level data |
| `BattlePassLevelTable.bytes` | Battle pass levels |
| `AchievementTable.bytes` | Achievements |

**Activity & Events:**
| File | Contents |
|------|----------|
| `ActivityCharTrial.bytes` | Character trial activities |
| `ActivityBannerTable.bytes` | Event banners |

#### LuaScripts (Game Logic)

Contains game logic scripts. Some may be encrypted.

```
LuaScripts/
├── Common/      # Shared utilities
├── Const/       # Constants
├── InitFile/    # Initialization files
├── LuaSystem/   # System scripts
├── Phase/       # Game phase logic
├── UI/          # UI scripts
├── Init.lua     # Main init script
└── PostInit.lua # Post-initialization
```

#### Bundles (Unity Assets)

The `.ab` files contain:
- 3D Models (characters, environments, items)
- Textures (character portraits, UI, environments)
- Animations
- Shaders
- Prefabs

Use [AssetStudio](https://github.com/Perfare/AssetStudio) or [UABE](https://github.com/SeriousCache/UABE) to extract.

### Converting TableCfg to JSON

```bash
# Convert a single table
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll /mnt/d/endfielddumps/Data/TableCfg/CharacterTable.bytes

# Convert all tables
for f in /mnt/d/endfielddumps/Data/TableCfg/*.bytes; do
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll "$f"
done
```

## Extracting Arknights Endfield Assets

### Game File Location

Default Windows path:
```
C:\Program Files\GRYPHLINK\games\EndField Game\Endfield_Data\StreamingAssets\VFS\
```

On Linux with WINE/proton:
```
/mnt/c/Program Files/GRYPHLINK/games/EndField Game/Endfield_Data/StreamingAssets/VFS/
```

### Full Extraction Script

Use the provided script:

```bash
./extract_all.sh
```

Or manually:

```bash
export PATH="$HOME/.dotnet:$PATH"
VFS_PATH="/mnt/c/Program Files/GRYPHLINK/games/EndField Game/Endfield_Data/StreamingAssets/VFS"
OUTPUT_DIR="/mnt/d/endfielddumps"

# Dump all .blc manifests
find "$VFS_PATH" -name "*.blc" -exec dotnet ~/FkArkEnd/Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll {} \;

# Extract all .chk files
find "$VFS_PATH" -name "*.chk" -exec dotnet ~/FkArkEnd/Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll {} "$OUTPUT_DIR" \;
```

## Quick Start (Step-by-Step)

### Prerequisites

1. Install .NET 10 SDK (see Requirements section)
2. Build the project: `dotnet build FkArkEnd.sln -c Release`
3. Ensure game is installed at default location or update paths in scripts

### Running Extraction Scripts

All scripts must be run from the FkArkEnd directory:

```bash
cd ~/FkArkEnd
```

**Script 1: `extract_all.sh` - Simple extraction**

Extracts all game assets to a single folder.

```bash
# Run from FkArkEnd directory
./extract_all.sh

# Output: D:/endfielddumps/Data/
# Monitors: extraction.log in FkArkEnd directory
```

**Script 2: `extract_version.sh` - Versioned extraction**

Extracts to a versioned folder for tracking game updates.

```bash
# Run from FkArkEnd directory with version number
./extract_version.sh 1.0.1

# Output: D:/endfielddumps/v1.0.1/Data/
# Creates: version.txt with extraction metadata
```

**Script 3: `compare_versions.sh` - Compare versions**

Shows differences between two extracted versions.

```bash
# Run from FkArkEnd directory
./compare_versions.sh v1.0 v1.0.1

# Output: Lists new/removed tables, size changes, content differences
```

### Script Execution Order

1. First time extraction:
   ```bash
   cd ~/FkArkEnd
   ./extract_version.sh 1.0
   ```

2. After game update:
   ```bash
   cd ~/FkArkEnd
   ./extract_version.sh 1.0.1
   ./compare_versions.sh v1.0 v1.0.1
   ```

### Checking Extraction Status

```bash
# Check if extraction is running
ps aux | grep extract_all.sh

# Check extraction size
du -sh /mnt/d/endfielddumps/

# Monitor live progress
tail -f ~/FkArkEnd/extraction.log
```

### Converting Tables to JSON

After extraction, convert `.bytes` tables to JSON:

```bash
# Convert single table
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll /mnt/d/endfielddumps/Data/TableCfg/CharacterTable.bytes

# Convert all tables (run after extraction completes)
for f in /mnt/d/endfielddumps/Data/TableCfg/*.bytes; do
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll "$f"
done
```

### Default Paths (can be modified in scripts)

| Path | Description |
|------|-------------|
| Game VFS: | `/mnt/c/Program Files/GRYPHLINK/games/EndField Game/Endfield_Data/StreamingAssets/VFS/` |
| Output: | `/mnt/d/endfielddumps/` |
| Tool: | `~/FkArkEnd/Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll` |

## File Structure

```
FkArkEnd/
├── Beyond.VFS/           # VFS extraction tool
│   ├── DumpRes.cs        # Main extraction logic
│   ├── VFSFileReadStream.cs  # Decryption and file writing
│   ├── VirtualFileSystem.cs  # ChaCha20 key management
│   └── VFBlockMainInfo.cs    # Data structures
├── Beyond.Security/      # Encryption/decryption utilities
├── Beyond.SparkBuffer/   # SparkBuffer deserialization
├── Beyond.ManifestBinary/# Manifest binary parsing
├── ResConv/              # Resource conversion tool
├── extract_all.sh        # Simple full extraction
├── extract_version.sh    # Versioned extraction
├── compare_versions.sh   # Compare two versions
├── extraction.log        # Log file (created during extraction)
└── README.md             # This file
```

## Technical Details

### VFS Encryption

The game uses ChaCha20 encryption for encrypted chunks:
- Key: Stored in `VirtualFileSystem.cs`
- IV: Constructed from protocol version + file-specific seed

### VFS Structure

```
VFS/
├── XXXXXXXX/             # Named by hash
│   ├── XXXXXXXX.blc      # Block manifest
│   ├── YYYYYYYY.chk      # Chunk data files
│   └── XXXXXXXX.json     # Generated manifest (after dump)
```

### JSON Manifest Format

```json
{
  "Version": 3,
  "GroupCfgName": "Bundle",
  "GroupCfgHashName": "7064D8E2",
  "GroupFileInfoNum": 202163,
  "GroupChunksLength": 26209791066,
  "BlockType": 11,
  "AllChunks": [
    {
      "Md5Name": "...",
      "ContentMD5": "...",
      "Length": 1258269787,
      "BlockType": 11,
      "Files": [
        {
          "FileName": "Data/Bundles/Windows/main/xxx.ab",
          "FileNameHash": "...",
          "Offset": 0,
          "Len": 1626,
          "BUseEncrypt": false,
          "IvSeed": 0
        }
      ]
    }
  ]
}
```

## Handling Game Updates

When the game updates, extract to a versioned folder to keep old data:

### Option 1: Use versioned extraction script

```bash
# Extract with version number
./extract_version.sh 1.0.1

# Creates: D:/endfielddumps/v1.0.1/
```

### Option 2: Manual versioned extraction

```bash
# Create versioned folder
mkdir -p /mnt/d/endfielddumps/v1.0.1

# Extract with output directory
find "$VFS_PATH" -name "*.chk" -exec dotnet ~/FkArkEnd/Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll {} /mnt/d/endfielddumps/v1.0.1 \;
```

### Comparing Versions

```bash
# Compare two extracted versions
./compare_versions.sh v1.0 v1.0.1

# Shows:
# - Size differences
# - New/removed tables
# - Content changes in key tables
```

### Folder Structure for Versions

```
D:/endfielddumps/
├── v1.0/           # Initial release
│   ├── Data/
│   └── version.txt
├── v1.0.1/         # First update
│   ├── Data/
│   └── version.txt
└── v1.1.0/         # Major update
    ├── Data/
    └── version.txt
```

## DPS Calculations & Game Mechanics

This section documents where to find game logic for damage calculations, stat scaling, and combat mechanics.

### Where Game Logic Is Stored

| Location | Contents | Format |
|----------|----------|--------|
| `TableCfg/BattleConst.json` | Core combat formulas & constants | JSON |
| `TableCfg/AttributeMetaTable.json` | Attribute definitions & defaults | JSON |
| `TableCfg/SkillPatchTable.json` | Skill damage multipliers | JSON |
| `LuaScripts/` | Stat calculation logic | Lua (encrypted) |
| `GameAssembly.dll` | Core combat engine | IL2CPP (compiled C#) |

### Core Combat Constants (BattleConst.json)

Located at: `Data/TableCfg/BattleConst.json`

```json
{
  "atkRateOfMain": 0.005,           // Main attribute → ATK scaling (0.5%)
  "atkRateOfSub": 0.002,            // Sub attribute → ATK scaling (0.2%)
  "efficiencyOfSTR": 5.0,           // STR stat efficiency multiplier
  "efficiencyOfDEF": 0.01,          // DEF damage reduction efficiency
  "efficiencyOfAGI": 0.001,         // AGI efficiency
  "efficiencyOfWISD": 0.001,        // Wisdom efficiency
  "efficiencyOfWILL": 0.001,        // Will efficiency  
  "charDmgResistMinValue": 0.1,     // Minimum damage resistance (10%)
  "maxUltimateSp": 100.0,           // Maximum ultimate SP
  "enemyOHKCoefficient": 22924.36,  // One-hit kill coefficient for enemies
  "healerEfficiencyOfWILL": 0.0,    // Healer WILL scaling
  "recoverEfficiencyOfWILL": 0.001, // Recovery WILL scaling
  "poiseBreakDamageLevelModifier": 1.0
}
```

### Attribute System (AttributeMetaTable.json)

Defines all character attributes with their properties:

| Attribute | Description | Default |
|-----------|-------------|---------|
| `MaxHp` | Maximum Health Points | 1 |
| `Atk` | Attack Power | 10 |
| `Def` | Defense | 0 |
| `CriticalRate` | Critical hit chance | 0.0 (0%) |
| `CriticalDamageIncrease` | Critical damage bonus | 0.5 (50%) |
| `PhysicalDamageTakenScalar` | Physical damage multiplier | 1.0 |
| `FireDamageTakenScalar` | Fire damage multiplier | 1.0 |
| `PulseDamageTakenScalar` | Pulse damage multiplier | 1.0 |
| `CrystDamageTakenScalar` | Cryst damage multiplier | 1.0 |
| `NaturalDamageTakenScalar` | Natural damage multiplier | 1.0 |
| `EtherDamageTakenScalar` | Ether damage multiplier | 1.0 |
| `MoveSpeedScalar` | Movement speed | 1.0 (min: 0.1, max: 3.0) |
| `NormalAttackRange` | Attack range | 1.0 |
| `Weight` | Unit weight (for physics) | 1.0 |
| `Hatred` | Aggro/threat value | 0.0 |

### Skill Damage Scaling (SkillPatchTable.json)

Skills use `atk_scale` multiplier for damage calculation:

```json
{
  "chr_0012_avywen_plunging_attack_end": {
    "blackboard": [
      { "key": "atk_scale", "value": 0.8 },  // 80% of ATK as damage
      { "key": "atb", "value": 0.0 }
    ],
    "coolDown": 0.0,
    "costType": "UltimateSp",
    "costValue": 0.0,
    "iconBgType": "Physical",
    "level": 1,
    "maxChargeTime": 1
  }
}
```

**Damage Formula Pattern:**
```
Base Damage = ATK × atk_scale × Skill_Multipliers
```

### Lua Scripts for Stat Calculations

Lua scripts contain attribute conversion logic. These are encrypted and need decryption.

**Key files:**
- `LuaScripts/Common/Utils/AttributeUtils.lua` - Attribute display & calculations
- `LuaScripts/Common/Utils/CharInfoUtils.lua` - Character info utilities
- `LuaScripts/Common/Const/` - Game constants

**Decrypt all Lua scripts:**
```bash
# Decrypt a single Lua file (outputs to .dec.lua)
dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll /mnt/d/endfielddumps/Data/LuaScripts/Common/Utils/AttributeUtils.lua

# Decrypt all Lua scripts
find /mnt/d/endfielddumps/Data/LuaScripts/ -name "*.lua" ! -name "*.dec.lua" -exec \
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll {} \;
```

**AttributeUtils.lua reveals:**

From the decrypted `AttributeUtils.dec.lua`:

```lua
-- STR contributes to MaxHP
local hpByStr = attributes:GetHpBaseAddFromStrAttribute()

-- AGI contributes to Physical Resistance  
local resistanceFromAgi = attributes:GetValue(GEnums.AttributeType.PhysicalDmgResistScalar)

-- WISD contributes to Fire Resistance
local resistanceFromWisd = attributes:GetValue(GEnums.AttributeType.FireDmgResistScalar)

-- WILL contributes to Healing Received
local healTakenScalarFromWill = attributes:GetHealTakenScalarFromWill()

-- Main/Sub attributes affect ATK
local mainAtkScalar = attributes:GetAtkFinalScalarFromMainAttribute()
local subAtkScalar = attributes:GetAtkFinalScalarFromSubAttribute()
```

### Stat Conversion Formulas (from BattleConst)

Based on the constants found:

```
ATK from Main Attribute = MainAttr × atkRateOfMain (0.005 = 0.5%)
ATK from Sub Attribute = SubAttr × atkRateOfSub (0.002 = 0.2%)

STR → MaxHP: Uses efficiencyOfSTR (5.0x multiplier)
DEF → Damage Reduction: Uses efficiencyOfDEF (0.01)
AGI → Physical Resist: Uses efficiencyOfAGI (0.001)
WISD → Fire Resist: Uses efficiencyOfWISD (0.001)
WILL → Heal Received: Uses recoverEfficiencyOfWILL (0.001)
```

### Core Combat Engine (GameAssembly.dll)

**Important:** The actual damage calculation formulas are compiled to IL2CPP in `GameAssembly.dll` (~350MB).

To extract the full combat logic, you need:
1. **Il2CppDumper** - Extracts C# class structures from IL2CPP
2. **Ghidra/IDA** - For reverse engineering the actual damage functions

**Location:** `EndField Game/GameAssembly.dll`

**Key classes likely involved:**
- `DamageCalculator` or similar
- `AttributeSystem`
- `CombatSystem`
- `SkillSystem`

### Damage Types

The game has multiple damage types with separate scalars:

| Damage Type | Resistance Attribute |
|-------------|---------------------|
| Physical | `PhysicalDamageTakenScalar` / `PhysicalDmgResistScalar` |
| Fire | `FireDamageTakenScalar` / `FireDmgResistScalar` |
| Pulse | `PulseDamageTakenScalar` |
| Cryst | `CrystDamageTakenScalar` |
| Natural | `NaturalDamageTakenScalar` |
| Ether | `EtherDamageTakenScalar` |

### Example DPS Calculation

Based on extracted data, a rough damage formula:

```
1. Base ATK = Base_Stat_ATK + (Main_Attr × 0.005) + (Sub_Attr × 0.002)

2. Skill Damage = ATK × atk_scale × Element_Multiplier

3. Crit Damage = Skill_Damage × (1 + CriticalDamageIncrease)
   // CriticalDamageIncrease base = 0.5 (50% extra)

4. Final Damage = Damage × (1 - Target_Def × 0.01) × Damage_Taken_Scalar
```

### Key Tables for DPS Analysis

| Table | Purpose |
|-------|---------|
| `BattleConst.json` | Core formula constants |
| `AttributeMetaTable.json` | Attribute definitions |
| `CharacterTable.json` | Character base stats by level |
| `CharGrowthTable.json` | Stat growth curves |
| `SkillPatchTable.json` | Skill multipliers (atk_scale) |
| `CharSkillTable.json` | Character skill mappings |
| `EnemyTable.json` | Enemy stats for damage testing |
| `AttributeShowConfigTable.json` | How attributes are displayed |

### Useful Tools for Further Analysis

1. **Il2CppDumper** - Extract C# structures from GameAssembly.dll
   - https://github.com/Perfare/Il2CppDumper
   - **Note:** Endfield's IL2CPP metadata is encrypted (AntiCheatExpert protection)
   - `global-metadata.dat` contains only placeholder text "T_T T_T"

2. **Cpp2IL** - Alternative IL2CPP dumper
   - https://github.com/SamboyCoding/Cpp2IL
   - **Note:** Also fails due to encrypted metadata

3. **AssetStudio** - View Unity assets (models, textures)
   - https://github.com/Perfare/AssetStudio

4. **UABE** - Edit Unity asset bundles
   - https://github.com/SeriousCache/UABE

5. **Ghidra** - Reverse engineer GameAssembly.dll
   - https://ghidra-sre.org/
   - Requires advanced reverse engineering skills

### Limitations

The game uses **AntiCheatExpert (ACE)** protection which:
- Encrypts `global-metadata.dat` (replaced with placeholder)
- Prevents standard IL2CPP dumping tools from working
- Requires memory dumping during runtime for full code extraction

### Extracting IL2CPP Code (Advanced)

To get the actual damage formulas from compiled C#, you need to dump decrypted metadata from memory:

**Prerequisites:**
```bash
# Install Frida for memory hooking
pip3 install frida-tools
```

**Method 1: Run the memory dump script**
```bash
# Start Endfield game first, then:
cd ~/FkArkEnd
./dump_il2cpp_memory.sh

# This will:
# 1. Detect running game process
# 2. Hook into memory
# 3. Find decrypted IL2CPP metadata
# 4. Dump to /tmp/endfield_metadata_*.bin
```

**Method 2: Manual memory dump (Windows)**
1. Start Endfield on Windows
2. Open Process Hacker or Cheat Engine
3. Find GameAssembly.dll in memory
4. Search for byte pattern: `AF 1B B1 FA` (IL2CPP metadata magic)
5. Dump entire metadata region (~1-10MB)

**After dumping metadata:**
```bash
cd ~/endfield_tools/Il2CppDumper-net7
export PATH="$HOME/.dotnet:$PATH"

dotnet Il2CppDumper.dll \
    "/mnt/c/Program Files/GRYPHLINK/games/EndField Game/GameAssembly.dll" \
    "/tmp/endfield_metadata_dump.bin" \
    ~/endfield_tools/il2cpp_output

# Output includes:
# - dump.cs (C# class definitions)
# - dump.json (method addresses)
# - script.json (for Ghidra/IDA)
```

**What you'll find in IL2CPP dump:**
- `DamageCalculator` class
- `AttributeSystem` methods
- `SkillSystem` damage formulas
- Actual damage calculation code

**Warning:** This method requires:
- Game running during dump
- May trigger anti-cheat detection
- For educational/research purposes only

**What works:**
- ✅ VFS extraction (assets, configs, tables)
- ✅ TableCfg to JSON conversion (576 tables)
- ✅ Lua script decryption (1092 scripts)
- ✅ Character stats, skill data, item data extraction

**What doesn't work:**
- ❌ IL2CPP code extraction (encrypted metadata)
- ❌ Full damage formula extraction from C# code
- ❌ Direct class/method inspection

### Decrypt All Lua Scripts

After extraction, decrypt all Lua scripts for game logic:

```bash
# Decrypt all Lua files (run from extraction directory)
find /mnt/d/endfielddumps/Data/LuaScripts -name "*.lua" ! -name "*.dec.lua" -exec \
    dotnet ~/FkArkEnd/ResConv/bin/Release/net10.0/ResConv.dll {} \;

# Output: Creates .dec.lua files with decrypted content
```

**Key decrypted Lua files:**
- `LuaScripts/Common/Utils/AttributeUtils.dec.lua` - Attribute calculations
- `LuaScripts/Common/Utils/CharInfoUtils.dec.lua` - Character info utilities
- `LuaScripts/Common/Const/*.dec.lua` - Game constants
- `LuaScripts/UI/` - UI logic and display formulas

## Troubleshooting

### "dump blc first" error

Run the .blc dump before extracting .chk files:
```bash
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll XXX.blc
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll YYY.chk
```

### .NET SDK not found

Make sure .NET 10 is in your PATH:
```bash
export PATH="$HOME/.dotnet:$PATH"
dotnet --list-sdks  # Should show 10.0.xxx
```

### Files extracted to wrong location

Use the output directory parameter:
```bash
dotnet Beyond.VFS/bin/Release/net10.0/Beyond.VFS.dll file.chk /mnt/d/endfielddumps
```

# FOR LEARNING PURPOSES ONLY
# endfieldcontentgen
