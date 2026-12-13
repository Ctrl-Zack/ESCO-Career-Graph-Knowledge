# ESCO Career Knowledge Graph & Skill Gap Analysis

A career path recommendation and skill gap analysis system built with **ESCO v1.2.1**, **Neo4j 5**, and **Neo4j Graph Data Science (GDS)**. Developed for the Knowledge-Based Systems Engineering (RSBP) course at the Department of Informatics, Institut Teknologi Sepuluh Nopember (ITS), Surabaya (2026).

- **Course Lecturer:** Dr. Ir. Adhatus Solichah A., S.Kom., M.Sc.

## Team Roles (Knowledge-Based Engineering Lifecycle)

All three members execute all four KBE phases (Acquisition, Representation, Inference, Evaluation) on their assigned modules, while designing the graph schema and running integration checks together:

| Member | Student ID | Module Focus | Core Responsibilities |
|---|---|---|---|
| **Farikh Muhammad Fauzan** | `5025241135` | Career Recommendation & Similarity | Weighted `REQUIRES_SKILL` scoring, Weighted Coverage, Jaccard `nodeSimilarity`, Louvain clustering, and `Precision@K` evaluation |
| **Muhammad Zaky Zein** | `5025241148` | Skill Gap Analysis | `essential` (`1.0`) vs `optional` (`0.5`) modeling, `RELATED_SKILL` graph links, `OWNED`/`MISSING` partitioning, and Skill Coverage |
| **Naufaldi Faqih Abimanyu** | `5025241184` | Career Exploration & Pathfinding | `BROADER_THAN` taxonomy (`:ISCOGroup`, `:SkillGroup`), bipartite and monopartite GDS projections, centrality metrics, PageRank, density, and Dijkstra paths |

## Integrated Modules on `main`

- **Data Preparation (`scripts/prepare_esco_csv.py`):** Full ESCO v1.2.1 (`data/full/`) and ICT subgraph (`data/ict/`, ISCO `25xx` & `35xx`) CSVs with URI deduplication and `data/audit_summary.json`.
- **Neo4j Schema & Cypher (`cypher/`):** Schema constraints/indexes, full & ICT imports, integrity verification, 4-feature parameterized queries, 8 Neo4j GDS metrics/projections, and browser visualization queries.
- **Interactive Career Explorer (`app/server.py`, `app/index.html`):** Zero-dependency HTTP API and 4-tab web UI covering Career Exploration, Recommendation, Skill Gap, and Career Path.

## Quick Start

```bash
docker compose up -d
python3 scripts/run_cypher.py cypher/01_schema.cypher
python3 scripts/run_cypher.py cypher/02_import_full.cypher
python3 scripts/run_cypher.py cypher/03_verify_integrity.cypher
python3 scripts/run_cypher.py cypher/04_queries_4_features.cypher
python3 scripts/run_cypher.py cypher/05_gds_analysis.cypher
python3 app/server.py --port 8080
```
