// ============================================================================
// Stage 2: Full ESCO v1.2.1 Import with ICT Subgraph Labels (ISCO 25xx & 35xx)
// Loads 3,039 :Occupation (97 :ICTOccupation), 13,939 :Skill (1,158 :ICTSkill),
// 619 :ISCOGroup, 640 :SkillGroup, 126,051 REQUIRES_SKILL, 5,818 RELATED_SKILL,
// and 24,467 BROADER_THAN relationships.
// ============================================================================

// 1. :Occupation nodes (+ :ICTOccupation secondary label for ISCO 25xx & 35xx)
LOAD CSV WITH HEADERS FROM 'file:///full/occupations.csv' AS row
MERGE (o:Occupation {uri: row.uri})
SET o.preferredLabel = row.preferredLabel,
    o.iscoGroup      = row.iscoGroup,
    o.code           = row.code,
    o.description    = row.description,
    o.isIct          = (row.isIct = 'true')
FOREACH (_ IN CASE WHEN row.isIct = 'true' THEN [1] ELSE [] END |
  SET o:ICTOccupation
);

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

// 5. REQUIRES_SKILL relationships (weight 1.0 for essential, 0.5 for optional)
LOAD CSV WITH HEADERS FROM 'file:///full/requires_skill.csv' AS row
CALL {
  WITH row
  MATCH (o:Occupation {uri: row.occupationUri})
  MATCH (s:Skill {uri: row.skillUri})
  MERGE (o)-[r:REQUIRES_SKILL]->(s)
  SET r.relationType = row.relationType,
      r.skillType    = row.skillType,
      r.weight       = toFloat(row.weight)
} IN TRANSACTIONS OF 5000 ROWS;

// 6. RELATED_SKILL relationships
LOAD CSV WITH HEADERS FROM 'file:///full/related_skill.csv' AS row
CALL {
  WITH row
  MATCH (s1:Skill {uri: row.originalSkillUri})
  MATCH (s2:Skill {uri: row.relatedSkillUri})
  MERGE (s1)-[r:RELATED_SKILL {relationType: row.relationType}]->(s2)
} IN TRANSACTIONS OF 5000 ROWS;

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
