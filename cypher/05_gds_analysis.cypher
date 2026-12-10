// ============================================================================
// Stage 4: Weighted Reverse Degree (ictWeightedReach) for Learning Priority
// Requires projection ictBipartiteDir from 05_gds_analysis
// ============================================================================

CALL gds.degree.write('ictBipartiteDir', {
  orientation: 'REVERSE',
  relationshipWeightProperty: 'weight',
  writeProperty: 'ictWeightedReach'
}) YIELD nodePropertiesWritten AS degSkillWeightWritten;

// Top 15 ICT skills ranked by weighted reach across ICT occupations
MATCH (s:ICTSkill)
RETURN s.preferredLabel AS skill,
       s.skillType AS skillType,
       toInteger(coalesce(s.ictDegreeIn, 0)) AS occCount,
       round(s.ictWeightedReach, 1) AS weightedReach
ORDER BY weightedReach DESC, skill ASC
LIMIT 15;
