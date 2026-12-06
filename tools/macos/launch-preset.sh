#!/bin/sh
# Generic high-throughput Metal + desktop mouse-look preset wrapper around
# tools/macos/run.sh. All settings can be overridden via environment variables.
#
# Usage:
#   tools/macos/launch-preset.sh /path/to/your/title.exe
#   MACBOX_CONSOLE=series-x tools/macos/launch-preset.sh /path/to/your/title.exe
set -eu

ROOT="$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)"

d() { eval "[ -n \"\${$1+x}\" ]" || export "$1=$2"; }

cores="$(sysctl -n hw.logicalcpu 2>/dev/null || echo 8)"
dstorage_workers=$(( cores / 3 ))
[ "$dstorage_workers" -lt 4 ] && dstorage_workers=4
[ "$dstorage_workers" -gt 12 ] && dstorage_workers=12

compiler_jobs=$(( cores / 4 ))
[ "$compiler_jobs" -lt 4 ] && compiler_jobs=4
[ "$compiler_jobs" -gt 8 ] && compiler_jobs=8

# Window & Metal presentation defaults
d MACBOX_CONSOLE series-s
d MACBOX_WINDOW_MAX 1600x900
d MACBOX_METAL_RETINA 0
d MACBOX_METAL_VSYNC 0
d MACBOX_MAX_FRAMES_IN_FLIGHT 1
d MACBOX_METAL_FPS_OVERLAY 1
d MACBOX_METALFX_FG 1
d MACBOX_METALFX_FG_PACE_MS 7

# Shader, compute, and streaming throughput defaults
d MACBOX_F16_HOST 1
d MACBOX_METAL_COMPILER_JOBS "$compiler_jobs"
d MACBOX_BVH_BUILDER 0
d MACBOX_TEXTURE_BACK 1
d MACBOX_DSTORAGE_WORKERS "$dstorage_workers"
d MACBOX_GRAPHICS_BUDGET_MS 16
d MACBOX_COMPUTE_BUDGET_MS 20

# Desktop keyboard + mouse-look virtual controller preset
d MACBOX_MOUSE_LOOK 1
d MACBOX_MOUSE_SMOOTH_MS 0
d MACBOX_DESKTOP_INPUT 1
d MACBOX_ONE_PAD 1

if [ "${1:-}" = "--version" ] || [ "${1:-}" = "config" ] || [ "${1:-}" = "--help" ] || [ $# -eq 0 ]; then
    exec /bin/sh "$ROOT/tools/macos/run.sh" "$@"
fi

exe="$1"
shift
exec /bin/sh "$ROOT/tools/macos/run.sh" run --execute "$exe" --console "$MACBOX_CONSOLE" "$@"
