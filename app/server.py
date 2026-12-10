#!/usr/bin/env python3
"""Lightweight HTTP server for Skill Gap Analysis module."""

from __future__ import annotations

import argparse
import json
import sys
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR / "scripts"))

from neo4j_client import Neo4jHttpClient  # noqa: E402


class CareerGraphService:
    """Service encapsulating Skill Gap Analysis queries over Neo4j."""

    def __init__(self, client: Neo4jHttpClient) -> None:
        self._client = client

    def gap(self, occupation_label: str, skill_labels: list[str]) -> dict[str, Any]:
        summary_rows = self._client.query(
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
            {"label": occupation_label, "skills": skill_labels},
        )
        if not summary_rows:
            raise LookupError(f"Occupation not found: {occupation_label}")

        items = self._client.query(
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
            {"label": occupation_label, "skills": skill_labels},
        )
        return {"summary": summary_rows[0], "items": items}


def make_handler(service: CareerGraphService, html_path: Path) -> type[BaseHTTPRequestHandler]:
    html_bytes = html_path.read_bytes()

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, format: str, *args: Any) -> None:
            return

        def _send_json(self, status: int, data: Any) -> None:
            body = json.dumps(data).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def _read_json(self) -> dict[str, Any]:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length) if length > 0 else b"{}"
            return json.loads(raw.decode("utf-8"))

        def do_GET(self) -> None:  # noqa: N802
            parsed = urlparse(self.path)
            if parsed.path == "/":
                self.send_response(HTTPStatus.OK)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(html_bytes)))
                self.end_headers()
                self.wfile.write(html_bytes)
            else:
                self._send_json(HTTPStatus.NOT_FOUND, {"error": "Endpoint not found"})

        def do_POST(self) -> None:  # noqa: N802
            parsed = urlparse(self.path)
            try:
                body = self._read_json()
                if parsed.path == "/api/gap":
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
    parser = argparse.ArgumentParser(description="Run ESCO Skill Gap Explorer.")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument("--neo4j-url", default="http://localhost:7474")
    parser.add_argument("--neo4j-user", default="neo4j")
    parser.add_argument("--neo4j-password", default="password123")
    args = parser.parse_args()

    client = Neo4jHttpClient(args.neo4j_url, args.neo4j_user, args.neo4j_password)
    service = CareerGraphService(client)
    html_path = Path(__file__).resolve().parent / "index.html"
    server = ThreadingHTTPServer((args.host, args.port), make_handler(service, html_path))
    print(f"ESCO Skill Gap Explorer listening on http://{args.host}:{args.port}")
    server.serve_forever()


if __name__ == "__main__":
    main()
