#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REF=""
LIST_REFS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref)
      REF="$2"
      shift 2
      ;;
    --list-refs)
      LIST_REFS=1
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage:
  srd-lookup.sh [--ref <id>] <type> <name>
  srd-lookup.sh --list-refs

Types: monster, spell, item, gear, condition, rule, class, feat, origin, background, species

Examples:
  srd-lookup.sh monster goblin
  srd-lookup.sh --ref dnd-srd-5.2.1 spell fireball
  srd-lookup.sh condition frightened
EOF
      exit 0
      ;;
    *)
      break
      ;;
  esac
done

if [[ "$LIST_REFS" -eq 1 ]]; then
  exec python3 "$ROOT/scripts/srd_lib.py" list-refs
fi

if [[ $# -lt 2 ]]; then
  echo "Error: expected <type> <name>. Use --help for usage." >&2
  exit 1
fi

TYPE="$1"
NAME="$2"
ARGS=(lookup "$TYPE" "$NAME")
if [[ -n "$REF" ]]; then
  ARGS=(--ref "$REF" "${ARGS[@]}")
fi

exec python3 "$ROOT/scripts/srd_lib.py" "${ARGS[@]}"
