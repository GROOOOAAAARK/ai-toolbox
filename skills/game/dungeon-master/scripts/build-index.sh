#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REF=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref)
      REF="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

ARGS=()
if [[ -n "$REF" ]]; then
  ARGS+=(--ref "$REF")
fi

exec python3 "$ROOT/scripts/srd_lib.py" build-index "${ARGS[@]}"
