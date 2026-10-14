-- An unidentified target does not establish whether it provides a public service.
-- Preserve existing findings while allowing an explicit unknown target property.
ALTER TABLE "victims"
	ALTER COLUMN "public_service" DROP NOT NULL,
	ALTER COLUMN "public_service" DROP DEFAULT;
ALTER TABLE "incident_victims"
	ALTER COLUMN "public_service" DROP NOT NULL,
	ALTER COLUMN "public_service" DROP DEFAULT;
