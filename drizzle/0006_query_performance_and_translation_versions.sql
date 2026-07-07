CREATE EXTENSION IF NOT EXISTS pg_trgm;
--> statement-breakpoint
ALTER TABLE "record_translations" DROP CONSTRAINT IF EXISTS "record_translations_current_key";
--> statement-breakpoint
DO $$ BEGIN
	IF NOT EXISTS (
		SELECT 1
		FROM pg_constraint
		WHERE conname = 'record_translations_source_key'
	) THEN
		ALTER TABLE "record_translations"
			ADD CONSTRAINT "record_translations_source_key"
			UNIQUE (
				"record_type",
				"record_id",
				"field_name",
				"source_locale",
				"target_locale",
				"source_hash"
			);
	END IF;
END $$;
--> statement-breakpoint
WITH ranked AS (
	SELECT
		"id",
		row_number() OVER (
			PARTITION BY "incident_id"
			ORDER BY "created_at" ASC, "id" ASC
		) AS rn
	FROM "incident_classifications"
	WHERE "is_primary" IS TRUE
)
UPDATE "incident_classifications" item
SET "is_primary" = false, "updated_at" = now()
FROM ranked
WHERE item."id" = ranked."id"
	AND ranked.rn > 1;
--> statement-breakpoint
WITH ranked AS (
	SELECT
		"id",
		row_number() OVER (
			PARTITION BY "incident_id"
			ORDER BY "created_at" ASC, "id" ASC
		) AS rn
	FROM "incident_vectors"
	WHERE "is_primary" IS TRUE
)
UPDATE "incident_vectors" item
SET "is_primary" = false, "updated_at" = now()
FROM ranked
WHERE item."id" = ranked."id"
	AND ranked.rn > 1;
--> statement-breakpoint
CREATE UNIQUE INDEX IF NOT EXISTS "incident_classifications_one_primary_idx"
	ON "incident_classifications" USING btree ("incident_id")
	WHERE "is_primary" IS TRUE;
--> statement-breakpoint
CREATE UNIQUE INDEX IF NOT EXISTS "incident_vectors_one_primary_idx"
	ON "incident_vectors" USING btree ("incident_id")
	WHERE "is_primary" IS TRUE;
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_classifications_source_idx"
	ON "incident_classifications" USING btree ("source_id");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_vectors_source_idx"
	ON "incident_vectors" USING btree ("source_id");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_victims_victim_idx"
	ON "incident_victims" USING btree ("victim_id", "incident_id");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_attackers_attacker_idx"
	ON "incident_attackers" USING btree ("attacker_id", "incident_id");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_attackers_name_idx"
	ON "incident_attackers" USING btree ("name");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_attackers_claim_source_idx"
	ON "incident_attackers" USING btree ("claim_source_id");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_date_summaries_canonical_date_idx"
	ON "incident_date_summaries" USING btree (
		(COALESCE("primary_timeline_date", "attacker_claimed_at", "publicly_reported_at"))
	);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incidents_search_trgm_idx"
	ON "incidents" USING gin (
		(COALESCE("title", '') || ' ' || COALESCE("description", '')) gin_trgm_ops
	);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "victims_search_trgm_idx"
	ON "victims" USING gin (
		(
			COALESCE("name", '') || ' ' ||
			COALESCE("domain", '') || ' ' ||
			COALESCE("industry", '')
		) gin_trgm_ops
	);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_victims_search_trgm_idx"
	ON "incident_victims" USING gin (
		(
			COALESCE("name", '') || ' ' ||
			COALESCE("industry", '')
		) gin_trgm_ops
	);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "attackers_search_trgm_idx"
	ON "attackers" USING gin (
		(
			COALESCE("name", '') || ' ' ||
			COALESCE("profile_summary", '')
		) gin_trgm_ops
	);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_attackers_search_trgm_idx"
	ON "incident_attackers" USING gin (
		(
			COALESCE("name", '') || ' ' ||
			COALESCE("observed_summary", '')
		) gin_trgm_ops
	);
