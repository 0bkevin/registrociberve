-- Follow-up normalization from the second-pass objective validation.
--
-- These are incident snapshot fields that should match canonical objective
-- ownership/type after the stricter weak-record audit.

BEGIN;

UPDATE incident_victims
SET organization_type = 'private', updated_at = now()
WHERE incident_id = 'xOkfzaH2hlJhkrEkMEFh0'
	AND victim_id = 'xJ89vYJmJLiKewdJO8w0n';

UPDATE incident_victims
SET organization_type = 'state_owned', updated_at = now()
WHERE victim_id IN (
	'SF6KfTQnbzsarbJqyjkdO',
	'FUg9wssg_sJRY05J61XmR',
	'kWR0mlmfl-xjOwKdnCLkl',
	'fwnlnmNSaYOuL2jNg_nnm'
);

UPDATE incident_victims
SET organization_type = 'private', updated_at = now()
WHERE victim_id = 'zbhFx5cUEjNR6rLfhpEoM';

UPDATE incident_victims
SET sector = 'health_care', updated_at = now()
WHERE incident_id = 'u7ljGln6-R5Ofk7VVcVJG'
	AND victim_id = 'vRaGs9DJfgTb4aVvagPvQ';

COMMIT;
