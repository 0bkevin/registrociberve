DROP INDEX IF EXISTS "incidents_status_idx";

ALTER TABLE "incidents" DROP COLUMN IF EXISTS "incident_status";

DROP TYPE IF EXISTS "incident_status";
