#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LILU_DIR="${LILU_DIR:-$HOME/Lilu}"
MKSDK="${MKSDK:-$HOME/MacKernelSDK}"
SDK="${SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk}"
STOCK_KEXT="${STOCK_KEXT:-$HOME/Acer-Aspire-7-A715-59G-Hackintosh-EFI/EFI/OC/Kexts/Lilu.kext}"
STOCK_BIN="$STOCK_KEXT/Contents/MacOS/Lilu"
OUT_DIR="$SCRIPT_DIR/build"
OBJ_DIR="$OUT_DIR/obj"
KEXT_OUT="$OUT_DIR/Lilu.kext"

if [ ! -d "$SDK" ]; then
    SDK="$(xcrun --show-sdk-path)"
fi

rm -rf "$OBJ_DIR" "$KEXT_OUT"
mkdir -p "$OBJ_DIR" "$KEXT_OUT/Contents/MacOS"

COMMON_FLAGS=(
    -arch x86_64
    -mmacosx-version-min=10.6
    -isysroot "$SDK"
    -mkernel
    -fapple-kext
    -O2
    -fno-builtin
    -fno-common
    -fno-stack-protector
    -fno-asynchronous-unwind-tables
    -fno-non-call-exceptions
    -mmmx -msse -msse2 -msse3 -mssse3 -mfpmath=sse -ftree-vectorize
    -nostdinc
    -fvisibility=hidden
    -DKERNEL
    -DKERNEL_PRIVATE
    -DDRIVER_PRIVATE
    -DAPPLE
    -DNeXT
    -DCAPSTONE_HAS_X86=1
    -DCAPSTONE_HAS_OSXKERNEL=1
    -DCAPSTONE_DIET=1
    -DCAPSTONE_X86_REDUCE=1
    -DCAPSTONE_STATIC=1
    -DUMM_BEST_FIT=1
    -DUMM_MALLOC_CFG_HEAP_SIZE=0x10000
    -DMODULE_VERSION=1.7.3
    -DPRODUCT_NAME=Lilu
    -Wall -Wextra
    -Wno-unused-parameter
    -Wno-deprecated-register
    -Wno-unknown-pragmas
    -Wno-unknown-warning-option
    -Wno-ossharedptr-misuse
    -Wno-vla
    -Wno-deprecated-declarations
    "-I$MKSDK/Headers"
    "-I$SDK/System/Library/Frameworks/Kernel.framework/Headers"
    "-I$SDK/System/Library/Frameworks/Kernel.framework/PrivateHeaders"
    "-I$LILU_DIR"
    "-I$LILU_DIR/Lilu"
    "-I$LILU_DIR/Lilu/Headers"
    "-I$LILU_DIR/capstone/include"
    "-I$LILU_DIR/capstone"
    "-I$LILU_DIR/hde"
    "-I$LILU_DIR/lzvn"
    "-I$LILU_DIR/sha256"
    "-I$LILU_DIR/umm_malloc"
)

C_SRCS=(
    "capstone/cs.c"
    "capstone/MCInst.c"
    "capstone/MCInstrDesc.c"
    "capstone/MCRegisterInfo.c"
    "capstone/SStream.c"
    "capstone/utils.c"
    "capstone/arch/X86/X86Module.c"
    "capstone/arch/X86/X86Mapping.c"
    "capstone/arch/X86/X86IntelInstPrinter.c"
    "capstone/arch/X86/X86DisassemblerDecoder.c"
    "capstone/arch/X86/X86Disassembler.c"
    "capstone/arch/X86/X86ATTInstPrinter.c"
    "hde/hde32.c"
    "hde/hde64.c"
    "umm_malloc/umm_malloc.c"
    "lzvn/lzvn.c"
    "sha256/sha256.c"
    "Lilu/Sources/kern_ubsan.c"
)

CPP_SRCS=(
    "Lilu/Sources/kern_api.cpp"
    "Lilu/Sources/kern_compression.cpp"
    "Lilu/Sources/kern_cpu.cpp"
    "Lilu/Sources/kern_crypto.cpp"
    "Lilu/Sources/kern_devinfo.cpp"
    "Lilu/Sources/kern_disasm.cpp"
    "Lilu/Sources/kern_efi.cpp"
    "Lilu/Sources/kern_file.cpp"
    "Lilu/Sources/kern_iokit.cpp"
    "Lilu/Sources/kern_mach.cpp"
    "Lilu/Sources/kern_memmem.cpp"
    "Lilu/Sources/kern_nvram.cpp"
    "Lilu/Sources/kern_patcher.cpp"
    "Lilu/Sources/kern_policy.cpp"
    "Lilu/Sources/kern_qsort.cpp"
    "Lilu/Sources/kern_rtc.cpp"
    "Lilu/Sources/kern_start.cpp"
    "Lilu/Sources/kern_user.cpp"
    "Lilu/Sources/kern_util.cpp"
)

