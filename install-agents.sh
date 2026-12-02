#!/usr/bin/env bash
# Copy agent definition files between this repo and an OpenCode installation.
#
#   ./install-agents.sh                 # copy every agents/*.md to the install dir
#   ./install-agents.sh spec-author.md  # copy only that file(s)
#   ./install-agents.sh --sync-from-oc  # pull installed *.md back into agents/
#
# Direction is always: local agents/ <-> ~/.config/opencode/agents .
# By default it copies INTO the OpenCode install; pass --sync-from-oc to go the
# other way. Override the install directory with OC_AGENTS_DEST, e.g.:
#   OC_AGENTS_DEST=~/.agents make install-agent     # not used here, shown for reference
#   OC_AGENTS_DEST=/tmp/oc-agents ./install-agents.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/agents"

# Default destination = OpenCode's interactive/reusable subagent location.
DEST_DIR="${OC_AGENTS_DEST:-$HOME/.config/opencode/agents}"
SYNC_FROM_OC=0
files=()

usage() {
	cat <<'EOF'
Usage:
  install-agents.sh [--sync-from-oc] [file1.md ...]

Modes:
  (no files)            Copy every agents/*.md into the OpenCode install dir.
  <name>.md ...         Copy only the named agent file(s); missing ones error out.
  --sync-from-oc        Reverse direction: copy all *.md currently installed under
                        $OC_AGENTS_DEST back into this repo's agents/ folder.
  -h, --help            Show this help.

Environment:
  OC_AGENTS_DEST        Install directory to use (default ~/.config/opencode/agents).
EOF
}

for arg in "$@"; do
	case "$arg" in
	-h | --help) usage; exit 0 ;;
	--sync-from-oc) SYNC_FROM_OC=1 ;;
	*) files+=("$arg") ;;
	esac
done

log() { printf '  %s\n' "* $*"; }

# Resolve a requested filename against SRC_DIR unless it is already an absolute path.
resolve_src() {
	if [[ "$1" = /* ]]; then printf '%s' "$1"; else printf '%s/%s' "$SRC_DIR" "$1"; fi
}

copy_all_from_dir() {
	local src="$1" dest="$2" label="$3" count=0 f base
	shopt -s nullglob nocaseglob
	for f in "$src"/*.md; do
		base="$(basename "$f")"
		cp "$f" "$dest/$base"
		log "[$label] $base -> $dest/"
		count=$((count + 1))
	done
	shopt -u nullglob nocaseglob
	printf 'Copied %d file(s).\n' "$count"
}

copy_named_files() {
	local missing=0 n="${#files[@]}" i f base resolved DEST_PARENT
	mkdir -p "$DEST_DIR"
	for ((i = 0; i < n; i++)); do
		resolved="$(resolve_src "${files[i]}")"
		if [[ ! -f "$resolved" ]]; then
			printf 'ERROR: not found (looked in %s): %s\n' "$SRC_DIR" "${files[i]}" >&2
			missing=1
			continue
		fi
		base="$(basename "$resolved")"
		cp "$resolved" "$DEST_DIR/$base"
		log "[copy] $base -> $DEST_DIR/"
	done
	if [[ "$missing" -ne 0 ]]; then
		echo "Some requested files were missing; nothing was copied for them." >&2
		exit 1
	fi
	printf 'Done. Copied %d file(s) to %s.\n' "$n" "$DEST_DIR"
}

if [[ "$SYNC_FROM_OC" -eq 1 ]]; then
	if [[ ! -d "$DEST_DIR" ]]; then
		echo "Nothing to sync from: install dir does not exist ($DEST_DIR)." >&2
		exit 1
	fi
	mkdir -p "$SRC_DIR"
	copy_all_from_dir "$DEST_DIR" "$SRC_DIR" sync-from-oc
else
	if [[ ! -d "$SRC_DIR" ]]; then
		echo "Source agents directory not found: $SRC_DIR" >&2
		exit 1
	fi
	if [[ ${#files[@]} -eq 0 ]]; then
		mkdir -p "$DEST_DIR"
		copy_all_from_dir "$SRC_DIR" "$DEST_DIR" copy-all
	else
		copy_named_files
	fi
fi
