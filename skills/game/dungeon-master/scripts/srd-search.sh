#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REF=""
LIMIT=20

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref)
      REF="$2"
      shift 2
      ;;
    --limit)
      LIMIT="$2"
      shift 2
      ;;
    -h|--help)
      cat <<'EOF'
Usage:
  srd-search.sh [--ref <id>] [--limit N] <query>

Examples:
  srd-search.sh "travel pace"
  srd-search.sh --ref dnd-srd-5.2.1 "challenge rating"
EOF
      exit 0
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -lt 1 ]]; then
  echo "Error: expected search query." >&2
  exit 1
fi

QUERY="$*"
ARGS=(search "$QUERY" --limit "$LIMIT")
if [[ -n "$REF" ]]; then
  ARGS=(--ref "$REF" "${ARGS[@]}")
fi

exec python3 "$ROOT/scripts/srd_lib.py" "${ARGS[@]}"
