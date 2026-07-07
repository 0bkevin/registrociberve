BEGIN;

-- Manual follow-up for batch 037.

UPDATE incident_victims
SET
	incident_victim_role = 'direct_victim',
	updated_at = now()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa'
	AND victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

UPDATE incident_impacts
SET
	exfiltration_claimed = CASE incident_id WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN true ELSE false END,
	exfiltration_confirmed = CASE incident_id WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN true ELSE NULL END,
	impact_description = CASE incident_id
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'Rocio San Miguel''s Twitter account was taken over; CBS/AP reports personal photos/documents and threats appeared on the N33 feed. Exact date is represented by the campaign reference date because the public source does not give a precise takeover timestamp.'
		ELSE impact_description || ' No victim-specific public source confirms that private material was copied or published for this individual record.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
);

UPDATE incident_impacts
SET
	exfiltration_confirmed = true,
	updated_at = now()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

COMMIT;
