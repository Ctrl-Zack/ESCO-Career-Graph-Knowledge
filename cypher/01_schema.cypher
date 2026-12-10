// ============================================================================
// Stage 2: Skill Schema (Constraints & Indexes)
// ============================================================================

CREATE CONSTRAINT skill_uri_unique IF NOT EXISTS
FOR (s:Skill) REQUIRE s.uri IS UNIQUE;

CREATE INDEX skill_label_idx IF NOT EXISTS
FOR (s:Skill) ON (s.preferredLabel);

CREATE INDEX skill_type_idx IF NOT EXISTS
FOR (s:Skill) ON (s.skillType);
