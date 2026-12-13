// ============================================================================
// Stage 2: ESCO v1.2.1 Property Graph Schema (Constraints & Indexes)
// ============================================================================

CREATE CONSTRAINT occupation_uri_unique IF NOT EXISTS
FOR (o:Occupation) REQUIRE o.uri IS UNIQUE;

CREATE CONSTRAINT skill_uri_unique IF NOT EXISTS
FOR (s:Skill) REQUIRE s.uri IS UNIQUE;

CREATE CONSTRAINT isco_group_uri_unique IF NOT EXISTS
FOR (g:ISCOGroup) REQUIRE g.uri IS UNIQUE;

CREATE CONSTRAINT skill_group_uri_unique IF NOT EXISTS
FOR (g:SkillGroup) REQUIRE g.uri IS UNIQUE;

CREATE INDEX occupation_label_idx IF NOT EXISTS
FOR (o:Occupation) ON (o.preferredLabel);

CREATE INDEX occupation_isco_idx IF NOT EXISTS
FOR (o:Occupation) ON (o.iscoGroup);

CREATE INDEX skill_label_idx IF NOT EXISTS
FOR (s:Skill) ON (s.preferredLabel);

CREATE INDEX skill_type_idx IF NOT EXISTS
FOR (s:Skill) ON (s.skillType);

CREATE INDEX isco_group_code_idx IF NOT EXISTS
FOR (g:ISCOGroup) ON (g.code);

CREATE INDEX skill_group_code_idx IF NOT EXISTS
FOR (g:SkillGroup) ON (g.code);
