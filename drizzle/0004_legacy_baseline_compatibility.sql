CREATE OR REPLACE FUNCTION "__migration_create_enum_if_missing"(type_name text, labels text[])
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
	quoted_labels text;
BEGIN
	IF to_regtype(format('public.%I', type_name)) IS NULL THEN
		SELECT string_agg(quote_literal(label), ', ')
		INTO quoted_labels
		FROM unnest(labels) AS items(label);

		EXECUTE format('CREATE TYPE %I AS ENUM (%s)', type_name, quoted_labels);
	END IF;
END $$;
--> statement-breakpoint
CREATE OR REPLACE FUNCTION "__migration_rename_table_if_exists"(old_name text, new_name text)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
	IF to_regclass(format('public.%I', old_name)) IS NOT NULL
		AND to_regclass(format('public.%I', new_name)) IS NULL THEN
		EXECUTE format('ALTER TABLE %I RENAME TO %I', old_name, new_name);
	END IF;
END $$;
--> statement-breakpoint
CREATE OR REPLACE FUNCTION "__migration_rename_column_if_exists"(table_name text, old_name text, new_name text)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
	IF EXISTS (
		SELECT 1
		FROM information_schema.columns AS cols
		WHERE cols.table_schema = 'public'
			AND cols.table_name = "__migration_rename_column_if_exists".table_name
			AND cols.column_name = old_name
	)
		AND NOT EXISTS (
			SELECT 1
			FROM information_schema.columns AS cols
			WHERE cols.table_schema = 'public'
				AND cols.table_name = "__migration_rename_column_if_exists".table_name
				AND cols.column_name = new_name
		) THEN
		EXECUTE format('ALTER TABLE %I RENAME COLUMN %I TO %I', table_name, old_name, new_name);
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (
		SELECT 1
		FROM information_schema.columns
		WHERE table_schema = 'public'
			AND table_name = 'incidents'
			AND column_name = 'incident_type'
	) THEN
		PERFORM "__migration_create_enum_if_missing"('incident_type', ARRAY[
			'ransomware',
			'data_breach',
			'defacement',
			'phishing',
			'ddos',
			'malware',
			'credential_leak',
			'account_takeover',
			'supply_chain',
			'vulnerability_exploitation',
			'service_disruption',
			'other',
			'unknown'
		]);
		PERFORM "__migration_create_enum_if_missing"('impact_level', ARRAY['critical', 'high', 'medium', 'low', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('incident_status', ARRAY['suspected', 'active', 'contained', 'resolved', 'disputed', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('verification_status', ARRAY['verified', 'partially_verified', 'unverified', 'disputed', 'retracted', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('actor_type', ARRAY['ransomware_group', 'cybercriminal', 'hacktivist', 'state_actor', 'insider', 'other', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('incident_role', ARRAY['claimed_actor', 'attributed_actor', 'suspected_actor', 'facilitator', 'other', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('event_type', ARRAY['discovery', 'compromise', 'exfiltration', 'publication', 'claim', 'disclosure', 'remediation', 'update', 'other', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('source_category', ARRAY['official_statement', 'media_report', 'threat_actor_claim', 'security_research', 'public_record', 'social_media', 'archive', 'other', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('evidence_purpose', ARRAY['primary', 'corroborating', 'context', 'contradiction', 'attribution', 'impact', 'timeline', 'other', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('confidence_level', ARRAY['low', 'medium', 'high', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('victim_risk_rating', ARRAY['critical', 'high', 'medium', 'low', 'unknown']);
		PERFORM "__migration_create_enum_if_missing"('victim_sector', ARRAY[
			'communication_services',
			'consumer_discretionary',
			'consumer_staples',
			'education',
			'energy',
			'financials',
			'government',
			'health_care',
			'industrials',
			'information_technology',
			'materials',
			'other',
			'utilities',
			'unknown'
		]);
		PERFORM "__migration_create_enum_if_missing"('organization_type', ARRAY['government', 'non_profit', 'private', 'public', 'state_owned', 'unknown']);
	END IF;
END $$;
--> statement-breakpoint
SELECT "__migration_rename_table_if_exists"('incident_timelines', 'incident_date_summaries');
--> statement-breakpoint
SELECT "__migration_rename_table_if_exists"('incident_timeline_events', 'incident_chronology_events');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_date_summaries', 'first_public_report_date', 'publicly_reported_at');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_date_summaries', 'actor_claim_date', 'attacker_claimed_at');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_date_summaries', 'best_estimated_incident_date', 'primary_timeline_date');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_chronology_events', 'event_order', 'sequence');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_chronology_events', 'event_date', 'occurred_at');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'source_order', 'display_order');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'publisher_site', 'publisher_name');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'source_type', 'source_category');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'evidence_role', 'evidence_purpose');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'certainty', 'confidence_level');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'supports', 'supported_claims');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'uncertainty_reason', 'uncertainty_explanation');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_evidence_sources', 'why_it_matches', 'relevance_explanation');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'data_exfiltration_claimed', 'exfiltration_claimed');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'data_exfiltration_confirmed', 'exfiltration_confirmed');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'affected_systems', 'affected_system_types');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'compromised_information', 'exposed_data_types');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'data_formats', 'exposed_file_types');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'leaked_record_count', 'exposed_record_count');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'affected_people_count', 'affected_person_count');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'victim_risk_level', 'victim_risk_rating');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_impacts', 'impact_summary', 'impact_description');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('victims', 'sector', 'entity_sector');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_verifications', 'official_statement_exists', 'has_official_statement');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_verifications', 'best_source_url', 'strongest_source_url');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_verifications', 'missing_evidence', 'missing_evidence_items');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_verifications', 'ambiguities_conflicts', 'conflicting_evidence_items');
--> statement-breakpoint
SELECT "__migration_rename_column_if_exists"('incident_verifications', 'review_notes', 'analyst_notes');
--> statement-breakpoint
ALTER TABLE "incident_evidence_sources" ADD COLUMN IF NOT EXISTS "archived_url" text;
--> statement-breakpoint
ALTER TABLE "incident_evidence_sources" ADD COLUMN IF NOT EXISTS "language" text;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN IF NOT EXISTS "service_disrupted" boolean DEFAULT false NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN IF NOT EXISTS "estimated_downtime_hours" integer;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN IF NOT EXISTS "financial_impact" numeric(14, 2);
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN IF NOT EXISTS "financial_impact_currency" text;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN IF NOT EXISTS "cve_ids" jsonb DEFAULT '[]'::jsonb NOT NULL;
--> statement-breakpoint
ALTER TABLE "victims" ADD COLUMN IF NOT EXISTS "social_links" jsonb DEFAULT '[]'::jsonb NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_verifications" ADD COLUMN IF NOT EXISTS "verified_at" timestamp with time zone;
--> statement-breakpoint
ALTER TABLE "incident_verifications" ADD COLUMN IF NOT EXISTS "verified_by" text;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incidents' AND column_name = 'incident_type') THEN
		ALTER TABLE "incidents" ALTER COLUMN "incident_type" TYPE "incident_type" USING (
			CASE
				WHEN "incident_type"::text = ANY (ARRAY['ransomware','data_breach','defacement','phishing','ddos','malware','credential_leak','account_takeover','supply_chain','vulnerability_exploitation','service_disruption','other','unknown']) THEN "incident_type"::text
				ELSE 'other'
			END
		)::incident_type;
		ALTER TABLE "incidents" ALTER COLUMN "impact_level" TYPE "impact_level" USING (
			CASE
				WHEN "impact_level"::text = ANY (ARRAY['critical','high','medium','low','unknown']) THEN "impact_level"::text
				ELSE 'unknown'
			END
		)::impact_level;
		ALTER TABLE "incidents" ALTER COLUMN "incident_status" TYPE "incident_status" USING (
			CASE
				WHEN "incident_status"::text = ANY (ARRAY['suspected','active','contained','resolved','disputed','unknown']) THEN "incident_status"::text
				ELSE 'unknown'
			END
		)::incident_status;
		ALTER TABLE "incidents" ALTER COLUMN "verification_status" TYPE "verification_status" USING (
			CASE
				WHEN "verification_status"::text = ANY (ARRAY['verified','partially_verified','unverified','disputed','retracted','unknown']) THEN "verification_status"::text
				ELSE 'unknown'
			END
		)::verification_status;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'attackers' AND column_name = 'actor_type')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'attackers' AND column_name = 'actor_type') <> 'actor_type' THEN
		ALTER TABLE "attackers" ALTER COLUMN "actor_type" TYPE "actor_type" USING (
			CASE
				WHEN "actor_type"::text = ANY (ARRAY['ransomware_group','cybercriminal','hacktivist','state_actor','insider','other','unknown']) THEN "actor_type"::text
				ELSE 'unknown'
			END
		)::actor_type;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_attackers' AND column_name = 'incident_role')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_attackers' AND column_name = 'incident_role') <> 'incident_role' THEN
		ALTER TABLE "incident_attackers" ALTER COLUMN "incident_role" TYPE "incident_role" USING (
			CASE
				WHEN "incident_role"::text = ANY (ARRAY['claimed_actor','attributed_actor','suspected_actor','facilitator','other','unknown']) THEN "incident_role"::text
				ELSE 'unknown'
			END
		)::incident_role;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_chronology_events' AND column_name = 'event_type')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_chronology_events' AND column_name = 'event_type') <> 'event_type' THEN
		ALTER TABLE "incident_chronology_events" ALTER COLUMN "event_type" TYPE "event_type" USING (
			CASE
				WHEN "event_type"::text = ANY (ARRAY['discovery','compromise','exfiltration','publication','claim','disclosure','remediation','update','other','unknown']) THEN "event_type"::text
				ELSE 'unknown'
			END
		)::event_type;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_evidence_sources' AND column_name = 'source_category')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_evidence_sources' AND column_name = 'source_category') <> 'source_category' THEN
		ALTER TABLE "incident_evidence_sources" ALTER COLUMN "source_category" TYPE "source_category" USING (
			CASE
				WHEN "source_category"::text = ANY (ARRAY['official_statement','media_report','threat_actor_claim','security_research','public_record','social_media','archive','other','unknown']) THEN "source_category"::text
				ELSE 'unknown'
			END
		)::source_category;
		ALTER TABLE "incident_evidence_sources" ALTER COLUMN "evidence_purpose" TYPE "evidence_purpose" USING (
			CASE
				WHEN "evidence_purpose"::text = ANY (ARRAY['primary','corroborating','context','contradiction','attribution','impact','timeline','other','unknown']) THEN "evidence_purpose"::text
				ELSE 'unknown'
			END
		)::evidence_purpose;
		ALTER TABLE "incident_evidence_sources" ALTER COLUMN "confidence_level" TYPE "confidence_level" USING (
			CASE
				WHEN "confidence_level"::text = ANY (ARRAY['low','medium','high','unknown']) THEN "confidence_level"::text
				ELSE 'unknown'
			END
		)::confidence_level;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_impacts' AND column_name = 'victim_risk_rating')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_impacts' AND column_name = 'victim_risk_rating') <> 'victim_risk_rating' THEN
		ALTER TABLE "incident_impacts" ALTER COLUMN "victim_risk_rating" TYPE "victim_risk_rating" USING (
			CASE
				WHEN "victim_risk_rating"::text = ANY (ARRAY['critical','high','medium','low','unknown']) THEN "victim_risk_rating"::text
				ELSE 'unknown'
			END
		)::victim_risk_rating;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'victims' AND column_name = 'entity_sector')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'victims' AND column_name = 'entity_sector') <> 'victim_sector' THEN
		ALTER TABLE "victims" ALTER COLUMN "entity_sector" TYPE "victim_sector" USING (
			CASE
				WHEN "entity_sector"::text = ANY (ARRAY['communication_services','consumer_discretionary','consumer_staples','education','energy','financials','government','health_care','industrials','information_technology','materials','other','utilities','unknown']) THEN "entity_sector"::text
				ELSE 'unknown'
			END
		)::victim_sector;
		ALTER TABLE "victims" ALTER COLUMN "organization_type" TYPE "organization_type" USING (
			CASE
				WHEN "organization_type"::text = ANY (ARRAY['government','non_profit','private','public','state_owned','unknown']) THEN "organization_type"::text
				ELSE 'unknown'
			END
		)::organization_type;
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_victims' AND column_name = 'sector')
		AND (SELECT udt_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_victims' AND column_name = 'sector') <> 'victim_sector' THEN
		ALTER TABLE "incident_victims" ALTER COLUMN "sector" TYPE "victim_sector" USING (
			CASE
				WHEN "sector"::text = ANY (ARRAY['communication_services','consumer_discretionary','consumer_staples','education','energy','financials','government','health_care','industrials','information_technology','materials','other','utilities','unknown']) THEN "sector"::text
				ELSE 'unknown'
			END
		)::victim_sector;
		ALTER TABLE "incident_victims" ALTER COLUMN "organization_type" TYPE "organization_type" USING (
			CASE
				WHEN "organization_type"::text = ANY (ARRAY['government','non_profit','private','public','state_owned','unknown']) THEN "organization_type"::text
				ELSE 'unknown'
			END
		)::organization_type;
	END IF;
END $$;
--> statement-breakpoint
DROP INDEX IF EXISTS "incident_timelines_best_date_idx";
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "incident_date_summaries_primary_date_idx"
	ON "incident_date_summaries" USING btree ("primary_timeline_date");
--> statement-breakpoint
ALTER TABLE "incident_evidence_sources" DROP CONSTRAINT IF EXISTS "incident_evidence_sources_incident_id_source_order_key";
--> statement-breakpoint
DO $$ BEGIN
	IF NOT EXISTS (
		SELECT 1
		FROM pg_constraint
		WHERE conname = 'incident_evidence_sources_incident_id_display_order_key'
	) THEN
		ALTER TABLE "incident_evidence_sources"
			ADD CONSTRAINT "incident_evidence_sources_incident_id_display_order_key"
			UNIQUE ("incident_id", "display_order");
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (
		SELECT 1
		FROM pg_constraint
		WHERE conname = 'incident_timeline_events_incident_id_event_order_key'
	) THEN
		ALTER TABLE "incident_chronology_events"
			RENAME CONSTRAINT "incident_timeline_events_incident_id_event_order_key"
			TO "incident_chronology_events_incident_id_sequence_key";
	END IF;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_victims' AND column_name = 'victim_id')
		AND NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'incident_victims_incident_id_victim_id_pk') THEN
		DELETE FROM "incident_victims" WHERE "victim_id" IS NULL;
		ALTER TABLE "incident_victims" DROP CONSTRAINT IF EXISTS "incident_victims_pkey";
		ALTER TABLE "incident_victims" ALTER COLUMN "victim_id" SET NOT NULL;
		ALTER TABLE "incident_victims" DROP CONSTRAINT IF EXISTS "incident_victims_victim_id_victims_id_fk";
		ALTER TABLE "incident_victims"
			ADD CONSTRAINT "incident_victims_victim_id_victims_id_fk"
			FOREIGN KEY ("victim_id") REFERENCES "public"."victims"("id") ON DELETE cascade ON UPDATE no action;
		ALTER TABLE "incident_victims"
			ADD CONSTRAINT "incident_victims_incident_id_victim_id_pk"
			PRIMARY KEY ("incident_id", "victim_id");
	END IF;
