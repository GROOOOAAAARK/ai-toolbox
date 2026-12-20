#!/usr/bin/env python3
"""Shared SRD manifest, index, lookup, and search helpers."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

SKILL_ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = SKILL_ROOT / "reference" / "manifest.yaml"


def load_manifest() -> dict:
    try:
        import yaml  # type: ignore
    except ImportError:
        # Minimal YAML parser for our flat manifest structure.
        return _load_manifest_minimal()
    with MANIFEST_PATH.open(encoding="utf-8") as handle:
        return yaml.safe_load(handle)


def _load_manifest_minimal() -> dict:
    """Parse manifest.yaml without PyYAML (stdlib only)."""
    text = MANIFEST_PATH.read_text(encoding="utf-8")
    default_match = re.search(r"^default:\s*(.+)$", text, re.MULTILINE)
    default = default_match.group(1).strip() if default_match else "dnd-srd-5.2.1"
    refs: dict[str, dict] = {}
    current_ref: str | None = None
    in_files = False
    in_lookup = False
    current_type: str | None = None

    for raw_line in text.splitlines():
        line = raw_line.rstrip()
        if line.startswith("references:"):
            continue
        ref_match = re.match(r"^  ([a-z0-9._-]+):\s*$", line)
        if ref_match and not line.startswith("    "):
            current_ref = ref_match.group(1)
            refs[current_ref] = {"files": {}, "lookup_types": {}}
            in_files = False
            in_lookup = False
            continue
        if current_ref is None:
            continue
        entry = refs[current_ref]
        if re.match(r"^    [a-z-]+:\s", line) and not in_files and not in_lookup:
            key, _, value = line.strip().partition(": ")
            entry[key] = value.strip().strip('"')
            continue
        if line.strip() == "files:":
            in_files = True
            in_lookup = False
            continue
        if line.strip() == "lookup_types:":
            in_lookup = True
            in_files = False
            continue
        file_match = re.match(r"^      ([a-z0-9-]+):\s*(.+)$", line)
        if in_files and file_match:
            entry["files"][file_match.group(1)] = file_match.group(2).strip()
            continue
        type_match = re.match(r"^      ([a-z]+):\s*$", line)
        if in_lookup and type_match:
            current_type = type_match.group(1)
            entry["lookup_types"][current_type] = {}
            continue
        if in_lookup and current_type and line.strip().startswith("files:"):
            items = re.findall(r"\[([^\]]+)\]", line)
            if items:
                entry["lookup_types"][current_type]["files"] = [
                    part.strip() for part in items[0].split(",")
                ]
            continue
        level_match = re.match(r"^        heading_level:\s*(\d+)", line)
        if in_lookup and current_type and level_match:
            entry["lookup_types"][current_type]["heading_level"] = int(level_match.group(1))
            continue
        if in_lookup and current_type and line.strip().startswith("heading_level_overrides:"):
            entry["lookup_types"][current_type]["heading_level_overrides"] = {}
            continue
        override_match = re.match(r"^          ([a-z0-9-]+):\s*(\d+)", line)
        if (
            in_lookup
            and current_type
            and override_match
            and "heading_level_overrides" in entry["lookup_types"][current_type]
        ):
            entry["lookup_types"][current_type]["heading_level_overrides"][
                override_match.group(1)
            ] = int(override_match.group(2))
            continue

    return {"default": default, "references": refs}


def resolve_ref(ref_id: str | None) -> tuple[str, dict]:
    manifest = load_manifest()
    chosen = ref_id or manifest["default"]
    refs = manifest.get("references", {})
    if chosen not in refs:
        known = ", ".join(sorted(refs))
        raise SystemExit(f"Unknown reference '{chosen}'. Known: {known}")
    return chosen, refs[chosen]


def ref_corpus_path(ref: dict) -> Path:
    return SKILL_ROOT / ref["path"]


def ref_index_path(ref: dict) -> Path:
    return SKILL_ROOT / ref["index"]


def normalize_key(value: str) -> str:
    cleaned = value.lower().strip()
    cleaned = cleaned.replace("'", "'").replace("'", "'")
    cleaned = re.sub(r"\[[^\]]+\]", "", cleaned)
    cleaned = re.sub(r"[^a-z0-9]+", " ", cleaned)
    return re.sub(r"\s+", " ", cleaned).strip()


def heading_level_for(config: dict, file_key: str) -> int:
    overrides = config.get("heading_level_overrides", {})
    if file_key in overrides:
        return int(overrides[file_key])
    return int(config.get("heading_level", 2))


def heading_pattern(level: int, title: str) -> re.Pattern[str]:
    hashes = "#" * level
    escaped = re.escape(title.strip())
    return re.compile(rf"^{hashes}\s+{escaped}\s*$", re.MULTILINE | re.IGNORECASE)


def extract_section(text: str, level: int, title: str) -> str | None:
    pattern = heading_pattern(level, title)
    match = pattern.search(text)
    if not match:
        # Fuzzy: heading contains query
        hashes = "#" * level
        fuzzy = re.compile(rf"^{hashes}\s+(.+?)\s*$", re.MULTILINE)
        query = normalize_key(title)
        for candidate in fuzzy.finditer(text):
            if normalize_key(candidate.group(1)) == query:
                match = candidate
                break
        if not match:
            for candidate in fuzzy.finditer(text):
                if query in normalize_key(candidate.group(1)):
                    match = candidate
                    break
    if not match:
        return None
    start = match.start()
    next_heading = re.compile(rf"^#{{1,{level}}}\s+", re.MULTILINE)
    remainder = text[match.end() :]
    end_offset = len(text)
    for candidate in next_heading.finditer(remainder):
        if candidate.start() == 0:
            continue
        end_offset = match.end() + candidate.start()
        break
    return text[start:end_offset].strip()


def iter_headings(text: str, level: int) -> list[tuple[str, int]]:
    pattern = re.compile(rf"^({'#' * level})\s+(.+?)\s*$", re.MULTILINE)
    results: list[tuple[str, int]] = []
    for match in pattern.finditer(text):
        title = match.group(2).strip()
        line = text.count("\n", 0, match.start()) + 1
        results.append((title, line))
    return results


def build_index_for_ref(ref_id: str | None) -> dict:
    ref_name, ref = resolve_ref(ref_id)
    corpus = ref_corpus_path(ref)
    if not corpus.is_dir():
        raise SystemExit(
            f"Corpus missing at {corpus}. Run: git submodule update --init --recursive"
        )

    files_map: dict[str, str] = ref["files"]
    lookup_types: dict[str, dict] = ref["lookup_types"]
    index: dict[str, dict] = {}

    for lookup_type, config in lookup_types.items():
        for file_key in config.get("files", []):
            filename = files_map.get(file_key)
            if not filename:
                continue
            filepath = corpus / filename
            if not filepath.is_file():
                continue
            level = heading_level_for(config, file_key)
            text = filepath.read_text(encoding="utf-8-sig")
            for title, line in iter_headings(text, level):
                key = normalize_key(title)
                if not key or key in index:
                    continue
                index[key] = {
                    "type": lookup_type,
                    "file": filename,
                    "title": title,
                    "line": line,
                    "heading_level": level,
                }
    return index


def write_index(ref_id: str | None) -> Path:
    ref_name, ref = resolve_ref(ref_id)
    index = build_index_for_ref(ref_name)
    out = ref_index_path(ref)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(index, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return out


def load_index(ref: dict) -> dict:
    path = ref_index_path(ref)
    if not path.is_file():
        raise SystemExit(
            f"Index missing at {path}. Run: ./scripts/build-index.sh --ref {ref.get('path', '').split('/')[-1]}"
        )
    return json.loads(path.read_text(encoding="utf-8"))


def lookup_entity(ref_id: str | None, lookup_type: str, name: str) -> str:
    ref_name, ref = resolve_ref(ref_id)
    corpus = ref_corpus_path(ref)
    key = normalize_key(name)
    lookup_types = ref.get("lookup_types", {})
    if lookup_type not in lookup_types:
        raise SystemExit(
            f"Unknown lookup type '{lookup_type}'. "
            f"Known: {', '.join(sorted(lookup_types))}"
        )

    index = load_index(ref)
    entry = index.get(key)
    if entry and entry.get("type") != lookup_type:
        # Allow monster in animals index etc. if type matches loosely
        pass

    config = lookup_types[lookup_type]
    level = int(config.get("heading_level", 2))
    files_map = ref["files"]
    candidates: list[dict] = []

    if entry:
        candidates.append(entry)
    else:
        # Partial key match in index (e.g. "frightened" → "frightened condition")
        for idx_key, idx_entry in index.items():
            if idx_entry.get("type") == lookup_type and (
                key == idx_key or key in idx_key or idx_key.startswith(key)
            ):
                candidates.append(idx_entry)
        for file_key in config.get("files", []):
            filename = files_map.get(file_key)
            if filename:
                candidates.append(
                    {
                        "file": filename,
                        "title": name,
                        "heading_level": heading_level_for(config, file_key),
                        "type": lookup_type,
                    }
                )

    for candidate in candidates:
        filename = candidate["file"]
        filepath = corpus / filename
        if not filepath.is_file():
            continue
        text = filepath.read_text(encoding="utf-8-sig")
        title = candidate.get("title", name)
        level = int(candidate.get("heading_level", level))
        section = extract_section(text, level, title)
        if section:
            return format_result(ref_name, ref, filename, section)

    raise SystemExit(f"No match for {lookup_type} '{name}' in reference '{ref_name}'.")


def format_result(ref_id: str, ref: dict, filename: str, section: str) -> str:
    attribution = ref.get("attribution", "").strip()
    if not attribution and ref.get("attribution_file"):
        attr_path = SKILL_ROOT / ref["attribution_file"]
        if attr_path.is_file():
            attribution = attr_path.read_text(encoding="utf-8").strip()
    header = (
        f"--- SRD lookup ---\n"
        f"Reference: {ref_id} ({ref.get('title', ref_id)})\n"
        f"Source file: {filename}\n"
        f"---\n\n"
    )
    footer = f"\n\n---\n{attribution}\n" if attribution else ""
    return header + section + footer


def search_corpus(ref_id: str | None, query: str, limit: int = 20) -> str:
    ref_name, ref = resolve_ref(ref_id)
    corpus = ref_corpus_path(ref)
    if not corpus.is_dir():
        raise SystemExit(f"Corpus missing at {corpus}.")

    pattern = re.compile(re.escape(query), re.IGNORECASE)
    hits: list[str] = []
    for md_file in sorted(corpus.glob("*.md")):
        text = md_file.read_text(encoding="utf-8-sig")
        for match in pattern.finditer(text):
            line_no = text.count("\n", 0, match.start()) + 1
            line = text.splitlines()[line_no - 1].strip()
            hits.append(f"{md_file.name}:{line_no}: {line}")
            if len(hits) >= limit:
                break
        if len(hits) >= limit:
            break

    if not hits:
        return f"No matches for '{query}' in reference '{ref_name}'."
    body = "\n".join(hits)
    return f"Search results ({ref_name}, query={query!r}):\n{body}"


def list_refs() -> None:
    manifest = load_manifest()
    default = manifest["default"]
    for ref_id, ref in manifest.get("references", {}).items():
        marker = " (default)" if ref_id == default else ""
        print(f"{ref_id}{marker}: {ref.get('title', ref_id)}")


def main() -> None:
    parser = argparse.ArgumentParser(description="SRD library CLI")
    sub = parser.add_subparsers(dest="command")

    build = sub.add_parser("build-index")
    build.add_argument("--ref")

    lookup = sub.add_parser("lookup")
    lookup.add_argument("--ref")
    lookup.add_argument("type")
    lookup.add_argument("name")

    search = sub.add_parser("search")
    search.add_argument("--ref")
    search.add_argument("query")
    search.add_argument("--limit", type=int, default=20)

    sub.add_parser("list-refs")

    args = parser.parse_args()
    if args.command == "build-index":
        out = write_index(args.ref)
        print(f"Wrote index: {out}")
    elif args.command == "lookup":
        print(lookup_entity(args.ref, args.type, args.name))
    elif args.command == "search":
        print(search_corpus(args.ref, args.query, args.limit))
    elif args.command == "list-refs":
        list_refs()
    else:
        parser.print_help()
        sys.exit(1)


if __name__ == "__main__":
    main()
