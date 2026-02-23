#!/bin/bash

# Arknights Endfield IL2CPP Memory Dumper
# Dumps decrypted IL2CPP metadata from running game process
# 
# Requirements:
# 1. Game must be running
# 2. Frida installed (pip install frida-tools)
# 3. Run on same machine as game (or use frida-server for remote)

echo "=== Arknights Endfield IL2CPP Memory Dumper ==="
echo ""

# Check if game is running
echo "Checking for running game process..."
if pgrep -f "Endfield.exe" > /dev/null; then
    echo "✓ Game found running"
    PID=$(pgrep -f "Endfield.exe")
    echo "  PID: $PID"
else
    echo "✗ Game not running. Please start Endfield first."
    echo ""
    echo "After starting the game, run this script again."
    exit 1
fi

echo ""
echo "=== Method 1: Using Il2CppDumper with Memory Dump ==="
echo ""
echo "Steps:"
echo "1. The game decrypts metadata in memory at runtime"
echo "2. We need to dump the decrypted global-metadata.dat from memory"
echo "3. Then use Il2CppDumper normally"
echo ""
echo "To dump memory manually:"
echo "  - On Windows: Use Process Hacker or Cheat Engine"
echo "  - Search for memory region with IL2CPP magic: AF 1B B1 FA"
echo "  - Dump the entire metadata section"
echo ""
echo "=== Method 2: Using Frida Hook ==="
echo ""

# Create Frida script
FRIDA_SCRIPT=$(cat << 'EOF'
// IL2CPP Metadata Dumper for Endfield
// Hook il2cpp_init to dump decrypted metadata

var metadataAddress = null;
var metadataSize = null;

// Find il2cpp_init
var il2cpp_init = Module.findExportByName("GameAssembly.dll", "il2cpp_init");
if (il2cpp_init) {
    console.log("[+] Found il2cpp_init at: " + il2cpp_init);
    
    Interceptor.attach(il2cpp_init, {
        onEnter: function(args) {
            console.log("[+] il2cpp_init called");
        },
        onLeave: function(retval) {
            // Try to find metadata in memory
            var baseAddr = Module.findBaseAddress("GameAssembly.dll");
            console.log("[+] GameAssembly.dll base: " + baseAddr);
            
            // Search for metadata signature
            Memory.scan(baseAddr, Module.findModuleByName("GameAssembly.dll").size, 
                "AF 1B B1 FA", {
                onMatch: function(address, size) {
                    console.log("[+] Potential metadata found at: " + address);
                    metadataAddress = address;
                    
                    // Read metadata header
                    var magic = Memory.readInt(address);
                    var version = Memory.readInt(address.add(4));
                    console.log("[+] Magic: 0x" + magic.toString(16));
                    console.log("[+] Version: " + version);
                    
                    // Dump first 1MB of metadata
                    var dumpSize = 1024 * 1024;
                    var dump = Memory.readByteArray(address, dumpSize);
                    var dumpPath = "/tmp/endfield_metadata_dump.bin";
                    
                    var file = new File(dumpPath, "wb");
                    file.write(dump);
                    file.flush();
                    file.close();
                    
                    console.log("[+] Dumped metadata to: " + dumpPath);
                    console.log("[+] Size: " + dumpSize + " bytes");
                    
                    return 'stop';
                },
                onComplete: function() {
                    if (!metadataAddress) {
                        console.log("[-] Metadata not found in GameAssembly.dll");
                        console.log("[*] Try searching in UnityPlayer.dll or other modules");
                    }
                }
            });
        }
    });
} else {
    console.log("[-] il2cpp_init not found");
}

// Alternative: Hook memory allocation
Interceptor.attach(Module.findExportByName("ucrtbase.dll", "malloc"), {
    onEnter: function(args) {
        this.size = args[0].toInt32();
    },
    onLeave: function(retval) {
        if (this.size > 100000 && this.size < 10000000) {
            // Check if this could be metadata
            try {
                var magic = Memory.readInt(retval);
                if (magic === 0xFAB11BAF) {  // IL2CPP metadata magic
                    console.log("[+] Metadata allocated at: " + retval);
                    console.log("[+] Size: " + this.size);
                }
            } catch(e) {}
        }
    }
});

console.log("[+] IL2CPP hooks installed");
console.log("[*] Waiting for game to initialize...");
console.log("[*] Play the game normally - metadata will be dumped when found");
EOF
)

echo "Frida script created. To use:"
echo ""
echo "  # On Linux with WINE:"
echo "  frida -p $PID -l dump_il2cpp.js"
echo ""
echo "  # Or attach by name:"
echo "  frida -n Endfield.exe -l dump_il2cpp.js"
echo ""
echo "Output will be saved to: /tmp/endfield_metadata_dump.bin"
echo ""
echo "After dumping metadata, run Il2CppDumper:"
echo "  cd ~/endfield_tools/Il2CppDumper-net7"
echo "  dotnet Il2CppDumper.dll \\"
echo "    '/path/to/GameAssembly.dll' \\"
echo "    '/tmp/endfield_metadata_dump.bin' \\"
echo "    ~/endfield_tools/dump_output"

# Save Frida script
cat > ~/endfield_tools/dump_il2cpp.js << 'JSEOF'
// IL2CPP Metadata Dumper for Endfield
console.log("[+] IL2CPP Metadata Dumper loaded");

var il2cpp_init = Module.findExportByName("GameAssembly.dll", "il2cpp_init");
if (il2cpp_init) {
    console.log("[+] Found il2cpp_init at: " + il2cpp_init);
}

// Scan for IL2CPP metadata magic number
var modules = Process.enumerateModules();
modules.forEach(function(module) {
    if (module.name.includes("GameAssembly") || module.name.includes("Unity")) {
        console.log("[*] Scanning " + module.name + " at " + module.base);
        
        Memory.scan(module.base, module.size, "AF 1B B1 FA", {
            onMatch: function(address, size) {
                console.log("[+] IL2CPP metadata found at: " + address);
                
                try {
                    var dump = Memory.readByteArray(address, 1024 * 1024);
                    var path = "/tmp/endfield_metadata_" + Date.now() + ".bin";
                    var file = new File(path, "wb");
                    file.write(dump);
                    file.close();
                    console.log("[+] Dumped to: " + path);
                } catch(e) {
                    console.log("[-] Failed to dump: " + e);
                }
                
                return 'stop';
            },
            onComplete: function() {}
        });
    }
});
JSEOF

echo ""
echo "=== Frida script saved to: ~/endfield_tools/dump_il2cpp.js ==="
