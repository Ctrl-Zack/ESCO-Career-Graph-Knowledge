// ============================================================================
// Stage 3: Career Exploration & Career Path Exploration Cypher Queries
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
