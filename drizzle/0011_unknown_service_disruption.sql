-- A missing impact finding is unknown, rather than a confirmed absence.
-- Preserve all existing values and the legacy default for omitted fields.
ALTER TABLE "incident_impacts"
	ALTER COLUMN "service_disrupted" DROP NOT NULL;
