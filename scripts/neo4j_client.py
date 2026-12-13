#!/usr/bin/env python3
"""Minimal Neo4j Transactional HTTP Cypher API client using Python stdlib."""

from __future__ import annotations

import base64
import http.client
import json
import threading
from typing import Any
from urllib.parse import urlparse


class Neo4jHttpClient:
    """Thread-local keep-alive adapter over Neo4j /db/neo4j/tx/commit HTTP endpoint."""

    def __init__(self, url: str = "http://127.0.0.1:7474", user: str = "neo4j", password: str = "password123") -> None:
        parsed = urlparse(url.rstrip("/"))
        host = parsed.hostname or "127.0.0.1"
        if host.lower() == "localhost":
            host = "127.0.0.1"
        self._scheme = (parsed.scheme or "http").lower()
        self._host = host
        self._port = parsed.port or (443 if self._scheme == "https" else 7474)
        base_path = parsed.path.rstrip("/")
        self._path = f"{base_path}/db/neo4j/tx/commit"
        self._endpoint = f"{self._scheme}://{self._host}:{self._port}{self._path}"
        token = base64.b64encode(f"{user}:{password}".encode("utf-8")).decode("ascii")
        self._headers = {
            "Authorization": f"Basic {token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "Connection": "keep-alive",
        }
        self._local = threading.local()

    def _get_connection(self) -> http.client.HTTPConnection:
        conn = getattr(self._local, "conn", None)
        if conn is None:
            cls = http.client.HTTPSConnection if self._scheme == "https" else http.client.HTTPConnection
            conn = cls(self._host, self._port, timeout=60)
            self._local.conn = conn
        return conn

    def _reset_connection(self) -> None:
        conn = getattr(self._local, "conn", None)
        if conn is not None:
            try:
                conn.close()
            except OSError:
                pass
            self._local.conn = None

    def query_many(self, statements: list[tuple[str, dict[str, Any] | None]]) -> list[list[dict[str, Any]]]:
        if not statements:
            return []
        payload = json.dumps(
            {
                "statements": [
                    {"statement": stmt, "parameters": params or {}}
                    for stmt, params in statements
                ]
            }
        ).encode("utf-8")

        last_exc: Exception | None = None
        for attempt in range(2):
            conn = self._get_connection()
            try:
                conn.request("POST", self._path, body=payload, headers=self._headers)
                resp = conn.getresponse()
                raw = resp.read()
                if resp.status >= 400:
                    raise RuntimeError(
                        f"Neo4j HTTP {resp.status} at {self._endpoint}: {raw.decode('utf-8', 'replace')}"
                    )
                body = json.loads(raw.decode("utf-8"))
                break
            except (http.client.HTTPException, BrokenPipeError, ConnectionResetError, ConnectionAbortedError, OSError) as exc:
                self._reset_connection()
                last_exc = exc
                if attempt == 0:
                    continue
                raise RuntimeError(f"Neo4j HTTP request failed at {self._endpoint}: {exc}") from exc
        else:
            raise RuntimeError(f"Neo4j HTTP request failed at {self._endpoint}: {last_exc}")

        if body.get("errors"):
            raise RuntimeError(f"Cypher error: {body['errors']}")

        out: list[list[dict[str, Any]]] = []
        for result in body["results"]:
            columns = result["columns"]
            out.append([dict(zip(columns, item["row"])) for item in result["data"]])
        return out

    def query(self, statement: str, parameters: dict[str, Any] | None = None) -> list[dict[str, Any]]:
        return self.query_many([(statement, parameters)])[0]
