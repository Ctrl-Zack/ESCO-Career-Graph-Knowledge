// ============================================================================
// Stage 6: Neo4j Browser & Bloom Graph Visualization Queries
// Designed for interactive graph canvas exploration at http://localhost:7474
// ============================================================================

// Viz 1: Software Developer ego-network (24 essential skills + ISCO parent chain)
MATCH p1 = (o:ICTOccupation {preferredLabel: 'software developer'})-[r:REQUIRES_SKILL {relationType: 'essential'}]->(s:ICTSkill)
OPTIONAL MATCH p2 = (o)-[:BROADER_THAN*1..3]->(g:ISCOGroup)
RETURN p1, p2;

// Viz 2: Shared essential skills bridge between software developer and web developer
MATCH p = (o1:ICTOccupation {preferredLabel: 'software developer'})-[r1:REQUIRES_SKILL {relationType: 'essential'}]->(s:ICTSkill)<-[r2:REQUIRES_SKILL {relationType: 'essential'}]-(o2:ICTOccupation {preferredLabel: 'web developer'})
RETURN p;

// Viz 3: Louvain community summary across the 97 ICT occupations
MATCH (o:ICTOccupation)
WHERE o.ictCommunityId IS NOT NULL
RETURN o.ictCommunityId AS communityId,
       count(o) AS size,
       collect(o.preferredLabel) AS occupations
ORDER BY size DESC;

// Viz 4: Multi-hop conceptual path from ICT network engineer to cyber incident responder
MATCH p = shortestPath(
  (a:ICTOccupation {preferredLabel: 'ICT network engineer'})-[:REQUIRES_SKILL|RELATED_SKILL*1..6]-(b:ICTOccupation {preferredLabel: 'cyber incident responder'})
)
RETURN p;

// Viz 5: Sample ICT subgraph (150 relationships across top-degree skills)
MATCH p = (o:ICTOccupation)-[r:REQUIRES_SKILL {relationType: 'essential'}]->(s:ICTSkill)
WHERE s.ictDegreeIn >= 15
RETURN p
LIMIT 150;
