#!/usr/bin/env python3
"""Lightweight HTTP server and Neo4j query explorer for Stage 6 demo."""

from __future__ import annotations

import argparse
import json
import sys
import threading
import time
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import parse_qs, urlparse

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR / "scripts"))

from neo4j_client import Neo4jHttpClient  # noqa: E402


class CareerGraphService:
    """Deep module encapsulating the four ESCO Career Graph query workflows."""

    def __init__(self, client: Neo4jHttpClient, cache_ttl: float = 60.0) -> None:
        self._client = client
        self._cache_ttl = cache_ttl
        self._cache_lock = threading.Lock()
        self._health_cache: tuple[float, dict[str, Any]] | None = None
        self._metadata_cache: tuple[float, dict[str, Any]] | None = None

    def warm_cache(self) -> None:
        try:
            self.health()
            self.metadata()
        except Exception:
            pass

    def health(self) -> dict[str, Any]:
        now = time.monotonic()
        with self._cache_lock:
            if self._health_cache and (now - self._health_cache[0]) < self._cache_ttl:
                return self._health_cache[1]

        row = self._client.query(
            """
            MATCH (o:Occupation) WITH count(o) AS occ
            MATCH (io:ICTOccupation) WITH occ, count(io) AS ictOcc
            MATCH (is:ICTSkill)
            RETURN occ, ictOcc, count(is) AS ictSkill
            """
        )[0]
        result = {"status": "ok", **row}
        if row.get("occ", 0) > 0:
            with self._cache_lock:
                self._health_cache = (time.monotonic(), result)
        return result

    def metadata(self) -> dict[str, Any]:
        now = time.monotonic()
        with self._cache_lock:
            if self._metadata_cache and (now - self._metadata_cache[0]) < self._cache_ttl:
                return self._metadata_cache[1]

        occupations, skills = self._client.query_many(
            [
                (
                    """
                    MATCH (o:ICTOccupation)
                    RETURN o.preferredLabel AS label, o.code AS code,
                           coalesce(o.ictCommunityId, -1) AS communityId,
                           toInteger(coalesce(o.ictDegreeOut, 0)) AS skillCount
                    ORDER BY label ASC
                    """,
                    None,
                ),
                (
                    """
                    MATCH (s:ICTSkill)
                    RETURN s.preferredLabel AS label, s.skillType AS skillType,
                           toInteger(coalesce(s.ictDegreeIn, 0)) AS occReach
                    ORDER BY occReach DESC, label ASC
                    """,
                    None,
                ),
            ]
        )
        result = {"occupations": occupations, "skills": skills}
        if occupations:
            with self._cache_lock:
                self._metadata_cache = (time.monotonic(), result)
        return result

    def explore(self, occupation_label: str) -> dict[str, Any]:
        params = {"label": occupation_label}
        summary_rows, skills, chain_rows, similar = self._client.query_many(
            [
                (
                    """
                    MATCH (o:ICTOccupation)-[r:REQUIRES_SKILL]->(s:ICTSkill)
                    WHERE toLower(o.preferredLabel) = toLower($label)
                    RETURN o.preferredLabel AS occupation,
                           o.code AS iscoCode,
                           o.description AS description,
                           coalesce(o.ictCommunityId, -1) AS communityId,
                           round(coalesce(o.ictOccCloseness, 0.0), 4) AS closeness,
                           round(coalesce(o.ictOccBetweenness, 0.0), 2) AS betweenness,
                           count(s) AS totalSkills,
                           sum(CASE WHEN r.relationType = 'essential' THEN 1 ELSE 0 END) AS essentialCount,
                           sum(CASE WHEN r.relationType = 'optional' THEN 1 ELSE 0 END) AS optionalCount,
                           sum(r.weight) AS totalWeight
                    """,
                    params,
                ),
                (
                    """
                    MATCH (o:ICTOccupation)-[r:REQUIRES_SKILL]->(s:ICTSkill)
                    WHERE toLower(o.preferredLabel) = toLower($label)
                    RETURN s.preferredLabel AS skill,
                           s.skillType AS skillType,
                           s.reuseLevel AS reuseLevel,
                           r.relationType AS requirement,
                           r.weight AS weight
                    ORDER BY r.weight DESC, skill ASC
                    """,
                    params,
                ),
                (
                    """
                    MATCH path = (o:ICTOccupation)-[:BROADER_THAN*1..5]->(g:ISCOGroup)
                    WHERE toLower(o.preferredLabel) = toLower($label)
                    RETURN [n IN nodes(path) | coalesce(n.code, '') + ' ' + n.preferredLabel] AS chain
                    ORDER BY length(path) DESC
                    LIMIT 1
                    """,
                    params,
                ),
                (
                    """
                    MATCH (o1:ICTOccupation)-[:REQUIRES_SKILL]->(s1:ICTSkill)
                    WHERE toLower(o1.preferredLabel) = toLower($label)
                    WITH o1, collect(DISTINCT s1.uri) AS setA
                    MATCH (o1)-[:REQUIRES_SKILL]->(shared:ICTSkill)<-[:REQUIRES_SKILL]-(o2:ICTOccupation)
                    WHERE o1 <> o2
                    WITH setA, o2, count(DISTINCT shared) AS sharedCount
                    MATCH (o2)-[:REQUIRES_SKILL]->(s2:ICTSkill)
                    WITH o2, sharedCount, size(setA) AS sizeA, count(DISTINCT s2) AS sizeB
                    RETURN o2.preferredLabel AS occupation,
                           o2.code AS iscoCode,
                           sharedCount,
                           round(toFloat(sharedCount) / (sizeA + sizeB - sharedCount), 4) AS jaccard
                    ORDER BY sharedCount DESC, jaccard DESC
                    LIMIT 6
                    """,
                    params,
                ),
            ]
        )
        if not summary_rows:
            raise LookupError(f"Occupation not found: {occupation_label}")

        return {
            "summary": summary_rows[0],
            "hierarchy": chain_rows[0]["chain"] if chain_rows else [],
            "skills": skills,
            "similar": similar,
        }

    def recommend(self, skill_labels: list[str]) -> dict[str, Any]:
        if not skill_labels:
            raise ValueError("Provide at least one skill label.")
        rows = self._client.query(
            """
            MATCH (u:Skill) WHERE u.preferredLabel IN $skills
            WITH collect(DISTINCT u.uri) AS userUris
            MATCH (o:ICTOccupation)-[rAll:REQUIRES_SKILL]->(sAll:Skill)
            WITH userUris, o, sum(rAll.weight) AS totalW, count(DISTINCT sAll) AS totalS
            MATCH (o)-[r:REQUIRES_SKILL]->(s:Skill)
            WHERE s.uri IN userUris
            WITH o, totalW, totalS,
                 count(DISTINCT s) AS matchedCount,
                 sum(CASE WHEN r.relationType = 'essential' THEN 1 ELSE 0 END) AS essentialMatched,
                 sum(CASE WHEN r.relationType = 'optional' THEN 1 ELSE 0 END) AS optionalMatched,
                 sum(r.weight) AS weightedScore
            RETURN o.preferredLabel AS occupation,
                   o.code AS iscoCode,
                   matchedCount,
                   essentialMatched,
                   optionalMatched,
                   weightedScore,
                   round(weightedScore / totalW * 100, 2) AS weightedCoveragePct,
                   round(toFloat(matchedCount) / totalS * 100, 2) AS skillCoveragePct
            ORDER BY weightedScore DESC, weightedCoveragePct DESC, essentialMatched DESC, matchedCount DESC
            LIMIT 12
            """,
            {"skills": skill_labels},
        )
        return {"inputCount": len(skill_labels), "recommendations": rows}

    def gap(self, occupation_label: str, skill_labels: list[str]) -> dict[str, Any]:
        params = {"label": occupation_label, "skills": skill_labels}
        summary_rows, items = self._client.query_many(
            [
                (
                    """
                    MATCH (u:Skill) WHERE u.preferredLabel IN $skills
                    WITH collect(DISTINCT u.uri) AS userUris
                    MATCH (o:ICTOccupation)-[r:REQUIRES_SKILL]->(s:Skill)
                    WHERE toLower(o.preferredLabel) = toLower($label)
                    WITH o, count(s) AS totalRequired, sum(r.weight) AS totalWeight,
                         sum(CASE WHEN s.uri IN userUris THEN 1 ELSE 0 END) AS ownedCount,
                         sum(CASE WHEN NOT (s.uri IN userUris) AND r.relationType = 'essential' THEN 1 ELSE 0 END) AS missingEssential,
                         sum(CASE WHEN NOT (s.uri IN userUris) AND r.relationType = 'optional' THEN 1 ELSE 0 END) AS missingOptional,
                         sum(CASE WHEN s.uri IN userUris THEN r.weight ELSE 0.0 END) AS ownedWeight
                    RETURN o.preferredLabel AS targetOccupation,
                           o.code AS iscoCode,
                           totalRequired,
                           ownedCount,
                           missingEssential,
                           missingOptional,
                           round(toFloat(ownedCount) / totalRequired * 100, 2) AS skillCoveragePct,
                           round(ownedWeight / totalWeight * 100, 2) AS weightedCoveragePct
                    """,
                    params,
                ),
                (
                    """
                    MATCH (u:Skill) WHERE u.preferredLabel IN $skills
                    WITH collect(DISTINCT u.uri) AS userUris
                    MATCH (o:ICTOccupation)-[r:REQUIRES_SKILL]->(s:Skill)
                    WHERE toLower(o.preferredLabel) = toLower($label)
                    WITH s, r,
                         CASE WHEN s.uri IN userUris THEN 'OWNED' ELSE 'MISSING' END AS status
                    OPTIONAL MATCH (s)-[:RELATED_SKILL]-(rel:Skill)
                    RETURN s.preferredLabel AS skill,
                           s.skillType AS skillType,
                           r.relationType AS requirement,
                           r.weight AS weight,
                           status,
                           collect(DISTINCT rel.preferredLabel)[0..4] AS relatedSkills
                    ORDER BY status ASC, r.weight DESC, skill ASC
                    """,
                    params,
                ),
            ]
        )
        if not summary_rows:
            raise LookupError(f"Occupation not found: {occupation_label}")

        return {"summary": summary_rows[0], "items": items}

    def path(self, from_label: str, to_label: str) -> dict[str, Any]:
        if from_label.strip().lower() == to_label.strip().lower():
            raise ValueError("Origin and destination occupations must differ.")
        params = {"src": from_label, "dst": to_label}
        bridge, bipartite, graph_rows = self._client.query_many(
            [
                (
                    """
                    MATCH (o1:ICTOccupation)-[r1:REQUIRES_SKILL]->(s:ICTSkill)<-[r2:REQUIRES_SKILL]-(o2:ICTOccupation)
                    WHERE toLower(o1.preferredLabel) = toLower($src)
                      AND toLower(o2.preferredLabel) = toLower($dst)
                    RETURN o1.preferredLabel AS fromOccupation,
                           o2.preferredLabel AS toOccupation,
                           count(DISTINCT s) AS sharedSkills,
                           sum(CASE WHEN r1.relationType = 'essential' AND r2.relationType = 'essential' THEN 1 ELSE 0 END) AS bothEssential,
                           collect(DISTINCT {skill: s.preferredLabel, reqA: r1.relationType, reqB: r2.relationType})[0..12] AS sampleBridges
                    """,
                    params,
                ),
                (
                    """
                    MATCH (a:ICTOccupation), (b:ICTOccupation)
                    WHERE toLower(a.preferredLabel) = toLower($src)
                      AND toLower(b.preferredLabel) = toLower($dst)
                    MATCH p = shortestPath((a)-[:REQUIRES_SKILL|RELATED_SKILL*1..6]-(b))
                    RETURN [n IN nodes(p) | {label: n.preferredLabel, kind: labels(n)[0]}] AS nodes,
                           length(p) AS hops
                    """,
                    params,
                ),
                ("CALL gds.graph.list() YIELD graphName RETURN graphName", None),
            ]
        )
        if not bipartite:
            raise LookupError(f"No path found between {from_label} and {to_label}")

        gds_path: list[dict[str, Any]] = []
        existing = {r["graphName"] for r in graph_rows}
        if "ictOccMonopartite" in existing:
            gds_path = self._client.query(
                """
                MATCH (a:ICTOccupation), (b:ICTOccupation)
                WHERE toLower(a.preferredLabel) = toLower($src)
                  AND toLower(b.preferredLabel) = toLower($dst)
                CALL gds.shortestPath.dijkstra.stream('ictOccMonopartite', {
                  sourceNode: a,
                  targetNode: b,
                  relationshipWeightProperty: 'distance'
                })
                YIELD totalCost, nodeIds
                RETURN [nid IN nodeIds | gds.util.asNode(nid).preferredLabel] AS occupations,
                       round(totalCost, 4) AS inverseSharedDistance
                """,
                params,
            )

        return {
            "sharedSummary": bridge[0] if bridge else None,
            "bipartiteShortestPath": bipartite[0],
            "gdsWeightedPath": gds_path[0] if gds_path else None,
        }


