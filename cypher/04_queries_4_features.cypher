// ============================================================================
// Stage 3: Skill Gap Analysis & Related Skill Queries
// ============================================================================
:param targetOccupationLabel => 'software developer';
:param targetOccupationUri => 'http://data.europa.eu/esco/occupation/f2b15a0e-e65a-438a-affb-29b9d50b77d1';
:param targetOccupationUriB => 'http://data.europa.eu/esco/occupation/c40a2919-48a9-40ea-b506-1f34f693496d';
:param userSkillLabels => ['computer programming', 'SQL', 'Python (computer programming)', 'ICT debugging tools', 'use software design patterns'];

// ----------------------------------------------------------------------------
// FEATURE 3 (Zaky): Skill Gap Analysis & Related Skill Recommendation
// ----------------------------------------------------------------------------

// Query 3A: Prioritized skill gap breakdown (OWNED vs MISSING) with related skills
MATCH (u:Skill)
WHERE u.preferredLabel IN $userSkillLabels
WITH collect(DISTINCT u.uri) AS userSkillUris
MATCH (o:Occupation {uri: $targetOccupationUri})-[r:REQUIRES_SKILL]->(s:Skill)
WITH o, s, r,
     CASE WHEN s.uri IN userSkillUris THEN 'OWNED' ELSE 'MISSING' END AS status
OPTIONAL MATCH (s)-[:RELATED_SKILL]-(rel:Skill)
RETURN s.preferredLabel AS skill,
       s.skillType AS skillType,
       r.relationType AS requirement,
       r.weight AS weight,
       status,
       collect(DISTINCT rel.preferredLabel)[0..5] AS relatedSkills
ORDER BY status ASC, r.weight DESC, skill ASC
LIMIT 30;

// Query 3B: Skill Coverage and Weighted Coverage summary
MATCH (u:Skill)
WHERE u.preferredLabel IN $userSkillLabels
WITH collect(DISTINCT u.uri) AS userSkillUris
MATCH (o:Occupation {uri: $targetOccupationUri})-[r:REQUIRES_SKILL]->(s:Skill)
WITH o,
     count(s) AS totalRequired,
     sum(r.weight) AS totalWeight,
     sum(CASE WHEN s.uri IN userSkillUris THEN 1 ELSE 0 END) AS ownedCount,
     sum(CASE WHEN NOT (s.uri IN userSkillUris) AND r.relationType = 'essential' THEN 1 ELSE 0 END) AS missingEssential,
     sum(CASE WHEN NOT (s.uri IN userSkillUris) AND r.relationType = 'optional' THEN 1 ELSE 0 END) AS missingOptional,
     sum(CASE WHEN s.uri IN userSkillUris THEN r.weight ELSE 0.0 END) AS ownedWeight
RETURN o.preferredLabel AS targetOccupation,
       totalRequired,
       ownedCount,
       missingEssential,
       missingOptional,
       round(toFloat(ownedCount) / totalRequired * 100, 2) AS skillCoveragePct,
       round(ownedWeight / totalWeight * 100, 2) AS weightedCoveragePct;
