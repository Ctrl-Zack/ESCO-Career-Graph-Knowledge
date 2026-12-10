// ============================================================================
// Lightweight ICT Import: :Skill:ICTSkill & RELATED_SKILL
// ============================================================================

LOAD CSV WITH HEADERS FROM 'file:///ict/skills.csv' AS row
MERGE (s:Skill:ICTSkill {uri: row.uri})
SET s.preferredLabel = row.preferredLabel,
    s.skillType      = row.skillType,
    s.reuseLevel     = row.reuseLevel,
    s.description    = row.description,
    s.inIctSubgraph  = true;

LOAD CSV WITH HEADERS FROM 'file:///ict/related_skill.csv' AS row
MATCH (s1:Skill {uri: row.originalSkillUri})
MATCH (s2:Skill {uri: row.relatedSkillUri})
MERGE (s1)-[r:RELATED_SKILL {relationType: row.relationType}]->(s2);
