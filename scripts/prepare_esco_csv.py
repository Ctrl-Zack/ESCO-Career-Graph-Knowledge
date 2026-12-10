#!/usr/bin/env python3
"""Stage 1 (Knowledge Acquisition): Deduplicate skills, normalize unspecified fields, apply 1.0/0.5 weights, and extract RELATED_SKILL."""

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


def compute_relation_weight(relation_type: str) -> str:
    return "1.0" if clean_str(relation_type) == "essential" else "0.5"


def main() -> None:
    parser = argparse.ArgumentParser(description="Clean ESCO v1.2.1 skills and related_skill CSVs.")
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
        raw_skills = read_zip_csv(zf, "skills_en.csv")
        raw_occ_skills = read_zip_csv(zf, "occupationSkillRelations_en.csv")
        raw_skill_rels = read_zip_csv(zf, "skillSkillRelations_en.csv")

    ict_occ_uris = {
        clean_str(r["conceptUri"])
        for r in raw_occs
        if clean_str(r["iscoGroup"]).startswith(ICT_PREFIXES)
    }
    ict_occ_skill_rows_raw = [
        r for r in raw_occ_skills if clean_str(r["occupationUri"]) in ict_occ_uris
    ]
    ict_skill_uris = {clean_str(r["skillUri"]) for r in ict_occ_skill_rows_raw}

    skill_fields = ["uri", "preferredLabel", "skillType", "reuseLevel", "description", "inIctSubgraph"]
    full_skills_raw = [
        {
            "uri": clean_str(r["conceptUri"]),
            "preferredLabel": clean_str(r["preferredLabel"]),
            "skillType": clean_str(r["skillType"], "unspecified"),
            "reuseLevel": clean_str(r["reuseLevel"], "unspecified"),
            "description": clean_str(r["description"]),
            "inIctSubgraph": "true" if clean_str(r["conceptUri"]) in ict_skill_uris else "false",
        }
        for r in raw_skills
    ]
    full_skills, dup_skills = dedupe_by_uri(full_skills_raw)

    rel_fields = ["originalSkillUri", "relatedSkillUri", "relationType"]
    full_skill_rels = [
        {
            "originalSkillUri": clean_str(r["originalSkillUri"]),
            "relatedSkillUri": clean_str(r["relatedSkillUri"]),
            "relationType": clean_str(r["relationType"]),
        }
        for r in raw_skill_rels
    ]

    full_dir = args.out_dir / "full"
    write_csv(full_dir / "skills.csv", skill_fields, full_skills)
    write_csv(full_dir / "related_skill.csv", rel_fields, full_skill_rels)

    ict_skills = [r for r in full_skills if r["uri"] in ict_skill_uris]
    ict_rel_skills = [
        r
        for r in full_skill_rels
        if r["originalSkillUri"] in ict_skill_uris and r["relatedSkillUri"] in ict_skill_uris
    ]

    ict_dir = args.out_dir / "ict"
    write_csv(ict_dir / "skills.csv", skill_fields, ict_skills)
    write_csv(ict_dir / "related_skill.csv", rel_fields, ict_rel_skills)

    weighted_sample = [compute_relation_weight(r["relationType"]) for r in ict_occ_skill_rows_raw]
    summary = {
        "skills_raw": len(raw_skills),
        "skills_unique": len(full_skills),
        "skills_duplicates_removed": dup_skills,
        "ict_skills": len(ict_skills),
        "full_related_skill": len(full_skill_rels),
        "ict_related_skill_internal": len(ict_rel_skills),
        "ict_essential_weights": sum(1 for w in weighted_sample if w == "1.0"),
        "ict_optional_weights": sum(1 for w in weighted_sample if w == "0.5"),
    }
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
