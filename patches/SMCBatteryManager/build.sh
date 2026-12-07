#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VSMC_DIR="${VSMC_DIR:-$HOME/VirtualSMC}"
LILU_INC="${LILU_INC:-$HOME/Lilu/Lilu}"
MKSDK="${MKSDK:-$HOME/MacKernelSDK}"
SDK="${SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk}"
STOCK_PLIST="$HOME/Acer-Aspire-7-A715-59G-Hackintosh-EFI/EFI/OC/Kexts/SMCBatteryManager.kext/Contents/Info.plist"
OUT_DIR="$SCRIPT_DIR/build"
OBJ_DIR="$OUT_DIR/obj"
KEXT_OUT="$OUT_DIR/SMCBatteryManager.kext"

if [ ! -d "$SDK" ]; then
    SDK="$(xcrun --show-sdk-path)"
fi

rm -rf "$OBJ_DIR" "$KEXT_OUT"
mkdir -p "$OBJ_DIR" "$KEXT_OUT/Contents/MacOS"

CFLAGS=(
    -arch x86_64
    -mmacosx-version-min=10.7
    -isysroot "$SDK"
    -mkernel
    -fapple-kext
    -std=c++17
    -O2
    -fno-builtin
    -fno-common
    -fno-rtti
    -fno-exceptions
    -fno-stack-protector
    -nostdinc
    -DKERNEL
    -DKERNEL_PRIVATE
    -DDRIVER_PRIVATE
    -DAPPLE
    -DNeXT
    -DPRODUCT_NAME=SMCBatteryManager
    -fvisibility=hidden
    "-I$MKSDK/Headers"
    "-I$SDK/System/Library/Frameworks/Kernel.framework/Headers"
    "-I$SDK/System/Library/Frameworks/Kernel.framework/PrivateHeaders"
    "-I$LILU_INC"
    "-I$VSMC_DIR"
    "-I$VSMC_DIR/VirtualSMCSDK"
    "-I$VSMC_DIR/Sensors/SMCBatteryManager"
)

SRC_DIR="$VSMC_DIR/Sensors/SMCBatteryManager"
SRCS=(
    "$SRC_DIR/SMCBatteryManager.cpp"
    "$SRC_DIR/BatteryManager.cpp"
    "$SRC_DIR/ACPIBattery.cpp"
    "$SRC_DIR/ACPIACAdapter.cpp"
    "$SRC_DIR/KeyImplementations.cpp"
    "$SRC_DIR/SMCSMBusController.cpp"
)

echo "== 1. Compiling SMCBatteryManager objects =="
OBJS=()
for src in "${SRCS[@]}"; do
    base="$(basename "$src" .cpp)"
    obj="$OBJ_DIR/$base.o"
    echo "   CC $base.cpp"
    clang++ "${CFLAGS[@]}" -c "$src" -o "$obj"
    OBJS+=("$obj")
done

cat <<'EOF' > "$OBJ_DIR/kmod_info.c"
#include <mach/mach_types.h>

extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
extern kern_return_t SMCBatteryManager_kern_start(kmod_info_t *ki, void *data);
extern kern_return_t SMCBatteryManager_kern_stop(kmod_info_t *ki, void *data);

__attribute__((visibility("default")))
KMOD_EXPLICIT_DECL(ru.usrsse2.SMCBatteryManager, "1.3.9", _start, _stop)

__private_extern__ kmod_start_func_t *_realmain = SMCBatteryManager_kern_start;
__private_extern__ kmod_stop_func_t *_antimain = SMCBatteryManager_kern_stop;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
EOF

clang -arch x86_64 -mmacosx-version-min=10.7 -isysroot "$SDK" \
    -mkernel -fapple-kext -O2 -fno-builtin -fno-common -fno-stack-protector -nostdinc \
    -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT \
    "-I$MKSDK/Headers" \
    "-I$SDK/System/Library/Frameworks/Kernel.framework/Headers" \
    -c "$OBJ_DIR/kmod_info.c" -o "$OBJ_DIR/kmod_info.o"
OBJS+=("$OBJ_DIR/kmod_info.o")

echo "== 2. Linking SMCBatteryManager kext binary =="
clang++ -arch x86_64 -mmacosx-version-min=10.7 -isysroot "$SDK" \
    -mkernel -fapple-kext -nostdlib -lkmodc++ -lkmod -lcc_kext \
    -Xlinker -kext \
    "${OBJS[@]}" \
    -o "$KEXT_OUT/Contents/MacOS/SMCBatteryManager"

cp "$STOCK_PLIST" "$KEXT_OUT/Contents/Info.plist"
plutil -lint "$KEXT_OUT/Contents/Info.plist"

echo "== 3. Verifying kernel ABI symbols =="
if nm -u "$KEXT_OUT/Contents/MacOS/SMCBatteryManager" | grep -E '___(strncpy|memcpy|memset|strcpy)_chk|withPhysicalAddressEjjj'; then
    echo "ERROR: Invalid non-kernel symbols detected!"
    exit 1
fi

echo "== 4. Saving clean git patch =="
git -C "$VSMC_DIR" diff Sensors/SMCBatteryManager/ > "$SCRIPT_DIR/smcbattery-notify81.patch"

echo "OK: Built $KEXT_OUT"
file "$KEXT_OUT/Contents/MacOS/SMCBatteryManager"
ls -lh "$KEXT_OUT/Contents/MacOS/SMCBatteryManager"