ASM_SRCS=(
    "Lilu/Sources/kern_efi_trampoline_x86_64.s"
)

OBJS=()

echo "== 1. Compiling C sources =="
for rel in "${C_SRCS[@]}"; do
    obj="$OBJ_DIR/$(echo "$rel" | tr '/' '_').o"
    xcrun clang "${COMMON_FLAGS[@]}" -c "$LILU_DIR/$rel" -o "$obj"
    OBJS+=("$obj")
done

echo "== 2. Compiling C++ sources =="
for rel in "${CPP_SRCS[@]}"; do
    obj="$OBJ_DIR/$(echo "$rel" | tr '/' '_').o"
    xcrun clang++ "${COMMON_FLAGS[@]}" -std=c++14 -fno-rtti -fno-exceptions -c "$LILU_DIR/$rel" -o "$obj"
    OBJS+=("$obj")
done

echo "== 3. Compiling ASM sources =="
for rel in "${ASM_SRCS[@]}"; do
    obj="$OBJ_DIR/$(echo "$rel" | tr '/' '_').o"
    xcrun clang -arch x86_64 -mmacosx-version-min=10.6 -isysroot "$SDK" -c "$LILU_DIR/$rel" -o "$obj"
    OBJS+=("$obj")
done

echo "== 4. Compiling kmod_info.c =="
cat <<'EOF' > "$OBJ_DIR/kmod_info.c"
#include <mach/mach_types.h>

extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
extern kern_return_t Lilu_kern_start(kmod_info_t *ki, void *data);
extern kern_return_t Lilu_kern_stop(kmod_info_t *ki, void *data);

__attribute__((visibility("default")))
KMOD_EXPLICIT_DECL(as.vit9696.Lilu, "1.7.3", _start, _stop)

__private_extern__ kmod_start_func_t *_realmain = Lilu_kern_start;
__private_extern__ kmod_stop_func_t *_antimain = Lilu_kern_stop;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
EOF

xcrun clang -arch x86_64 -mmacosx-version-min=10.6 -isysroot "$SDK" \
    -mkernel -fapple-kext -O2 -fno-builtin -fno-common -fno-stack-protector -nostdinc \
    -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT \
    "-I$MKSDK/Headers" \
    "-I$SDK/System/Library/Frameworks/Kernel.framework/Headers" \
    -c "$OBJ_DIR/kmod_info.c" -o "$OBJ_DIR/kmod_info.o"
OBJS+=("$OBJ_DIR/kmod_info.o")

echo "== 5. Linking Lilu.kext =="
xcrun clang++ -arch x86_64 -mmacosx-version-min=10.6 -isysroot "$SDK" \
    -mkernel -fapple-kext -nostdlib -lkmodc++ -lkmod -lcc_kext \
    -Xlinker -kext -Xlinker -no_fixup_chains \
    "${OBJS[@]}" \
    -o "$KEXT_OUT/Contents/MacOS/Lilu"

xcrun strip -S "$KEXT_OUT/Contents/MacOS/Lilu"
xcrun strip -x "$KEXT_OUT/Contents/MacOS/Lilu"

cp "$STOCK_KEXT/Contents/Info.plist" "$KEXT_OUT/Contents/Info.plist"
plutil -lint "$KEXT_OUT/Contents/Info.plist"

echo "== 6. Strict ABI Verification vs Stock Lilu 1.7.3 =="
NEW_BIN="$KEXT_OUT/Contents/MacOS/Lilu"

nm -gU "$STOCK_BIN" | awk '{print $NF}' | sort -u > "$OUT_DIR/stock_exports.txt"
nm -gU "$NEW_BIN"   | awk '{print $NF}' | sort -u > "$OUT_DIR/new_exports.txt"

MISSING="$(comm -23 "$OUT_DIR/stock_exports.txt" "$OUT_DIR/new_exports.txt" || true)"
if [ -n "$MISSING" ]; then
    echo "ERROR: Missing exported symbols compared to stock Lilu:"
    echo "$MISSING"
    exit 1
fi
echo "OK: All $(wc -l < "$OUT_DIR/stock_exports.txt" | tr -d ' ') stock Lilu exported symbols are present!"

if nm -u "$NEW_BIN" | grep -E 'chkstk_darwin|___(strncpy|memcpy|memmove|memset|strcpy)_chk|DispatchE5IORPC'; then
    echo "ERROR: Invalid userspace/DriverKit symbols imported!"
    exit 1
fi
echo "OK: Zero userspace/DriverKit undefined symbols!"

git -C "$LILU_DIR" diff Lilu/Headers/kern_patcher.hpp > "$SCRIPT_DIR/lilu-32k-trampoline.patch"

ls -lh "$NEW_BIN"
otool -l "$NEW_BIN" | grep -A3 "sectname __text"
