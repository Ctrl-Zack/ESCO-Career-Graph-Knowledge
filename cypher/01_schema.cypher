// ============================================================================
// Stage 2: Occupation Schema (Constraints & Indexes)
// ============================================================================

CREATE CONSTRAINT occupation_uri_unique IF NOT EXISTS
FOR (o:Occupation) REQUIRE o.uri IS UNIQUE;

CREATE INDEX occupation_label_idx IF NOT EXISTS
FOR (o:Occupation) ON (o.preferredLabel);

CREATE INDEX occupation_isco_idx IF NOT EXISTS
FOR (o:Occupation) ON (o.iscoGroup);
