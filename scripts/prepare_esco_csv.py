#!/usr/bin/env python3
"""Stage 1 (Knowledge Acquisition): Extract and clean ESCO v1.2.1 CSV files.

Generates clean CSV files ready for Neo4j LOAD CSV:
1. Full scale (data/full/): 3,039 unique :Occupation nodes (from 3,043 rows),
   13,939 unique :Skill nodes (from 13,960 rows), 619 :ISCOGroup, 640 :SkillGroup,
   126,051 REQUIRES_SKILL, 5,818 RELATED_SKILL, and 24,467 BROADER_THAN edges.
2. ICT subgraph (data/ict/): ISCO groups 25xx and 35xx (97 occupations,
   1,158 unique skills, 5,959 REQUIRES_SKILL edges).
"""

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
    parser = argparse.ArgumentParser(description="Prepare clean ESCO v1.2.1 CSVs for Neo4j LOAD CSV.")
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
        raw_occ_broader = read_zip_csv(zf, "broaderRelationsOccPillar_en.csv")
        raw_skill_broader = read_zip_csv(zf, "broaderRelationsSkillPillar_en.csv")
        raw_isco_groups = read_zip_csv(zf, "ISCOGroups_en.csv")
        raw_skill_groups = read_zip_csv(zf, "skillGroups_en.csv")

    ict_occ_uris = {
        clean_str(r["conceptUri"])
        for r in raw_occs
        if clean_str(r["iscoGroup"]).startswith(ICT_PREFIXES)
    }
    ict_occ_skill_rows_raw = [
        r for r in raw_occ_skills if clean_str(r["occupationUri"]) in ict_occ_uris
    ]
    ict_skill_uris = {clean_str(r["skillUri"]) for r in ict_occ_skill_rows_raw}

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

    group_fields = ["uri", "code", "preferredLabel", "description"]
    full_isco_groups, dup_isco = dedupe_by_uri(
        [
            {
                "uri": clean_str(r["conceptUri"]),
                "code": clean_str(r["code"]),
                "preferredLabel": clean_str(r["preferredLabel"]),
                "description": clean_str(r["description"]),
            }
            for r in raw_isco_groups
        ]
    )
    full_skill_groups, dup_sg = dedupe_by_uri(
        [
            {
                "uri": clean_str(r["conceptUri"]),
                "code": clean_str(r["code"]),
                "preferredLabel": clean_str(r["preferredLabel"]),
                "description": clean_str(r["description"]),
            }
            for r in raw_skill_groups
        ]
    )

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

    rel_fields = ["originalSkillUri", "relatedSkillUri", "relationType"]
    full_skill_rels = [
        {
            "originalSkillUri": clean_str(r["originalSkillUri"]),
            "relatedSkillUri": clean_str(r["relatedSkillUri"]),
            "relationType": clean_str(r["relationType"]),
        }
        for r in raw_skill_rels
    ]

    broader_fields = ["conceptType", "conceptUri", "broaderType", "broaderUri", "sourcePillar"]
    full_occ_broader = [
        {
            "conceptType": clean_str(r["conceptType"]),
            "conceptUri": clean_str(r["conceptUri"]),
            "broaderType": clean_str(r["broaderType"]),
            "broaderUri": clean_str(r["broaderUri"]),
            "sourcePillar": "occ",
        }
        for r in raw_occ_broader
    ]
    full_skill_broader = [
        {
            "conceptType": clean_str(r["conceptType"]),
            "conceptUri": clean_str(r["conceptUri"]),
            "broaderType": clean_str(r["broaderType"]),
            "broaderUri": clean_str(r["broaderUri"]),
            "sourcePillar": "skill",
        }
        for r in raw_skill_broader
    ]

    full_dir = args.out_dir / "full"
    write_csv(full_dir / "occupations.csv", occ_fields, full_occs)
    write_csv(full_dir / "skills.csv", skill_fields, full_skills)
    write_csv(full_dir / "isco_groups.csv", group_fields, full_isco_groups)
    write_csv(full_dir / "skill_groups.csv", group_fields, full_skill_groups)
    write_csv(full_dir / "requires_skill.csv", req_fields, full_occ_skills)
    write_csv(full_dir / "related_skill.csv", rel_fields, full_skill_rels)
    write_csv(full_dir / "broader_occ.csv", broader_fields, full_occ_broader)
    write_csv(full_dir / "broader_skill.csv", broader_fields, full_skill_broader)

    ict_occs = [r for r in full_occs if r["uri"] in ict_occ_uris]
    ict_skills = [r for r in full_skills if r["uri"] in ict_skill_uris]
    ict_req_skills = [r for r in full_occ_skills if r["occupationUri"] in ict_occ_uris]
    ict_rel_skills = [
        r
        for r in full_skill_rels
        if r["originalSkillUri"] in ict_skill_uris and r["relatedSkillUri"] in ict_skill_uris
    ]

    isco_uri_set = {r["uri"] for r in full_isco_groups}
    sg_uri_set = {r["uri"] for r in full_skill_groups}

    occ_parent_map: dict[str, list[dict[str, str]]] = {}
    for r in full_occ_broader:
        occ_parent_map.setdefault(r["conceptUri"], []).append(r)

    ict_occ_broader: list[dict[str, str]] = []
    seen_occ_edges: set[tuple[str, str]] = set()
    queue = list(ict_occ_uris)
    needed_isco_uris: set[str] = set()
    while queue:
        cur = queue.pop()
        for edge in occ_parent_map.get(cur, []):
            dst = edge["broaderUri"]
            if dst in ict_occ_uris or dst in isco_uri_set:
                key = (edge["conceptUri"], dst)
                if key not in seen_occ_edges:
                    seen_occ_edges.add(key)
                    ict_occ_broader.append(edge)
                    if dst in isco_uri_set:
                        needed_isco_uris.add(dst)
                    queue.append(dst)

    skill_parent_map: dict[str, list[dict[str, str]]] = {}
    for r in full_skill_broader:
        skill_parent_map.setdefault(r["conceptUri"], []).append(r)

    ict_skill_broader: list[dict[str, str]] = []
    seen_skill_edges: set[tuple[str, str]] = set()
    s_queue = list(ict_skill_uris)
    needed_sg_uris: set[str] = set()
    while s_queue:
        cur = s_queue.pop()
        for edge in skill_parent_map.get(cur, []):
            dst = edge["broaderUri"]
            if dst in ict_skill_uris or dst in sg_uri_set:
                key = (edge["conceptUri"], dst)
                if key not in seen_skill_edges:
                    seen_skill_edges.add(key)
                    ict_skill_broader.append(edge)
                    if dst in sg_uri_set:
                        needed_sg_uris.add(dst)
                    s_queue.append(dst)

    ict_dir = args.out_dir / "ict"
    write_csv(ict_dir / "occupations.csv", occ_fields, ict_occs)
    write_csv(ict_dir / "skills.csv", skill_fields, ict_skills)
    write_csv(
        ict_dir / "isco_groups.csv",
        group_fields,
        [r for r in full_isco_groups if r["uri"] in needed_isco_uris],
    )
    write_csv(
        ict_dir / "skill_groups.csv",
        group_fields,
        [r for r in full_skill_groups if r["uri"] in needed_sg_uris],
    )
    write_csv(ict_dir / "requires_skill.csv", req_fields, ict_req_skills)
    write_csv(ict_dir / "related_skill.csv", rel_fields, ict_rel_skills)
    write_csv(ict_dir / "broader_occ.csv", broader_fields, ict_occ_broader)
    write_csv(ict_dir / "broader_skill.csv", broader_fields, ict_skill_broader)

    summary = {
        "deduplication": {
            "occupations_raw": len(raw_occs),
            "occupations_unique": len(full_occs),
            "occupations_duplicates_removed": dup_occs,
            "skills_raw": len(raw_skills),
            "skills_unique": len(full_skills),
            "skills_duplicates_removed": dup_skills,
            "isco_groups_duplicates_removed": dup_isco,
            "skill_groups_duplicates_removed": dup_sg,
        },
        "full": {
            "occupations": len(full_occs),
            "skills": len(full_skills),
            "isco_groups": len(full_isco_groups),
            "skill_groups": len(full_skill_groups),
            "requires_skill": len(full_occ_skills),
            "requires_skill_essential": sum(1 for r in full_occ_skills if r["relationType"] == "essential"),
            "requires_skill_optional": sum(1 for r in full_occ_skills if r["relationType"] == "optional"),
            "related_skill": len(full_skill_rels),
            "broader_occ": len(full_occ_broader),
            "broader_skill": len(full_skill_broader),
        },
        "ict": {
            "occupations": len(ict_occs),
            "skills": len(ict_skills),
            "isco_groups": len(needed_isco_uris),
            "skill_groups": len(needed_sg_uris),
            "requires_skill": len(ict_req_skills),
            "requires_skill_essential": sum(1 for r in ict_req_skills if r["relationType"] == "essential"),
            "requires_skill_optional": sum(1 for r in ict_req_skills if r["relationType"] == "optional"),
            "related_skill_internal": len(ict_rel_skills),
            "broader_occ": len(ict_occ_broader),
            "broader_skill": len(ict_skill_broader),
        },
    }
    (args.out_dir / "audit_summary.json").write_text(
        json.dumps(summary, indent=2), encoding="utf-8"
    )
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
