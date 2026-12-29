#!/usr/bin/env bash
# check_16kb_elf.sh — Verify 64-bit .so ELF PT_LOAD alignment (>= 16384 bytes) inside an .apk or .aab.
# Usage: ./scripts/check_16kb_elf.sh path/to/app-release.aab

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <path-to-apk-or-aab>" >&2
  exit 2
fi

ARCHIVE="$1"
if [[ ! -f "$ARCHIVE" ]]; then
  echo "Error: file not found: $ARCHIVE" >&2
  exit 2
fi

READELF_BIN=""
if command -v llvm-readelf >/dev/null 2>&1; then
  READELF_BIN="llvm-readelf"
elif command -v readelf >/dev/null 2>&1; then
  READELF_BIN="readelf"
elif command -v greadelf >/dev/null 2>&1; then
  READELF_BIN="greadelf"
else
  echo "Error: readelf, greadelf, or llvm-readelf is required (install binutils or Android NDK)." >&2
  exit 2
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

unzip -q "$ARCHIVE" '*.so' -d "$TMP_DIR" 2>/dev/null || true

FAILED=0
CHECKED=0

while IFS= read -r -d '' SO_FILE; do
  REL_PATH="${SO_FILE#"$TMP_DIR/"}"
  if [[ "$REL_PATH" != *"arm64-v8a/"* && "$REL_PATH" != *"x86_64/"* ]]; then
    continue
  fi
  CHECKED=$((CHECKED + 1))

  BAD_ALIGN="$("$READELF_BIN" -lW "$SO_FILE" 2>/dev/null | awk '
    $1 == "LOAD" {
      align = $NF
      val = strtonum(align)
      if (val < 16384) {
        print align
      }
    }
  ' || true)"

  if [[ -n "$BAD_ALIGN" ]]; then
    echo "FAIL [4KB/unaligned]: $REL_PATH (PT_LOAD align: $(echo "$BAD_ALIGN" | tr '\n' ' '))"
    FAILED=$((FAILED + 1))
  else
    echo "PASS [16KB aligned]:  $REL_PATH"
  fi
done < <(find "$TMP_DIR" -type f -name '*.so' -print0)

echo "----------------------------------------"
echo "Checked 64-bit .so libraries: $CHECKED"
echo "Failed 16 KB alignment:       $FAILED"

if [[ "$FAILED" -gt 0 ]]; then
  echo "Action: Rebuild native libraries with NDK r27+ / AGP 8.5+ or linker flag -Wl,-z,max-page-size=16384."
  exit 1
fi
