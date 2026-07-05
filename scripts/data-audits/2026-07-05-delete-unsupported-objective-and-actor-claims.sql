-- Delete unsupported objective and actor claims after evidence review.
--
-- XV Censo and the unnamed telecom distributor should not remain as incidents
-- because the target-specific evidence is unavailable or not independently
-- verifiable. The Loser actor profile is also removed because there is no
-- public basis beyond the same unsupported forum claim.

BEGIN;

-- Cascades to incident_victims, incident_attackers, evidence sources,
-- date summaries, chronology events, impacts, and verification rows.
DELETE FROM incidents
WHERE id IN (
	'13zvXyiACOcQAHEBm5hxu', -- XV Censo / inaccessible X source
	'MDJ3cX7YaBioP7EzmEs-3' -- unnamed telecom distributor / unsupported Loser claim
);

-- Remove objective rows created/restored only for those unsupported claims.
DELETE FROM victims v
WHERE v.id IN (
	'XJHgjjNITa3gDkD7YTU0R',
	'iygkJi5GGqqz4fTIQ2YvF'
)
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims iv
		WHERE iv.victim_id = v.id
	);

-- Remove the unsupported actor profile only if it is no longer referenced.
DELETE FROM attackers a
WHERE a.id = 'x5X3783_qCKnhvPojwwCR'
	AND lower(coalesce(a.name, '')) = 'loser'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_attackers ia
		WHERE ia.attacker_id = a.id
	);

COMMIT;
