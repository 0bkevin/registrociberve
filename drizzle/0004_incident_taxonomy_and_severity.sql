DO $$ BEGIN
	CREATE TYPE "incident_classification_category" AS ENUM(
		'abusive_content',
		'malicious_code',
		'information_gathering',
		'intrusion_attempts',
		'intrusions',
		'availability',
		'information_content_security',
		'fraud',
		'vulnerable',
		'other',
		'undetermined'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "incident_vector" AS ENUM(
		'unknown',
		'attrition',
		'web',
		'email_phishing',
		'external_removable_media',
		'impersonation_spoofing',
		'improper_usage',
		'loss_theft_equipment',
		'other'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "actor_form" AS ENUM(
		'group',
		'alias',
		'coalition',
		'forum_user',
		'leak_site_operator',
		'automated_source',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "motivation" AS ENUM(
		'financial',
		'political',
		'espionage',
		'disruption',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "attribution_basis" AS ENUM(
		'actor_claim',
		'victim_statement',
		'researcher_assessment',
		'technical_evidence',
		'media_report'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "incident_severity_level" AS ENUM(
		'baseline_negligible',
		'baseline_minor',
		'low',
		'medium',
		'high',
		'severe',
		'emergency',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "functional_impact" AS ENUM(
		'none',
		'minimal',
		'degraded_non_critical',
		'degraded_critical',
		'denial_non_critical',
		'denial_critical',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "information_impact" AS ENUM(
		'none',
		'suspected',
		'credentials',
		'personal_data',
		'sensitive_personal_data',
		'proprietary_data',
		'government_sensitive',
		'integrity_loss',
		'destructive_loss',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "recoverability" AS ENUM(
		'regular',
		'supplemented',
		'extended',
		'not_recoverable',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "affected_scope" AS ENUM(
		'single_user',
		'multiple_users',
		'single_system',
		'multiple_systems',
		'organization',
		'sector',
		'cross_sector',
		'national',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "critical_service_impact" AS ENUM(
		'none',
		'potential',
		'degraded',
		'disrupted',
		'loss_of_control',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "public_confidence_impact" AS ENUM(
		'none',
		'limited',
		'moderate',
		'significant',
		'severe',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "victim_kind" AS ENUM(
		'organization',
		'person',
		'system',
		'service',
		'dataset',
		'platform',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "victim_criticality" AS ENUM(
		'ordinary',
		'important',
		'essential',
		'critical',
		'unknown'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
DO $$ BEGIN
	CREATE TYPE "incident_victim_role" AS ENUM(
		'direct_victim',
		'indirect_victim',
		'data_subject_group',
		'affected_users',
		'infrastructure_provider'
	);
EXCEPTION
	WHEN duplicate_object THEN NULL;
END $$;
--> statement-breakpoint
CREATE TABLE "incident_classifications" (
	"id" text PRIMARY KEY DEFAULT gen_random_uuid()::text NOT NULL,
	"incident_id" text NOT NULL,
	"taxonomy" text DEFAULT 'ENISA_RSIT' NOT NULL,
	"taxonomy_version" text,
	"category" "incident_classification_category" NOT NULL,
	"subcategory" text NOT NULL,
	"is_primary" boolean DEFAULT false NOT NULL,
	"confidence_level" "confidence_level",
	"rationale" text,
	"source_id" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_vectors" (
	"id" text PRIMARY KEY DEFAULT gen_random_uuid()::text NOT NULL,
	"incident_id" text NOT NULL,
	"vector" "incident_vector" NOT NULL,
	"vector_detail" text,
	"is_primary" boolean DEFAULT false NOT NULL,
	"confidence_level" "confidence_level",
	"source_id" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_severity_assessments" (
	"incident_id" text PRIMARY KEY NOT NULL,
	"severity_level" "incident_severity_level" DEFAULT 'unknown' NOT NULL,
	"functional_impact" "functional_impact" DEFAULT 'unknown' NOT NULL,
	"information_impact" "information_impact" DEFAULT 'unknown' NOT NULL,
	"recoverability" "recoverability" DEFAULT 'unknown' NOT NULL,
	"affected_scope" "affected_scope" DEFAULT 'unknown' NOT NULL,
	"critical_service_impact" "critical_service_impact" DEFAULT 'unknown' NOT NULL,
	"public_confidence_impact" "public_confidence_impact" DEFAULT 'unknown' NOT NULL,
	"rationale" text,
	"confidence_level" "confidence_level" DEFAULT 'unknown' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
ALTER TABLE "incident_classifications" ADD CONSTRAINT "incident_classifications_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;
--> statement-breakpoint
ALTER TABLE "incident_classifications" ADD CONSTRAINT "incident_classifications_source_fk" FOREIGN KEY ("source_id") REFERENCES "public"."incident_evidence_sources"("id") ON DELETE set null ON UPDATE no action;
--> statement-breakpoint
ALTER TABLE "incident_vectors" ADD CONSTRAINT "incident_vectors_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;
--> statement-breakpoint
ALTER TABLE "incident_vectors" ADD CONSTRAINT "incident_vectors_source_fk" FOREIGN KEY ("source_id") REFERENCES "public"."incident_evidence_sources"("id") ON DELETE set null ON UPDATE no action;
--> statement-breakpoint
ALTER TABLE "incident_severity_assessments" ADD CONSTRAINT "incident_severity_assessments_incident_id_incidents_id_fk" FOREIGN KEY ("incident_id") REFERENCES "public"."incidents"("id") ON DELETE cascade ON UPDATE no action;
--> statement-breakpoint
CREATE INDEX "incident_classifications_incident_idx" ON "incident_classifications" USING btree ("incident_id");
--> statement-breakpoint
CREATE INDEX "incident_classifications_category_idx" ON "incident_classifications" USING btree ("category", "subcategory");
--> statement-breakpoint
CREATE INDEX "incident_vectors_incident_idx" ON "incident_vectors" USING btree ("incident_id");
--> statement-breakpoint
CREATE INDEX "incident_vectors_vector_idx" ON "incident_vectors" USING btree ("vector");
--> statement-breakpoint
ALTER TABLE "victims" ADD COLUMN "victim_kind" "victim_kind" DEFAULT 'organization' NOT NULL;
--> statement-breakpoint
ALTER TABLE "victims" ADD COLUMN "criticality" "victim_criticality" DEFAULT 'unknown' NOT NULL;
--> statement-breakpoint
ALTER TABLE "victims" ADD COLUMN "public_service" boolean DEFAULT false NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_victims" ADD COLUMN "victim_kind" "victim_kind" DEFAULT 'organization' NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_victims" ADD COLUMN "criticality" "victim_criticality" DEFAULT 'unknown' NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_victims" ADD COLUMN "public_service" boolean DEFAULT false NOT NULL;
--> statement-breakpoint
ALTER TABLE "incident_victims" ADD COLUMN "incident_victim_role" "incident_victim_role" DEFAULT 'direct_victim' NOT NULL;
--> statement-breakpoint
ALTER TABLE "attackers" ADD COLUMN "actor_form" "actor_form";
--> statement-breakpoint
ALTER TABLE "attackers" ADD COLUMN "motivation" "motivation";
--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD COLUMN "attribution_confidence" "confidence_level";
--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD COLUMN "attribution_basis" "attribution_basis";
--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD COLUMN "claim_source_id" text;
--> statement-breakpoint
ALTER TABLE "incident_attackers" ADD CONSTRAINT "incident_attackers_claim_source_fk" FOREIGN KEY ("claim_source_id") REFERENCES "public"."incident_evidence_sources"("id") ON DELETE set null ON UPDATE no action;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "confidentiality_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "integrity_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "availability_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "data_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "people_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "systems_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "money_impacted" boolean;
--> statement-breakpoint
ALTER TABLE "incident_impacts" ADD COLUMN "service_availability_impacted" boolean;
--> statement-breakpoint
INSERT INTO "incident_classifications" (
	"incident_id",
	"taxonomy",
	"taxonomy_version",
	"category",
	"subcategory",
	"is_primary",
	"confidence_level",
	"rationale"
)
SELECT
	i.id,
	'ENISA_RSIT',
	'1003',
	CASE i.incident_type::text
		WHEN 'ransomware' THEN 'information_content_security'
		WHEN 'data_breach' THEN 'information_content_security'
		WHEN 'defacement' THEN 'information_content_security'
		WHEN 'phishing' THEN 'fraud'
		WHEN 'ddos' THEN 'availability'
		WHEN 'malware' THEN 'malicious_code'
		WHEN 'credential_leak' THEN 'information_content_security'
		WHEN 'account_takeover' THEN 'intrusions'
		WHEN 'supply_chain' THEN 'intrusions'
		WHEN 'vulnerability_exploitation' THEN 'intrusion_attempts'
		WHEN 'service_disruption' THEN 'availability'
		WHEN 'unknown' THEN 'undetermined'
		ELSE 'other'
	END::incident_classification_category,
	CASE i.incident_type::text
		WHEN 'ransomware' THEN 'unauthorised_modification_of_information'
		WHEN 'data_breach' THEN 'leak_of_confidential_information'
		WHEN 'defacement' THEN 'unauthorised_modification_of_information'
		WHEN 'phishing' THEN 'phishing'
		WHEN 'ddos' THEN 'distributed_denial_of_service'
		WHEN 'malware' THEN 'infected_system'
		WHEN 'credential_leak' THEN 'leak_of_confidential_information'
		WHEN 'account_takeover' THEN 'unprivileged_account_compromise'
		WHEN 'supply_chain' THEN 'system_compromise'
		WHEN 'vulnerability_exploitation' THEN 'exploitation_of_known_vulnerabilities'
		WHEN 'service_disruption' THEN 'outage'
		WHEN 'unknown' THEN 'undetermined'
		ELSE 'uncategorised'
	END,
	true,
	CASE i.verification_status::text
		WHEN 'verified' THEN 'high'
		WHEN 'partially_verified' THEN 'medium'
		WHEN 'unverified' THEN 'low'
		ELSE 'unknown'
	END::confidence_level,
	'Migrated from legacy incident_type=' || i.incident_type::text || '.'
FROM incidents i;
--> statement-breakpoint
INSERT INTO "incident_vectors" (
	"incident_id",
	"vector",
	"vector_detail",
	"is_primary",
	"confidence_level"
)
SELECT
	i.id,
	CASE i.incident_type::text
		WHEN 'ddos' THEN 'attrition'
		WHEN 'defacement' THEN 'web'
		WHEN 'phishing' THEN 'email_phishing'
		WHEN 'account_takeover' THEN 'impersonation_spoofing'
		WHEN 'vulnerability_exploitation' THEN 'web'
		ELSE 'unknown'
	END::incident_vector,
	NULLIF(
		trim(
			concat_ws(
				'; ',
				NULLIF(ia.observed_attack_vector, ''),
				CASE
					WHEN i.incident_type::text IN ('data_breach', 'credential_leak', 'ransomware', 'service_disruption', 'malware', 'supply_chain', 'other', 'unknown')
						THEN 'Initial vector not established by the legacy incident type.'
				END
			)
		),
		''
	),
	true,
	CASE
		WHEN i.incident_type::text IN ('ddos', 'defacement', 'phishing', 'account_takeover', 'vulnerability_exploitation') THEN 'medium'
		ELSE 'unknown'
	END::confidence_level
FROM incidents i
LEFT JOIN LATERAL (
	SELECT observed_attack_vector
	FROM incident_attackers
	WHERE incident_id = i.id
		AND observed_attack_vector IS NOT NULL
		AND observed_attack_vector <> ''
	ORDER BY updated_at DESC
	LIMIT 1
) ia ON true;
--> statement-breakpoint
UPDATE victims
SET
	victim_kind = CASE
		WHEN name ILIKE '%base de datos%' OR industry ILIKE '%dataset%' OR industry ILIKE '%database%' THEN 'dataset'
		WHEN industry IN ('journalist', 'editorial_cartooning_and_journalism', 'government_officials') THEN 'person'
		WHEN industry ILIKE '%portal%' OR industry ILIKE '%platform%' OR name ILIKE '%plataforma%' THEN 'platform'
		WHEN industry ILIKE '%digital_services%' OR industry ILIKE '%public_health_assistance_program%' THEN 'service'
		ELSE 'organization'
	END::victim_kind,
	criticality = CASE
		WHEN entity_sector IN ('energy', 'utilities')
			OR industry IN ('national_security', 'military_defense', 'law_enforcement', 'electric_utilities', 'government_payroll', 'government_digital_services', 'e_government_portal')
			THEN 'critical'
		WHEN entity_sector IN ('government', 'communication_services', 'financials', 'health_care')
			THEN 'essential'
		WHEN entity_sector IN ('education', 'information_technology', 'industrials')
			THEN 'important'
		ELSE 'ordinary'
	END::victim_criticality,
	public_service = (
		organization_type IN ('government', 'public', 'state_owned')
		OR entity_sector IN ('government', 'communication_services', 'energy', 'utilities', 'health_care')
	);
--> statement-breakpoint
UPDATE incident_victims iv
SET
	victim_kind = v.victim_kind,
	criticality = v.criticality,
	public_service = v.public_service,
	incident_victim_role = CASE
		WHEN v.victim_kind = 'dataset' THEN 'data_subject_group'
		WHEN iv.sector = 'communication_services' AND iv.industry ILIKE '%telecommunication%' THEN 'infrastructure_provider'
		ELSE 'direct_victim'
	END::incident_victim_role
FROM victims v
WHERE v.id = iv.victim_id;
--> statement-breakpoint
UPDATE attackers
SET
	actor_form = CASE
		WHEN name ILIKE '%bot%' OR profile_summary ILIKE '%automatizad%' THEN 'automated_source'
		WHEN actor_type::text = 'ransomware_group' THEN 'group'
		WHEN actor_type::text = 'hacktivist' AND (name ILIKE '%anonymous%' OR name ILIKE '%sec%' OR name ILIKE '%team%' OR name ILIKE '%guardians%' OR name ILIKE '%hunters%') THEN 'group'
		WHEN actor_type::text = 'state_actor' THEN 'group'
		WHEN actor_type::text = 'cybercriminal' AND (profile_summary ILIKE '%foro%' OR profile_summary ILIKE '%nombre de usuario%' OR profile_summary ILIKE '%cuenta%') THEN 'forum_user'
		WHEN actor_type::text = 'other' AND (profile_summary ILIKE '%sitio de filtr%' OR profile_summary ILIKE '%mercado%' OR profile_summary ILIKE '%venta de accesos%') THEN 'leak_site_operator'
		WHEN actor_type::text = 'other' AND name ILIKE '%operadoras%' THEN 'coalition'
		ELSE 'alias'
	END::actor_form,
	motivation = CASE
		WHEN actor_type::text IN ('ransomware_group', 'cybercriminal') THEN 'financial'
		WHEN actor_type::text = 'hacktivist' THEN 'political'
		WHEN actor_type::text = 'state_actor' THEN 'espionage'
		ELSE 'unknown'
	END::motivation;
--> statement-breakpoint
UPDATE incident_attackers ia
SET
	attribution_confidence = CASE ia.incident_role::text
		WHEN 'attributed_actor' THEN 'high'
		WHEN 'claimed_actor' THEN 'medium'
		WHEN 'suspected_actor' THEN 'low'
		ELSE 'unknown'
	END::confidence_level,
	attribution_basis = CASE ia.incident_role::text
		WHEN 'claimed_actor' THEN 'actor_claim'
		WHEN 'attributed_actor' THEN 'researcher_assessment'
		WHEN 'suspected_actor' THEN 'media_report'
		ELSE NULL
	END::attribution_basis,
	claim_source_id = (
		SELECT es.id
		FROM incident_evidence_sources es
		WHERE es.incident_id = ia.incident_id
			AND (
				es.source_category = 'threat_actor_claim'
				OR es.evidence_purpose = 'attribution'
			)
		ORDER BY
			CASE WHEN es.source_category = 'threat_actor_claim' THEN 0 ELSE 1 END,
			es.display_order ASC
		LIMIT 1
	);
--> statement-breakpoint
UPDATE incident_impacts imp
SET
	confidentiality_impacted = (
		COALESCE(imp.exfiltration_claimed, false)
		OR COALESCE(imp.exfiltration_confirmed, false)
		OR imp.exposed_record_count IS NOT NULL
		OR imp.affected_person_count IS NOT NULL
		OR CASE
			WHEN jsonb_typeof(imp.exposed_data_types) = 'array' THEN jsonb_array_length(imp.exposed_data_types) > 0
			ELSE false
		END
		OR i.incident_type IN ('data_breach', 'credential_leak')
	),
	integrity_impacted = (
		i.incident_type IN ('defacement', 'ransomware', 'account_takeover')
	),
	availability_impacted = (
		COALESCE(imp.service_disrupted, false)
		OR i.incident_type IN ('ddos', 'service_disruption', 'ransomware')
	),
	data_impacted = (
		COALESCE(imp.exfiltration_claimed, false)
		OR COALESCE(imp.exfiltration_confirmed, false)
		OR imp.exposed_record_count IS NOT NULL
		OR imp.affected_person_count IS NOT NULL
		OR i.incident_type IN ('data_breach', 'credential_leak', 'ransomware', 'defacement')
	),
	people_impacted = (
		imp.affected_person_count IS NOT NULL
		OR imp.exposed_record_count IS NOT NULL
		OR i.incident_type IN ('data_breach', 'credential_leak', 'phishing', 'account_takeover')
	),
	systems_impacted = (
		CASE
			WHEN jsonb_typeof(imp.affected_system_types) = 'array' THEN jsonb_array_length(imp.affected_system_types) > 0
			ELSE false
		END
		OR i.incident_type IN ('defacement', 'ddos', 'service_disruption', 'malware', 'ransomware', 'vulnerability_exploitation', 'account_takeover')
	),
	money_impacted = (
		imp.financial_impact IS NOT NULL
	),
	service_availability_impacted = (
		COALESCE(imp.service_disrupted, false)
		OR i.incident_type IN ('ddos', 'service_disruption')
	)
FROM incidents i
WHERE i.id = imp.incident_id;
--> statement-breakpoint
INSERT INTO incident_severity_assessments (
	incident_id,
	severity_level,
	functional_impact,
	information_impact,
	recoverability,
	affected_scope,
	critical_service_impact,
	public_confidence_impact,
	rationale,
	confidence_level
)
SELECT
	i.id,
	CASE COALESCE(NULLIF(i.impact_level::text, 'unknown'), NULLIF(imp.victim_risk_rating::text, 'unknown'), 'unknown')
		WHEN 'critical' THEN 'severe'
		WHEN 'high' THEN 'high'
		WHEN 'medium' THEN 'medium'
		WHEN 'low' THEN 'low'
		ELSE 'unknown'
	END::incident_severity_level,
	CASE
		WHEN COALESCE(imp.service_disrupted, false) AND EXISTS (
			SELECT 1
			FROM incident_victims iv
			WHERE iv.incident_id = i.id
				AND iv.criticality IN ('essential', 'critical')
		) THEN 'degraded_critical'
		WHEN COALESCE(imp.service_disrupted, false) THEN 'degraded_non_critical'
		WHEN i.incident_type IN ('ddos', 'service_disruption') THEN 'minimal'
		ELSE 'unknown'
	END::functional_impact,
	CASE
		WHEN COALESCE(imp.exfiltration_confirmed, false) THEN 'personal_data'
		WHEN COALESCE(imp.exfiltration_claimed, false) THEN 'suspected'
		WHEN i.incident_type IN ('credential_leak', 'phishing', 'account_takeover') THEN 'credentials'
		WHEN i.incident_type = 'defacement' THEN 'integrity_loss'
		ELSE 'unknown'
	END::information_impact,
	CASE
		WHEN i.incident_type = 'ransomware' THEN 'extended'
		WHEN COALESCE(imp.service_disrupted, false) THEN 'supplemented'
		ELSE 'unknown'
	END::recoverability,
	CASE
		WHEN COALESCE(imp.affected_person_count, imp.exposed_record_count, 0) >= 1000000 THEN 'national'
		WHEN COALESCE(imp.affected_person_count, imp.exposed_record_count, 0) >= 10000 THEN 'organization'
		WHEN EXISTS (SELECT 1 FROM incident_victims iv WHERE iv.incident_id = i.id GROUP BY iv.incident_id HAVING count(*) > 1) THEN 'sector'
		ELSE 'unknown'
	END::affected_scope,
	CASE
		WHEN COALESCE(imp.service_disrupted, false) AND EXISTS (
			SELECT 1
			FROM incident_victims iv
			WHERE iv.incident_id = i.id
				AND iv.criticality = 'critical'
		) THEN 'disrupted'
		WHEN COALESCE(imp.service_disrupted, false) AND EXISTS (
			SELECT 1
			FROM incident_victims iv
			WHERE iv.incident_id = i.id
				AND iv.criticality = 'essential'
		) THEN 'degraded'
		WHEN EXISTS (
			SELECT 1
			FROM incident_victims iv
			WHERE iv.incident_id = i.id
				AND iv.criticality IN ('essential', 'critical')
		) THEN 'potential'
		ELSE 'none'
	END::critical_service_impact,
	CASE
		WHEN i.impact_level = 'critical' THEN 'significant'
		WHEN i.impact_level = 'high' THEN 'moderate'
		WHEN i.impact_level = 'medium' THEN 'limited'
		ELSE 'unknown'
	END::public_confidence_impact,
	'Migrated from legacy impact_level=' || COALESCE(i.impact_level::text, 'null') || ' and victim_risk_rating=' || COALESCE(imp.victim_risk_rating::text, 'null') || '.',
	CASE i.verification_status::text
		WHEN 'verified' THEN 'high'
		WHEN 'partially_verified' THEN 'medium'
		WHEN 'unverified' THEN 'low'
		ELSE 'unknown'
	END::confidence_level
FROM incidents i
LEFT JOIN incident_impacts imp ON imp.incident_id = i.id;
--> statement-breakpoint
ALTER TYPE "actor_type" RENAME TO "actor_type_legacy";
--> statement-breakpoint
CREATE TYPE "actor_type" AS ENUM('criminal', 'hacktivist', 'state_linked', 'insider', 'unknown');
--> statement-breakpoint
ALTER TABLE "attackers" ALTER COLUMN "actor_type" TYPE "actor_type" USING (
	CASE "actor_type"::text
		WHEN 'ransomware_group' THEN 'criminal'
		WHEN 'cybercriminal' THEN 'criminal'
		WHEN 'hacktivist' THEN 'hacktivist'
		WHEN 'state_actor' THEN 'state_linked'
		WHEN 'insider' THEN 'insider'
		ELSE 'unknown'
	END
)::actor_type;
--> statement-breakpoint
DROP TYPE "actor_type_legacy";
--> statement-breakpoint
DROP INDEX IF EXISTS "incidents_type_idx";
--> statement-breakpoint
CREATE INDEX "incidents_status_idx" ON "incidents" USING btree ("incident_status");
--> statement-breakpoint
ALTER TABLE "incident_attackers" DROP COLUMN "observed_attack_vector";
--> statement-breakpoint
ALTER TABLE "incident_impacts" DROP COLUMN "victim_risk_rating";
--> statement-breakpoint
ALTER TABLE "incidents" DROP COLUMN "incident_type";
--> statement-breakpoint
ALTER TABLE "incidents" DROP COLUMN "impact_level";
--> statement-breakpoint
DROP TYPE "incident_type";
--> statement-breakpoint
DROP TYPE "impact_level";
--> statement-breakpoint
DROP TYPE "victim_risk_rating";
--> statement-breakpoint
CREATE VIEW "incident_primary_classifications" AS
SELECT DISTINCT ON (incident_id)
	incident_id,
	taxonomy,
	taxonomy_version,
	category,
	subcategory,
	confidence_level,
	rationale
FROM incident_classifications
ORDER BY incident_id, is_primary DESC, created_at ASC, id ASC;
--> statement-breakpoint
CREATE VIEW "incident_primary_vectors" AS
SELECT DISTINCT ON (incident_id)
	incident_id,
	vector,
	vector_detail,
	confidence_level,
	source_id
FROM incident_vectors
ORDER BY incident_id, is_primary DESC, created_at ASC, id ASC;
