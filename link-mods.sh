#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PA_MODS_DIR="$HOME/Library/Application Support/Uber Entertainment/Planetary Annihilation"

for mod_type in client_mods server_mods; do
    src_dir="$SCRIPT_DIR/$mod_type"
    dst_dir="$PA_MODS_DIR/$mod_type"

    mkdir -p "$dst_dir"

    # Remove dangling symlinks
    for link in "$dst_dir"/*; do
        [[ -L "$link" ]] || continue
        if [[ ! -e "$link" ]]; then
            rm "$link"
            echo "Removed dangling link: $mod_type/$(basename "$link")"
        fi
    done

    for mod in "$src_dir"/*/; do
        [[ -d "$mod" ]] || continue
        mod_name="$(basename "$mod")"
        link="$dst_dir/$mod_name"

        if [[ -L "$link" ]]; then
            echo "Skipping $mod_type/$mod_name (symlink already exists)"
        elif [[ -e "$link" ]]; then
            echo "WARNING: $mod_type/$mod_name exists but is not a symlink — skipping"
        else
            ln -s "$mod" "$link"
        fi
    done
done
