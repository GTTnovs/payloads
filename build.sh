#!/usr/bin/env bash
# ================================================
# Payload Builder
# ================================================
# Assembles final payloads from shared library
# snippets and payload-specific logic.
#
# Usage:
#   ./build.sh              # Build all payloads
#   ./build.sh <name>.dd    # Build a specific payload
#
# Output is written to the build/ directory.
# ================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
PAYLOADS_DIR="$SCRIPT_DIR/payloads"
BUILD_DIR="$SCRIPT_DIR/build"

mkdir -p "$BUILD_DIR"

# resolve_includes: Replace "REM --- ... (lib/xyz.dd) ---" lines
# with the actual content of the referenced library file.
resolve_includes() {
    local input_file="$1"
    local output_file="$2"

    echo "REM Built from: $(basename "$input_file")" > "$output_file"
    echo "REM Auto-generated - do not edit directly" >> "$output_file"
    echo "" >> "$output_file"

    local in_lib_block=false
    local lib_file=""

    while IFS= read -r line || [[ -n "$line" ]]; do
        # Detect library reference comments like:
        # REM --- Open Run Dialog (lib/open_run.dd) ---
        local pattern='REM --- .* \(lib/([^)]+)\) ---'
        if [[ "$line" =~ $pattern ]]; then
            lib_file="${BASH_REMATCH[1]}"
            if [[ -f "$LIB_DIR/$lib_file" ]]; then
                # Insert library content (skip header comments)
                grep -v "^REM ===" "$LIB_DIR/$lib_file" | grep -v "^REM " | sed '/^$/d' >> "$output_file"
            else
                echo "WARNING: Library file not found: $lib_file" >&2
                echo "$line" >> "$output_file"
            fi
            # Skip the following lines that duplicate the library content
            in_lib_block=true
            continue
        fi

        # If we're in a lib block, skip lines until we hit
        # the next REM or non-library command
        if [[ "$in_lib_block" == true ]]; then
            # End of lib block: next REM section or empty line after commands
            if [[ "$line" =~ ^REM\ --- ]] || [[ "$line" =~ ^$ && "$lib_file" != "" ]]; then
                in_lib_block=false
                lib_file=""
                echo "$line" >> "$output_file"
            fi
            continue
        fi

        # Skip header block from payload files
        if [[ "$line" =~ ^REM\ ===  ]] || [[ "$line" =~ ^REM\ Payload: ]] || [[ "$line" =~ ^REM\ Uses: ]]; then
            continue
        fi

        echo "$line" >> "$output_file"
    done < "$input_file"
}

# Build specified payload or all payloads
if [[ $# -gt 0 ]]; then
    targets=("$@")
else
    targets=("$PAYLOADS_DIR"/*.dd)
fi

for payload in "${targets[@]}"; do
    if [[ ! -f "$payload" ]]; then
        payload="$PAYLOADS_DIR/$payload"
    fi
    if [[ ! -f "$payload" ]]; then
        echo "ERROR: Payload not found: $payload" >&2
        continue
    fi

    name=$(basename "$payload")
    echo "Building: $name"
    resolve_includes "$payload" "$BUILD_DIR/$name"
done

echo ""
echo "Build complete. Output in: $BUILD_DIR/"
ls -la "$BUILD_DIR/"
