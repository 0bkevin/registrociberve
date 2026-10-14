-- An omitted finding must remain unknown for future incident writes.
-- Existing values are corrected individually through the reviewed data audit.
ALTER TABLE "incident_impacts"
	ALTER COLUMN "service_disrupted" DROP DEFAULT;