def make_handler(service: CareerGraphService, html_path: Path) -> type[BaseHTTPRequestHandler]:
    html_bytes = html_path.read_bytes()

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, format: str, *args: Any) -> None:
            return

        def _send_bytes(self, status: int, content_type: str, body: bytes) -> None:
            try:
                self.send_response(status)
                self.send_header("Content-Type", content_type)
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
                return

        def _send_json(self, status: int, data: Any) -> None:
            body = json.dumps(data).encode("utf-8")
            self._send_bytes(status, "application/json; charset=utf-8", body)

        def _read_json(self) -> dict[str, Any]:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length) if length > 0 else b"{}"
            return json.loads(raw.decode("utf-8"))

        def do_GET(self) -> None:  # noqa: N802
            parsed = urlparse(self.path)
            qs = parse_qs(parsed.query)
            try:
                if parsed.path == "/":
                    self._send_bytes(HTTPStatus.OK, "text/html; charset=utf-8", html_bytes)
                elif parsed.path == "/api/health":
                    self._send_json(HTTPStatus.OK, service.health())
                elif parsed.path == "/api/metadata":
                    self._send_json(HTTPStatus.OK, service.metadata())
                elif parsed.path == "/api/explore":
                    occ = qs.get("occupation", ["software developer"])[0]
                    self._send_json(HTTPStatus.OK, service.explore(occ))
                elif parsed.path == "/api/path":
                    src = qs.get("from", ["software developer"])[0]
                    dst = qs.get("to", ["data scientist"])[0]
                    self._send_json(HTTPStatus.OK, service.path(src, dst))
                else:
                    self._send_json(HTTPStatus.NOT_FOUND, {"error": "Endpoint not found"})
            except ValueError as exc:
                self._send_json(HTTPStatus.BAD_REQUEST, {"error": str(exc)})
            except LookupError as exc:
                self._send_json(HTTPStatus.NOT_FOUND, {"error": str(exc)})
            except Exception as exc:
                self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})

        def do_POST(self) -> None:  # noqa: N802
            parsed = urlparse(self.path)
            try:
                body = self._read_json()
                if parsed.path == "/api/recommend":
                    skills = [str(s) for s in body.get("skills", [])]
                    self._send_json(HTTPStatus.OK, service.recommend(skills))
                elif parsed.path == "/api/gap":
                    occ = str(body.get("occupation", "software developer"))
                    skills = [str(s) for s in body.get("skills", [])]
                    self._send_json(HTTPStatus.OK, service.gap(occ, skills))
                else:
                    self._send_json(HTTPStatus.NOT_FOUND, {"error": "Endpoint not found"})
            except ValueError as exc:
                self._send_json(HTTPStatus.BAD_REQUEST, {"error": str(exc)})
            except LookupError as exc:
                self._send_json(HTTPStatus.NOT_FOUND, {"error": str(exc)})
            except Exception as exc:
                self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})

    return Handler


def main() -> None:
    parser = argparse.ArgumentParser(description="Run ESCO Career Knowledge Graph Explorer.")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument("--neo4j-url", default="http://127.0.0.1:7474")
    parser.add_argument("--neo4j-user", default="neo4j")
    parser.add_argument("--neo4j-password", default="password123")
    args = parser.parse_args()

    client = Neo4jHttpClient(args.neo4j_url, args.neo4j_user, args.neo4j_password)
    service = CareerGraphService(client)
    service.warm_cache()
    html_path = Path(__file__).resolve().parent / "index.html"
    server = ThreadingHTTPServer((args.host, args.port), make_handler(service, html_path))
    print(f"ESCO Career Explorer listening on http://{args.host}:{args.port}")
    server.serve_forever()


if __name__ == "__main__":
    main()
