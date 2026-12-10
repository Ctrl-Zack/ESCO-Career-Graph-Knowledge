#!/usr/bin/env python3
"""Cross-platform helper to run a Cypher script inside the Neo4j Docker container."""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Execute a .cypher file inside Neo4j Docker via cypher-shell."
    )
    parser.add_argument("cypher_file", type=Path, help="Path to the .cypher script to run.")
    parser.add_argument(
        "--container",
        default=os.environ.get("NEO4J_CONTAINER", "neo4j_fp_esco"),
        help="Docker container name (default: $NEO4J_CONTAINER or neo4j_fp_esco).",
    )
    parser.add_argument(
        "--user",
        default=os.environ.get("NEO4J_USER", "neo4j"),
        help="Neo4j username (default: $NEO4J_USER or neo4j).",
    )
    parser.add_argument(
        "--password",
        default=os.environ.get("NEO4J_PASSWORD", "password123"),
        help="Neo4j password (default: $NEO4J_PASSWORD or password123).",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    cypher_path: Path = args.cypher_file
    if not cypher_path.is_file():
        print(f"Cypher file not found: {cypher_path}", file=sys.stderr)
        return 1

    sql_text = cypher_path.read_text(encoding="utf-8")
    print(f"=== Running {cypher_path.name} on {args.container} ===", flush=True)

    cmd = [
        "docker",
        "exec",
        "-i",
        args.container,
        "cypher-shell",
        "-u",
        args.user,
        "-p",
        args.password,
        "--format",
        "plain",
    ]
    try:
        proc = subprocess.run(cmd, input=sql_text, encoding="utf-8", check=False)
    except FileNotFoundError:
        print("Error: 'docker' executable was not found in PATH.", file=sys.stderr)
        return 1
    return proc.returncode


if __name__ == "__main__":
    raise SystemExit(main())
