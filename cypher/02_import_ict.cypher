// ============================================================================
// Lightweight Alternative Import: ICT Subgraph Only (ISCO 25xx & 35xx)
// Loads 97 :Occupation (:ICTOccupation), 1,158 :Skill (:ICTSkill),
// 23 :ISCOGroup, 278 :SkillGroup, and 5,959 REQUIRES_SKILL relationships.
// ============================================================================

LOAD CSV WITH HEADERS FROM 'file:///ict/occupations.csv' AS row
MERGE (o:Occupation:ICTOccupation {uri: row.uri})
SET o.preferredLabel = row.preferredLabel,
    o.iscoGroup      = row.iscoGroup,
    o.code           = row.code,
    o.description    = row.description,
    o.isIct          = true;

LOAD CSV WITH HEADERS FROM 'file:///ict/skills.csv' AS row
MERGE (s:Skill:ICTSkill {uri: row.uri})
SET s.preferredLabel = row.preferredLabel,
    s.skillType      = row.skillType,
    s.reuseLevel     = row.reuseLevel,
    s.description    = row.description,
    s.inIctSubgraph  = true;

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

LOAD CSV WITH HEADERS FROM 'file:///ict/requires_skill.csv' AS row
MATCH (o:Occupation {uri: row.occupationUri})
MATCH (s:Skill {uri: row.skillUri})
MERGE (o)-[r:REQUIRES_SKILL]->(s)
SET r.relationType = row.relationType,
    r.skillType    = row.skillType,
    r.weight       = toFloat(row.weight);

LOAD CSV WITH HEADERS FROM 'file:///ict/related_skill.csv' AS row
MATCH (s1:Skill {uri: row.originalSkillUri})
MATCH (s2:Skill {uri: row.relatedSkillUri})
MERGE (s1)-[r:RELATED_SKILL {relationType: row.relationType}]->(s2);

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
