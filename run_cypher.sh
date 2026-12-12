#!/usr/bin/env bash
set -euo pipefail

CYPHER_FILE="${1:-}"
CONTAINER="${NEO4J_CONTAINER:-neo4j_fp_esco}"
NEO4J_USER="${NEO4J_USER:-neo4j}"
NEO4J_PASSWORD="${NEO4J_PASSWORD:-password123}"

if [[ -z "$CYPHER_FILE" ]]; then
  echo "Usage: $0 <path-to-file.cypher>" >&2
  exit 1
fi

if [[ ! -r "$CYPHER_FILE" ]]; then
  echo "Cypher file not found: $CYPHER_FILE" >&2
  exit 1
fi

echo "=== Running $(basename "$CYPHER_FILE") on $CONTAINER ==="
docker exec -i "$CONTAINER" cypher-shell -u "$NEO4J_USER" -p "$NEO4J_PASSWORD" --format plain < "$CYPHER_FILE"
