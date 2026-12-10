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

## Stage 0 Setup

### Prerequisites
- Docker and Docker Compose
- Python 3.10+ (stdlib only)

### Start Neo4j 5 with Graph Data Science
```bash
docker compose up -d
```

Neo4j Browser is available at `http://localhost:7474` (`neo4j` / `password123`).
