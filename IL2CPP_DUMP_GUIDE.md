# IL2CPP Memory Dump Instructions for WSL

## Problem
WSL (Linux) cannot directly hook Windows processes. The game runs on Windows, not in WSL.

## Solutions

### Solution 1: Run Everything on Windows (Recommended)

1. Download Il2CppDumper for Windows:
   - https://github.com/Perfare/Il2CppDumper/releases/download/v6.7.46/Il2CppDumper-win-v6.7.46.zip
   - Extract to: `C:\Tools\Il2CppDumper\`

2. Install Frida on Windows:
   ```powershell
   pip install frida-tools
   ```

3. Start Endfield game

4. Run dump script (on Windows):
   ```powershell
   cd C:\Tools\Il2CppDumper
   frida -n Endfield.exe -l dump_il2cpp.js
   ```

5. After dump, run Il2CppDumper:
   ```powershell
   Il2CppDumper.exe "C:\Program Files\GRYPHLINK\games\EndField Game\GameAssembly.dll" "C:\temp\metadata_dump.bin" output
   ```

### Solution 2: Frida Server (Advanced)

1. Download frida-server for Windows:
   - https://github.com/frida/frida/releases
   - Get: frida-server-17.x.x-windows-x86_64.exe

2. Run frida-server on Windows (as Admin):
   ```powershell
   frida-server.exe
   ```

3. From WSL, connect to Windows Frida:
   ```bash
   # Get Windows IP (from WSL)
   export FRIDA_HOST=$(cat /etc/resolv.conf | grep nameserver | awk '{print $2}')
   
   # List Windows processes
   frida-ps -H $FRIDA_HOST:27042
   
   # Attach to game
   frida -H $FRIDA_HOST:27042 -n Endfield.exe -l dump_il2cpp.js
   ```

### Solution 3: Manual Memory Dump (Easiest)

1. Start Endfield on Windows

2. Download Cheat Engine or Process Hacker:
   - Process Hacker: https://processhacker.sourceforge.io/
   - Cheat Engine: https://www.cheatengine.org/

3. In Process Hacker:
   - Find Endfield.exe process
   - Right-click → Properties → Memory
   - Search for byte pattern: `AF 1B B1 FA`
   - This is IL2CPP metadata magic number
   - Dump that memory region to file

4. Copy dump to WSL:
   ```bash
   cp /mnt/c/Users/YOUR_NAME/Downloads/metadata_dump.bin ~/endfield_tools/
   ```

5. Run Il2CppDumper in WSL:
   ```bash
   cd ~/endfield_tools/Il2CppDumper-net7
   export PATH="$HOME/.dotnet:$PATH"
   dotnet Il2CppDumper.dll \
       "/mnt/c/Program Files/GRYPHLINK/games/EndField Game/GameAssembly.dll" \
       ~/endfield_tools/metadata_dump.bin \
       ~/endfield_tools/il2cpp_output
   ```

## Output Files

After successful dump, you'll get:
- `dump.cs` - C# class definitions (includes DamageCalculator, etc.)
- `dump.json` - Method addresses
- `script.json` - For Ghidra/IDA analysis
- `il2cpp.h` - C++ header file

## Quick Start (Easiest Method)

Just run the game on Windows and use Process Hacker to dump memory:

1. Download Process Hacker: https://processhacker.sourceforge.io/
2. Start Endfield
3. Open Process Hacker as Admin
4. Find Endfield.exe → Right-click → Properties → Memory
5. Search: `AF 1B B1 FA`
6. Dump found region to `metadata.bin`
7. Copy to `/mnt/c/temp/metadata.bin`
8. Run in WSL:
   ```bash
   cd ~/endfield_tools/Il2CppDumper-net7
   export PATH="$HOME/.dotnet:$PATH"
   dotnet Il2CppDumper.dll \
       "/mnt/c/Program Files/GRYPHLINK/games/EndField Game/GameAssembly.dll" \
       "/mnt/c/temp/metadata.bin" \
       ~/endfield_tools/il2cpp_output
   ```

This gives you all the game's C# code including damage formulas.
