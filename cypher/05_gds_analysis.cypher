// ============================================================================
// Stage 4: GDS Louvain Community Detection & Jaccard Node Similarity
// Requires projections ictOccMonopartite and ictBipartiteDir from 05_gds_analysis
// ============================================================================

// ----------------------------------------------------------------------------
// 6. METRIC 6: LOUVAIN COMMUNITY DETECTION (Monopartite ICT Occupations)
// ----------------------------------------------------------------------------
CALL gds.louvain.write('ictOccMonopartite', {
  relationshipWeightProperty: 'weightedShared',
  writeProperty: 'ictCommunityId',
  includeIntermediateCommunities: false
}) YIELD communityCount, modularity, modularities;

MATCH (o:ICTOccupation)
WHERE o.ictCommunityId IS NOT NULL
WITH o.ictCommunityId AS communityId,
     count(o) AS memberCount,
     collect(o.preferredLabel)[0..8] AS sampleMembers
RETURN communityId,
       memberCount,
       sampleMembers
ORDER BY memberCount DESC;

// ----------------------------------------------------------------------------
// 7. METRIC 7: NODE SIMILARITY / JACCARD (Bipartite ICT)
// ----------------------------------------------------------------------------

// 7A. Top 10 most similar ICT occupation pairs (unweighted Jaccard)
CALL gds.nodeSimilarity.stream('ictBipartiteDir', {topK: 3, similarityCutoff: 0.4})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS o1, gds.util.asNode(node2) AS o2, similarity
WHERE o1.uri < o2.uri
RETURN o1.preferredLabel AS occupationA,
       o2.preferredLabel AS occupationB,
       round(similarity, 4) AS jaccardSimilarity
ORDER BY jaccardSimilarity DESC
LIMIT 10;

// 7B. Top 5 occupations most similar to software developer
CALL gds.nodeSimilarity.stream('ictBipartiteDir', {topK: 10})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS o1, gds.util.asNode(node2) AS o2, similarity
WHERE toLower(o1.preferredLabel) = 'software developer'
RETURN o1.preferredLabel AS sourceOccupation,
       o2.preferredLabel AS similarOccupation,
       o2.code AS iscoCode,
       round(similarity, 4) AS gdsJaccardSimilarity
ORDER BY gdsJaccardSimilarity DESC
LIMIT 5;
