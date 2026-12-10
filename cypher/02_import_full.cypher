// ============================================================================
// Stage 2: Import :Occupation (+ :ICTOccupation) & REQUIRES_SKILL Relationships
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
