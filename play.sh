#!/bin/sh
set -eu
cd "$(dirname "$0")"

# Beim direkten Start benötigt der Mono-Build seine mitgelieferte Laufzeit.
snap_dir=/snap/godot-4/current
if [ -x "$snap_dir/godot-4" ]; then
    engine="$snap_dir/godot-4"
    if [ -d "$snap_dir/usr/lib/dotnet" ]; then
        export DOTNET_ROOT="$snap_dir/usr/lib/dotnet"
    fi
elif command -v godot4 >/dev/null; then
    engine=godot4
elif command -v godot >/dev/null; then
    engine=godot
else
    echo "Xixa benötigt Godot 4.8. Öffne project.godot im Godot-Editor." >&2
    exit 1
fi

if [ ! -d .godot/imported ]; then
    "$engine" --headless --path . --import
fi
exec "$engine" --path . "$@"
