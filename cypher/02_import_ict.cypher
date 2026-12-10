// ============================================================================
// Lightweight ICT Import: :Occupation:ICTOccupation & REQUIRES_SKILL
// ============================================================================

LOAD CSV WITH HEADERS FROM 'file:///ict/occupations.csv' AS row
MERGE (o:Occupation:ICTOccupation {uri: row.uri})
SET o.preferredLabel = row.preferredLabel,
    o.iscoGroup      = row.iscoGroup,
    o.code           = row.code,
    o.description    = row.description,
    o.isIct          = true;

LOAD CSV WITH HEADERS FROM 'file:///ict/requires_skill.csv' AS row
MATCH (o:Occupation {uri: row.occupationUri})
MATCH (s:Skill {uri: row.skillUri})
MERGE (o)-[r:REQUIRES_SKILL]->(s)
SET r.relationType = row.relationType,
    r.skillType    = row.skillType,
    r.weight       = toFloat(row.weight);
