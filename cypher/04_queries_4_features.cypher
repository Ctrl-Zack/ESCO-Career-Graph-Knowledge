// ============================================================================
// Stage 3: Career Recommendation & Career Similarity Queries
// ============================================================================
:param targetOccupationLabel => 'software developer';
:param targetOccupationUri => 'http://data.europa.eu/esco/occupation/f2b15a0e-e65a-438a-affb-29b9d50b77d1';
:param targetOccupationUriB => 'http://data.europa.eu/esco/occupation/c40a2919-48a9-40ea-b506-1f34f693496d';
:param userSkillLabels => ['computer programming', 'SQL', 'Python (computer programming)', 'ICT debugging tools', 'use software design patterns'];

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
