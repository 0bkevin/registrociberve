ALTER TABLE "record_translations" DROP CONSTRAINT IF EXISTS "record_translations_current_key";
--> statement-breakpoint
DO $$ BEGIN
	IF to_regclass('public.record_translations') IS NOT NULL
		AND NOT EXISTS (
			SELECT 1
			FROM pg_constraint constraint_item
			WHERE constraint_item.conname = 'record_translations_source_key'
				AND constraint_item.conrelid = 'public.record_translations'::regclass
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
DO $$ BEGIN
	IF to_regclass('public.incident_classifications') IS NOT NULL
		AND to_regclass('public.incident_vectors') IS NOT NULL THEN
		LOCK TABLE "incident_classifications", "incident_vectors" IN SHARE ROW EXCLUSIVE MODE;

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

		EXECUTE 'CREATE UNIQUE INDEX IF NOT EXISTS "incident_classifications_one_primary_idx"
			ON "incident_classifications" USING btree ("incident_id")
			WHERE "is_primary" IS TRUE';
		EXECUTE 'CREATE UNIQUE INDEX IF NOT EXISTS "incident_vectors_one_primary_idx"
			ON "incident_vectors" USING btree ("incident_id")
			WHERE "is_primary" IS TRUE';
	END IF;
END $$;
