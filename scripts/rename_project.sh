#!/usr/bin/env bash
#
# Rename the KiCad project files (kicad_pro/kicad_sch/kicad_pcb) and the
# local symbol/footprint libraries in hardware/ to a new project name.
#
# Usage: scripts/rename_project.sh <new_name>

set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 <new_name>" >&2
	exit 1
fi

NEW_NAME="$1"
if [[ "$NEW_NAME" == "-h" || "$NEW_NAME" == "--help" ]]; then
	echo "Usage: $0 <new_name>" >&2
	exit 0
fi
if [[ ! "$NEW_NAME" =~ ^[A-Za-z0-9][A-Za-z0-9_-]*$ ]]; then
	echo "Error: new_name must start with a letter/digit and contain only letters, digits, '_' or '-'." >&2
	exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
HW_DIR="$ROOT_DIR/hardware"

shopt -s nullglob
pro_files=("$HW_DIR"/*.kicad_pro)
shopt -u nullglob

if [[ ${#pro_files[@]} -ne 1 ]]; then
	echo "Error: expected exactly one .kicad_pro file in $HW_DIR, found ${#pro_files[@]}." >&2
	exit 1
fi

OLD_NAME="$(basename "${pro_files[0]}" .kicad_pro)"

if [[ "$OLD_NAME" == "$NEW_NAME" ]]; then
	echo "Project is already named '$NEW_NAME'. Nothing to do."
	exit 0
fi

echo "Renaming project '$OLD_NAME' -> '$NEW_NAME'"

move() {
	local src="$1" dst="$2"
	[[ -e "$src" ]] || return 0
	if git -C "$ROOT_DIR" rev-parse --is-inside-work-tree &>/dev/null \
		&& git -C "$ROOT_DIR" ls-files --error-unmatch "$src" &>/dev/null; then
		git -C "$ROOT_DIR" mv "$src" "$dst"
	else
		mv "$src" "$dst"
	fi
	echo "  moved $(basename "$src") -> $(basename "$dst")"
}

# Main project files
for ext in kicad_pro kicad_sch kicad_pcb kicad_prl; do
	move "$HW_DIR/$OLD_NAME.$ext" "$HW_DIR/$NEW_NAME.$ext"
done

# Local libraries
move "$HW_DIR/symbols/${OLD_NAME}_symbols.kicad_sym" "$HW_DIR/symbols/${NEW_NAME}_symbols.kicad_sym"
move "$HW_DIR/footprints/${OLD_NAME}_footprints.pretty" "$HW_DIR/footprints/${NEW_NAME}_footprints.pretty"

# Update references inside text files (lib tables + project metadata)
for f in "$HW_DIR/sym-lib-table" "$HW_DIR/fp-lib-table" "$HW_DIR/$NEW_NAME.kicad_pro"; do
	[[ -f "$f" ]] || continue
	sed -i.bak "s/${OLD_NAME}_symbols/${NEW_NAME}_symbols/g; s/${OLD_NAME}_footprints/${NEW_NAME}_footprints/g; s/\"filename\": \"${OLD_NAME}.kicad_pro\"/\"filename\": \"${NEW_NAME}.kicad_pro\"/" "$f"
	rm -f "$f.bak"
done

echo "Done. Open hardware/$NEW_NAME.kicad_pro in KiCad."
