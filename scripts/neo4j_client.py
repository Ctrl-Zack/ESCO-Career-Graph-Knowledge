#!/usr/bin/env python3
"""Minimal Neo4j Transactional HTTP Cypher API client using Python stdlib."""

from __future__ import annotations

import base64
import json
import urllib.error
import urllib.request
from typing import Any


class Neo4jHttpClient:
    """Adapter over Neo4j /db/neo4j/tx/commit HTTP endpoint."""

    def __init__(self, url: str = "http://localhost:7474", user: str = "neo4j", password: str = "password123") -> None:
        self._endpoint = f"{url.rstrip('/')}/db/neo4j/tx/commit"
        token = base64.b64encode(f"{user}:{password}".encode("utf-8")).decode("ascii")
        self._headers = {
            "Authorization": f"Basic {token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
        }

    def query(self, statement: str, parameters: dict[str, Any] | None = None) -> list[dict[str, Any]]:
        payload = json.dumps(
            {"statements": [{"statement": statement, "parameters": parameters or {}}]}
        ).encode("utf-8")
        req = urllib.request.Request(self._endpoint, data=payload, headers=self._headers, method="POST")
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                body = json.loads(resp.read().decode("utf-8"))
        except urllib.error.URLError as exc:
            raise RuntimeError(f"Neo4j HTTP request failed at {self._endpoint}: {exc}") from exc

        if body.get("errors"):
            raise RuntimeError(f"Cypher error: {body['errors']}")

        result = body["results"][0]
        columns = result["columns"]
        return [dict(zip(columns, item["row"])) for item in result["data"]]
