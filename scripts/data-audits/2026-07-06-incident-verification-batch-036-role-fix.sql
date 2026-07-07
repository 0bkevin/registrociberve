BEGIN;

-- Manual follow-up for batch 036.
-- CANTV is an infrastructure provider in the 2016 link-level DDoS, but the
-- 2014 record is a direct defacement of CANTV's public website.
UPDATE incident_victims
SET
	incident_victim_role = 'direct_victim',
	updated_at = now()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy'
	AND victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

COMMIT;