EXCEPTION
	WHEN duplicate_table OR duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'incident_attackers' AND column_name = 'attacker_id')
		AND NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'incident_attackers_incident_id_attacker_id_pk') THEN
		DELETE FROM "incident_attackers" WHERE "attacker_id" IS NULL;
		ALTER TABLE "incident_attackers" DROP CONSTRAINT IF EXISTS "incident_attackers_pkey";
		ALTER TABLE "incident_attackers" ALTER COLUMN "attacker_id" SET NOT NULL;
		ALTER TABLE "incident_attackers" DROP CONSTRAINT IF EXISTS "incident_attackers_attacker_id_attackers_id_fk";
		ALTER TABLE "incident_attackers"
			ADD CONSTRAINT "incident_attackers_attacker_id_attackers_id_fk"
			FOREIGN KEY ("attacker_id") REFERENCES "public"."attackers"("id") ON DELETE cascade ON UPDATE no action;
		ALTER TABLE "incident_attackers"
			ADD CONSTRAINT "incident_attackers_incident_id_attacker_id_pk"
			PRIMARY KEY ("incident_id", "attacker_id");
	END IF;
EXCEPTION
	WHEN duplicate_table OR duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DROP FUNCTION "__migration_rename_column_if_exists"(text, text, text);
--> statement-breakpoint
DROP FUNCTION "__migration_rename_table_if_exists"(text, text);
--> statement-breakpoint
DROP FUNCTION "__migration_create_enum_if_missing"(text, text[]);
