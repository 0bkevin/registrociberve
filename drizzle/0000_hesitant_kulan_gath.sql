CREATE TABLE "attackers" (
	"id" text PRIMARY KEY NOT NULL,
	"name" text,
	"aliases" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"actor_type" text,
	"profile_summary" text,
	"known_malware_types" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"known_malware_families" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"known_variants" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"known_attack_vectors" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_attackers" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"attacker_id" text,
	"name" text,
	"aliases" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"incident_role" text,
	"observed_summary" text,
	"observed_malware_type" text,
	"observed_malware_family" text,
	"observed_variant" text,
	"observed_attack_vector" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_evidence_sources" (
	"id" text PRIMARY KEY NOT NULL,
	"incident_id" text NOT NULL,
	"source_order" integer NOT NULL,
	"url" text,
	"title" text,
	"publisher_site" text,
	"published_at" date,
	"published_at_raw" text,
	"accessed_at" timestamp with time zone,
	"accessed_at_raw" text,
	"source_type" text,
	"evidence_role" text,
	"certainty" text,
	"news_scope" text,
	"supports" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"traceability" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"uncertainty_reason" text,
	"why_it_matches" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "incident_evidence_sources_incident_id_source_order_key" UNIQUE("incident_id","source_order")
);
--> statement-breakpoint
CREATE TABLE "incident_impacts" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"data_exfiltration_claimed" boolean,
	"data_exfiltration_confirmed" boolean,
	"data_leak_confirmed" boolean,
	"contains_payment_data" boolean,
	"contains_personal_data" boolean,
	"contains_credentials" boolean,
	"affected_systems" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"compromised_information" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"data_formats" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"leaked_record_count" integer,
	"affected_people_count" integer,
	"victim_risk_level" text,
	"impact_summary" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_timeline_events" (
	"id" text PRIMARY KEY NOT NULL,
	"incident_id" text NOT NULL,
	"event_order" integer NOT NULL,
	"event_date" date,
	"event_date_raw" text,
	"event_type" text,
	"description" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "incident_timeline_events_incident_id_event_order_key" UNIQUE("incident_id","event_order")
);
--> statement-breakpoint
CREATE TABLE "incident_timelines" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"probable_start_date" date,
	"first_public_report_date" date,
	"actor_claim_date" date,
	"ransom_deadline" date,
	"official_statement_date" date,
	"best_estimated_incident_date" date,
	"best_estimated_incident_date_confidence" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_verifications" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"official_statement_exists" boolean,
	"best_source_url" text,
	"missing_evidence" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"ambiguities_conflicts" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"review_notes" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"review_recommendation" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_victims" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"victim_id" text,
	"name" text,
	"website_url" text,
	"domain" text,
	"sector" text,
	"industry" text,
	"organization_type" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incidents" (
	"id" text PRIMARY KEY NOT NULL,
	"title" text NOT NULL,
	"description" text,
	"incident_type" text NOT NULL,
	"impact_level" text,
	"incident_status" text,
	"verification_status" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "victims" (
	"id" text PRIMARY KEY NOT NULL,
	"victim_key" text NOT NULL,
	"name" text,
	"website_url" text,
	"domain" text,
	"sector" text,
	"industry" text,
	"organization_type" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "victims_victim_key_key" UNIQUE("victim_key")
);
--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD CONSTRAINT "incident_attackers_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD CONSTRAINT "incident_attackers_attacker_id_attackers_id_fk" FOREIGN KEY ("attacker_id") REFERENCES "public"."attackers"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_evidence_sources" ADD CONSTRAINT "incident_evidence_sources_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD CONSTRAINT "incident_impacts_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_timeline_events" ADD CONSTRAINT "incident_timeline_events_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_timelines" ADD CONSTRAINT "incident_timelines_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_verifications" ADD CONSTRAINT "incident_verifications_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_victims" ADD CONSTRAINT "incident_victims_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "incident_victims" ADD CONSTRAINT "incident_victims_victim_id_victims_id_fk" FOREIGN KEY ("victim_id") REFERENCES "public"."victims"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "attackers_name_idx" ON "attackers" USING btree ("name");--> statement-breakpoint
CREATE INDEX "incident_timelines_best_date_idx" ON "incident_timelines" USING btree ("best_estimated_incident_date");--> statement-breakpoint
CREATE INDEX "incident_victims_name_idx" ON "incident_victims" USING btree ("name");--> statement-breakpoint
CREATE INDEX "incidents_type_idx" ON "incidents" USING btree ("incident_type");--> statement-breakpoint
CREATE INDEX "victims_name_idx" ON "victims" USING btree ("name");--> statement-breakpoint
CREATE INDEX "victims_domain_idx" ON "victims" USING btree ("domain");
