CREATE TABLE IF NOT EXISTS "record_translations" (
	"id" text PRIMARY KEY NOT NULL,
	"record_type" text NOT NULL,
	"record_id" text NOT NULL,
	"field_name" text NOT NULL,
	"source_locale" text DEFAULT 'es' NOT NULL,
	"target_locale" text NOT NULL,
	"source_hash" text NOT NULL,
	"source_text" text NOT NULL,
	"translated_text" text NOT NULL,
	"provider" text DEFAULT 'generaltranslation' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "record_translations_current_key" UNIQUE("record_type","record_id","field_name","source_locale","target_locale")
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "record_translations_lookup_idx" ON "record_translations" USING btree ("record_type","record_id","target_locale");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "record_translations_source_hash_idx" ON "record_translations" USING btree ("source_hash");
