// ============================================================================
// Stage 3: Four-Feature Cypher Queries (ICT Subgraph & Full Scale)
// ============================================================================
:param targetOccupationLabel => 'software developer';
:param targetOccupationUri => 'http://data.europa.eu/esco/occupation/f2b15a0e-e65a-438a-affb-29b9d50b77d1';
:param targetOccupationUriB => 'http://data.europa.eu/esco/occupation/c40a2919-48a9-40ea-b506-1f34f693496d';
:param userSkillLabels => ['computer programming', 'SQL', 'Python (computer programming)', 'ICT debugging tools', 'use software design patterns'];

// ----------------------------------------------------------------------------
// FEATURE 1 (Naufaldi): Career Exploration & ISCO Hierarchy
// ----------------------------------------------------------------------------

// Query 1A: Required skills for a target occupation ordered from essential to optional
MATCH (o:Occupation)-[r:REQUIRES_SKILL]->(s:Skill)
WHERE toLower(o.preferredLabel) = toLower($targetOccupationLabel)
RETURN o.preferredLabel AS occupation,
       o.code AS iscoCode,
       s.preferredLabel AS skill,
       s.skillType AS skillType,
       s.reuseLevel AS reuseLevel,
       r.relationType AS requirement,
       r.weight AS weight
ORDER BY r.weight DESC, s.preferredLabel ASC
LIMIT 25;

// Query 1B: Competency summary statistics for a target occupation
MATCH (o:Occupation)-[r:REQUIRES_SKILL]->(s:Skill)
WHERE toLower(o.preferredLabel) = toLower($targetOccupationLabel)
RETURN o.preferredLabel AS occupation,
       o.code AS iscoCode,
       count(s) AS totalSkills,
       sum(CASE WHEN r.relationType = 'essential' THEN 1 ELSE 0 END) AS essentialCount,
       sum(CASE WHEN r.relationType = 'optional' THEN 1 ELSE 0 END) AS optionalCount,
       sum(r.weight) AS totalWeight;

// Query 1C: Upward BROADER_THAN taxonomy traversal to parent ISCOGroup nodes
MATCH path = (o:Occupation)-[:BROADER_THAN*1..5]->(g:ISCOGroup)
WHERE toLower(o.preferredLabel) = toLower($targetOccupationLabel)
RETURN o.preferredLabel AS occupation,
       [n IN nodes(path) | coalesce(n.code, '') + ' ' + n.preferredLabel] AS hierarchyChain
ORDER BY length(path) DESC
LIMIT 1;

// ----------------------------------------------------------------------------
// FEATURE 2 (Farikh): Weighted Career Recommendation & Career Similarity
// ----------------------------------------------------------------------------

// Query 2A: Weighted ICT career recommendations with Weighted Coverage
MATCH (u:Skill)
WHERE u.preferredLabel IN $userSkillLabels
WITH collect(DISTINCT u.uri) AS userSkillUris
MATCH (o:ICTOccupation)-[rAll:REQUIRES_SKILL]->(sAll:Skill)
WITH userSkillUris, o,
     sum(rAll.weight) AS totalRequiredWeight,
     count(DISTINCT sAll) AS totalRequiredSkills
MATCH (o)-[r:REQUIRES_SKILL]->(s:Skill)
WHERE s.uri IN userSkillUris
WITH o, totalRequiredWeight, totalRequiredSkills,
     count(DISTINCT s) AS matchedCount,
     sum(CASE WHEN r.relationType = 'essential' THEN 1 ELSE 0 END) AS essentialMatched,
     sum(CASE WHEN r.relationType = 'optional' THEN 1 ELSE 0 END) AS optionalMatched,
     sum(r.weight) AS weightedScore
RETURN o.preferredLabel AS occupation,
       o.code AS iscoCode,
       matchedCount,
       essentialMatched,
       optionalMatched,
       weightedScore,
       round(weightedScore / totalRequiredWeight * 100, 2) AS weightedCoveragePct,
       round(toFloat(matchedCount) / totalRequiredSkills * 100, 2) AS skillCoveragePct
ORDER BY weightedScore DESC, weightedCoveragePct DESC, essentialMatched DESC, matchedCount DESC
LIMIT 10;

// Query 2B: Similar ICT occupations ranked by shared skills and Jaccard similarity
MATCH (o1:Occupation {uri: $targetOccupationUri})-[:REQUIRES_SKILL]->(s1:Skill)
WITH o1, collect(DISTINCT s1.uri) AS setA
MATCH (o1)-[:REQUIRES_SKILL]->(shared:Skill)<-[:REQUIRES_SKILL]-(o2:ICTOccupation)
WHERE o1 <> o2
WITH o1, setA, o2, count(DISTINCT shared) AS sharedCount
MATCH (o2)-[:REQUIRES_SKILL]->(s2:Skill)
WITH o2, sharedCount, size(setA) AS sizeA, count(DISTINCT s2) AS sizeB
RETURN o2.preferredLabel AS similarOccupation,
       o2.code AS iscoCode,
       sharedCount,
       sizeB AS targetTotalSkills,
       round(toFloat(sharedCount) / (sizeA + sizeB - sharedCount), 4) AS jaccardSimilarity
ORDER BY sharedCount DESC, jaccardSimilarity DESC
LIMIT 10;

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

// ----------------------------------------------------------------------------
// FEATURE 4 (Naufaldi): Career Path Exploration (Multi-Hop Cypher Traversal)
// ----------------------------------------------------------------------------

// Query 4A: Shared bridge skills between two ICT occupations
MATCH (o1:Occupation {uri: $targetOccupationUri})-[r1:REQUIRES_SKILL]->(s:Skill)
      <-[r2:REQUIRES_SKILL]-(o2:Occupation {uri: $targetOccupationUriB})
RETURN o1.preferredLabel AS fromOccupation,
       o2.preferredLabel AS toOccupation,
       count(DISTINCT s) AS sharedSkills,
       sum(CASE WHEN r1.relationType = 'essential' AND r2.relationType = 'essential' THEN 1 ELSE 0 END) AS bothEssential,
       collect(DISTINCT CASE WHEN r1.relationType = 'essential' AND r2.relationType = 'essential' THEN s.preferredLabel END)[0..10] AS sampleCoreBridges;

// Query 4B: Conceptual shortestPath traversal through Skill and RELATED_SKILL nodes
MATCH (start:Occupation), (goal:Occupation)
WHERE toLower(start.preferredLabel) = 'ict network engineer'
  AND toLower(goal.preferredLabel) = 'cyber incident responder'
MATCH path = shortestPath((start)-[:REQUIRES_SKILL|RELATED_SKILL*1..6]-(goal))
RETURN [n IN nodes(path) | labels(n)[0] + ': ' + n.preferredLabel] AS careerPath,
       length(path) AS hops;
