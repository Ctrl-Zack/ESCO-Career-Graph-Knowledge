// ============================================================================
// Stage 2: Import :Skill (+ :ICTSkill) & RELATED_SKILL Relationships
// ============================================================================

// 2. :Skill nodes (+ :ICTSkill secondary label for 1,158 ICT skills)
LOAD CSV WITH HEADERS FROM 'file:///full/skills.csv' AS row
MERGE (s:Skill {uri: row.uri})
SET s.preferredLabel = row.preferredLabel,
    s.skillType      = row.skillType,
    s.reuseLevel     = row.reuseLevel,
    s.description    = row.description,
    s.inIctSubgraph  = (row.inIctSubgraph = 'true')
FOREACH (_ IN CASE WHEN row.inIctSubgraph = 'true' THEN [1] ELSE [] END |
  SET s:ICTSkill
);

// 6. RELATED_SKILL relationships
LOAD CSV WITH HEADERS FROM 'file:///full/related_skill.csv' AS row
CALL {
  WITH row
  MATCH (s1:Skill {uri: row.originalSkillUri})
  MATCH (s2:Skill {uri: row.relatedSkillUri})
  MERGE (s1)-[r:RELATED_SKILL {relationType: row.relationType}]->(s2)
} IN TRANSACTIONS OF 5000 ROWS;
