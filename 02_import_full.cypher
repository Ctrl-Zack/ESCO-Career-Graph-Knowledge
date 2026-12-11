// ============================================================================
// Stage 2: Import :ISCOGroup, :SkillGroup & BROADER_THAN Hierarchies
// ============================================================================

// 3. :ISCOGroup nodes
LOAD CSV WITH HEADERS FROM 'file:///full/isco_groups.csv' AS row
MERGE (g:ISCOGroup {uri: row.uri})
SET g.code           = row.code,
    g.preferredLabel = row.preferredLabel,
    g.description    = row.description;

// 4. :SkillGroup nodes
LOAD CSV WITH HEADERS FROM 'file:///full/skill_groups.csv' AS row
MERGE (g:SkillGroup {uri: row.uri})
SET g.code           = row.code,
    g.preferredLabel = row.preferredLabel,
    g.description    = row.description;

// 7. BROADER_THAN hierarchy relationships (occupation & ISCO pillar)
LOAD CSV WITH HEADERS FROM 'file:///full/broader_occ.csv' AS row
CALL {
  WITH row
  MATCH (child {uri: row.conceptUri})
  WHERE child:Occupation OR child:ISCOGroup
  MATCH (parent {uri: row.broaderUri})
  WHERE parent:Occupation OR parent:ISCOGroup
  MERGE (child)-[r:BROADER_THAN {sourcePillar: row.sourcePillar}]->(parent)
} IN TRANSACTIONS OF 5000 ROWS;

// 8. BROADER_THAN hierarchy relationships (skill & SkillGroup pillar)
LOAD CSV WITH HEADERS FROM 'file:///full/broader_skill.csv' AS row
CALL {
  WITH row
  MATCH (child {uri: row.conceptUri})
  WHERE child:Skill OR child:SkillGroup
  MATCH (parent {uri: row.broaderUri})
  WHERE parent:Skill OR parent:SkillGroup
  MERGE (child)-[r:BROADER_THAN {sourcePillar: row.sourcePillar}]->(parent)
} IN TRANSACTIONS OF 5000 ROWS;
