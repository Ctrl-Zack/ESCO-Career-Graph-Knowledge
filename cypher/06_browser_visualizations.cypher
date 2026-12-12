// ============================================================================
// Stage 6: Neo4j Browser Visualization Query (Louvain Communities)
// ============================================================================

// Viz 3: Louvain community summary across the 97 ICT occupations
MATCH (o:ICTOccupation)
WHERE o.ictCommunityId IS NOT NULL
RETURN o.ictCommunityId AS communityId,
       count(o) AS size,
       collect(o.preferredLabel) AS occupations
ORDER BY size DESC;
