#!/usr/bin/env python3
"""Stage 1 (Knowledge Acquisition): Extract and deduplicate ESCO v1.2.1 occupations and REQUIRES_SKILL relations."""

from __future__ import annotations

import argparse
import csv
import io
import json
import zipfile
from pathlib import Path

DEFAULT_ZIP = Path("/home/rei/Downloads/Archives/ESCO dataset - v1.2.1 - classification - en - csv.zip")
ICT_PREFIXES = ("25", "35")


def clean_str(val: str | None, default: str = "") -> str:
    if val is None:
        return default
    cleaned = " ".join(val.replace("\r\n", " ").replace("\n", " ").split())
    return cleaned if cleaned else default


def read_zip_csv(zf: zipfile.ZipFile, filename: str) -> list[dict[str, str]]:
    with zf.open(filename) as raw:
        text_stream = io.TextIOWrapper(raw, encoding="utf-8", newline="")
        return list(csv.DictReader(text_stream))


def dedupe_by_uri(rows: list[dict[str, str]]) -> tuple[list[dict[str, str]], int]:
    seen: set[str] = set()
    unique_rows: list[dict[str, str]] = []
    dup_count = 0
    for row in rows:
        uri = row["uri"]
        if uri in seen:
            dup_count += 1
            continue
        seen.add(uri)
        unique_rows.append(row)
    return unique_rows, dup_count


def write_csv(path: Path, fieldnames: list[str], rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description="Extract ESCO v1.2.1 occupations and requires_skill CSVs.")
    parser.add_argument("--zip-path", type=Path, default=DEFAULT_ZIP, help="Path to ESCO v1.2.1 ZIP archive.")
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "data",
        help="Output directory for cleaned CSVs.",
    )
    args = parser.parse_args()

    if not args.zip_path.is_file():
        raise FileNotFoundError(f"ESCO archive not found: {args.zip_path}")

    with zipfile.ZipFile(args.zip_path) as zf:
        raw_occs = read_zip_csv(zf, "occupations_en.csv")
        raw_occ_skills = read_zip_csv(zf, "occupationSkillRelations_en.csv")

    ict_occ_uris = {
        clean_str(r["conceptUri"])
        for r in raw_occs
        if clean_str(r["iscoGroup"]).startswith(ICT_PREFIXES)
    }

    occ_fields = ["uri", "preferredLabel", "iscoGroup", "code", "description", "isIct"]
    full_occs_raw = [
        {
            "uri": clean_str(r["conceptUri"]),
            "preferredLabel": clean_str(r["preferredLabel"]),
            "iscoGroup": clean_str(r["iscoGroup"]),
            "code": clean_str(r["code"]),
            "description": clean_str(r["description"]),
            "isIct": "true" if clean_str(r["conceptUri"]) in ict_occ_uris else "false",
        }
        for r in raw_occs
    ]
    full_occs, dup_occs = dedupe_by_uri(full_occs_raw)

    req_fields = ["occupationUri", "skillUri", "relationType", "skillType", "weight"]
    full_occ_skills = [
        {
            "occupationUri": clean_str(r["occupationUri"]),
            "skillUri": clean_str(r["skillUri"]),
            "relationType": clean_str(r["relationType"]),
            "skillType": clean_str(r["skillType"], "unspecified"),
            "weight": "1.0" if clean_str(r["relationType"]) == "essential" else "0.5",
        }
        for r in raw_occ_skills
    ]

    full_dir = args.out_dir / "full"
    write_csv(full_dir / "occupations.csv", occ_fields, full_occs)
    write_csv(full_dir / "requires_skill.csv", req_fields, full_occ_skills)

    ict_occs = [r for r in full_occs if r["uri"] in ict_occ_uris]
    ict_req_skills = [r for r in full_occ_skills if r["occupationUri"] in ict_occ_uris]

    ict_dir = args.out_dir / "ict"
    write_csv(ict_dir / "occupations.csv", occ_fields, ict_occs)
    write_csv(ict_dir / "requires_skill.csv", req_fields, ict_req_skills)

    summary = {
        "occupations_raw": len(raw_occs),
        "occupations_unique": len(full_occs),
        "occupations_duplicates_removed": dup_occs,
        "ict_occupations": len(ict_occs),
        "full_requires_skill": len(full_occ_skills),
        "ict_requires_skill": len(ict_req_skills),
    }
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
