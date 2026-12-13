// ============================================================================
// Stage 2: Skill, Weight, and RELATED_SKILL Integrity Verification
// ============================================================================

// 1. Skill node counts
MATCH (s:Skill) WITH count(s) AS totalSkill
MATCH (is:ICTSkill)
RETURN totalSkill, count(is) AS ictSkill;

// 2. REQUIRES_SKILL weight breakdown (essential 1.0 vs optional 0.5)
MATCH (:Occupation)-[r:REQUIRES_SKILL]->(:Skill)
WITH count(r) AS totalReq,
     sum(CASE WHEN r.relationType = 'essential' THEN 1 ELSE 0 END) AS fullEssential,
     sum(CASE WHEN r.relationType = 'optional' THEN 1 ELSE 0 END) AS fullOptional
RETURN totalReq, fullEssential, fullOptional;

// 3. RELATED_SKILL count
MATCH ()-[rs:RELATED_SKILL]->()
RETURN count(rs) AS relatedSkill;

// 4. Weight anomaly check (must be 0)
MATCH ()-[r:REQUIRES_SKILL]->()
WHERE r.weight IS NULL OR NOT r.weight IN [0.5, 1.0]
RETURN count(r) AS invalidWeightCount;
