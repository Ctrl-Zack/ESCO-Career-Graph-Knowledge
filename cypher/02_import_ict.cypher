// ============================================================================
// Lightweight ICT Import: :ISCOGroup, :SkillGroup & BROADER_THAN
// ============================================================================

LOAD CSV WITH HEADERS FROM 'file:///ict/isco_groups.csv' AS row
MERGE (g:ISCOGroup {uri: row.uri})
SET g.code           = row.code,
    g.preferredLabel = row.preferredLabel,
    g.description    = row.description;

LOAD CSV WITH HEADERS FROM 'file:///ict/skill_groups.csv' AS row
MERGE (g:SkillGroup {uri: row.uri})
SET g.code           = row.code,
    g.preferredLabel = row.preferredLabel,
    g.description    = row.description;

LOAD CSV WITH HEADERS FROM 'file:///ict/broader_occ.csv' AS row
MATCH (child {uri: row.conceptUri})
WHERE child:Occupation OR child:ISCOGroup
MATCH (parent {uri: row.broaderUri})
WHERE parent:Occupation OR parent:ISCOGroup
MERGE (child)-[:BROADER_THAN {sourcePillar: row.sourcePillar}]->(parent);

LOAD CSV WITH HEADERS FROM 'file:///ict/broader_skill.csv' AS row
MATCH (child {uri: row.conceptUri})
WHERE child:Skill OR child:SkillGroup
MATCH (parent {uri: row.broaderUri})
WHERE parent:Skill OR parent:SkillGroup
MERGE (child)-[:BROADER_THAN {sourcePillar: row.sourcePillar}]->(parent);
