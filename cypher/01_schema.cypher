// ============================================================================
// Stage 2: Taxonomy Group Schema (Constraints & Indexes)
// ============================================================================

CREATE CONSTRAINT isco_group_uri_unique IF NOT EXISTS
FOR (g:ISCOGroup) REQUIRE g.uri IS UNIQUE;

CREATE CONSTRAINT skill_group_uri_unique IF NOT EXISTS
FOR (g:SkillGroup) REQUIRE g.uri IS UNIQUE;

CREATE INDEX isco_group_code_idx IF NOT EXISTS
FOR (g:ISCOGroup) ON (g.code);

CREATE INDEX skill_group_code_idx IF NOT EXISTS
FOR (g:SkillGroup) ON (g.code);
