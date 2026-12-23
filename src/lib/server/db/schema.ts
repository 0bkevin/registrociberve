import { relations, sql } from 'drizzle-orm';
import { nanoid } from 'nanoid';
import {
	bigint,
	boolean,
	check,
	date,
	foreignKey,
	index,
	integer,
	jsonb,
	numeric,
	pgEnum,
	pgTable,
	pgView,
	primaryKey,
	text,
	timestamp,
	unique,
	uniqueIndex
} from 'drizzle-orm/pg-core';

const createId = () => nanoid(21);
const primaryId = (name = 'id') => text(name).$defaultFn(createId);

const timestamps = {
	createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
	updatedAt: timestamp('updated_at', { withTimezone: true })
		.notNull()
		.defaultNow()
		.$onUpdate(() => new Date())
};

const stringArrayJson = <TName extends string>(name: TName) =>
	jsonb(name).$type<string[]>().notNull().default([]);

export const incidentClassificationCategoryEnum = pgEnum('incident_classification_category', [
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
]);

export const incidentVectorEnum = pgEnum('incident_vector', [
	'unknown',
	'attrition',
	'web',
	'email_phishing',
	'external_removable_media',
	'impersonation_spoofing',
	'improper_usage',
	'loss_theft_equipment',
	'other'
]);

export const actorTypeEnum = pgEnum('actor_type', ['criminal', 'hacktivist', 'state_linked', 'insider', 'unknown']);

export const actorFormEnum = pgEnum('actor_form', ['group', 'individual', 'brand', 'unknown']);

export const motivationEnum = pgEnum('motivation', [
	'financial',
	'political',
	'espionage',
	'notoriety',
	'unknown'
]);

export const incidentRoleEnum = pgEnum('incident_role', ['perpetrator', 'facilitator']);

// Public classification model (docs/incident-classification-20261104/GUIDE.md).
export const incidentTypeEnum = pgEnum('incident_type', [
	'data_leak',
	'service_disruption',
	'ransomware',
	'defacement',
	'account_takeover',
	'intrusion',
	'fraud',
	'undetermined'
]);

export const evidenceLevelEnum = pgEnum('evidence_level', [
	'confirmed',
	'corroborated',
	'claimed',
	'disputed'
]);

export const evidenceOriginEnum = pgEnum('evidence_origin', [
	'victim_or_authority',
	'independent',
	'relay',
	'actor',
	'context'
]);

// Affected asset, aligned with VERIS asset varieties (migration 0015).
export const assetTypeEnum = pgEnum('asset_type', [
	'website',
	'database',
	'internal_system',
	'email',
	'social_account',
	'user_device',
	'network_infrastructure',
	'ot_ics',
	'cloud_hosting',
	'documents',
	'people',
	'unknown'
]);

export const eventTypeEnum = pgEnum('event_type', [
	'discovery',
	'compromise',
	'exfiltration',
	'publication',
	'claim',
	'disclosure',
	'remediation',
	'update',
	'other',
	'unknown'
]);

export const sourceCategoryEnum = pgEnum('source_category', [
	'official_statement',
	'media_report',
	'threat_actor_claim',
	'security_research',
	'public_record',
	'social_media',
	'archive',
	'other',
	'unknown'
]);

export const evidencePurposeEnum = pgEnum('evidence_purpose', [
	'primary',
	'corroborating',
	'context',
	'contradiction',
	'attribution',
	'impact',
	'timeline',
	'other',
	'unknown'
]);

export const confidenceLevelEnum = pgEnum('confidence_level', ['low', 'medium', 'high', 'unknown']);

export const attributionBasisEnum = pgEnum('attribution_basis', [
	'actor_claim',
	'victim_statement',
	'authority_statement',
	'researcher_assessment',
	'media_report',
	'contested'
]);

export const incidentSeverityLevelEnum = pgEnum('incident_severity_level', [
	'baseline_negligible',
	'baseline_minor',
	'low',
	'medium',
	'high',
	'severe',
	'emergency',
	'unknown'
]);

export const functionalImpactEnum = pgEnum('functional_impact', [
	'none',
	'minimal',
	'degraded_non_critical',
	'degraded_critical',
	'denial_non_critical',
	'denial_critical',
	'unknown'
]);

export const informationImpactEnum = pgEnum('information_impact', [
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
]);

export const recoverabilityEnum = pgEnum('recoverability', [
	'regular',
	'supplemented',
	'extended',
	'not_recoverable',
	'unknown'
]);

export const affectedScopeEnum = pgEnum('affected_scope', [
	'single_user',
	'multiple_users',
	'single_system',
	'multiple_systems',
	'organization',
	'sector',
	'cross_sector',
	'national',
	'unknown'
]);

export const criticalServiceImpactEnum = pgEnum('critical_service_impact', [
	'none',
	'potential',
	'degraded',
	'disrupted',
	'loss_of_control',
	'unknown'
]);

export const publicConfidenceImpactEnum = pgEnum('public_confidence_impact', [
	'none',
	'limited',
	'moderate',
	'significant',
	'severe',
	'unknown'
]);

export const victimKindEnum = pgEnum('victim_kind', [
	'organization',
	'person',
	'system',
	'service',
	'dataset',
	'platform',
	'unknown'
]);

export const victimCriticalityEnum = pgEnum('victim_criticality', [
	'ordinary',
	'important',
	'essential',
	'critical',
	'unknown'
]);

export const incidentVictimRoleEnum = pgEnum('incident_victim_role', [
	'direct_victim',
	'indirect_victim',
	'data_subject_group',
	'affected_users',
	'infrastructure_provider'
]);

export const victimSectorEnum = pgEnum('victim_sector', [
	'government',
	'defense_security',
	'finance',
	'telecommunications',
	'media',
	'energy_utilities',
	'health',
	'education',
	'commerce_industry',
	'transport',
	'technology',
	'civil_society',
	'individuals',
	'other',
	'unknown'
]);

export const organizationTypeEnum = pgEnum('organization_type', [
	'government',
	'non_profit',
	'private',
	'public',
	'state_owned',
	'unknown'
]);

export const reportedRecordTypeEnum = pgEnum('reported_record_type', [
	'incident',
	'attacker',
	'objective'
]);

export const userSubmissionStatusEnum = pgEnum('user_submission_status', [
	'new',
	'reviewing',
	'accepted',
	'rejected',
	'archived'
]);

type SocialLink = {
	platform: string;
	url: string;
	handle?: string;
};

type IncidentSubmissionLink = {
	url: string;
	description?: string;
};

export const registryStatusEnum = pgEnum('registry_status', [
	'included',
	'pending_verification',
	'excluded'
]);

export const incidents = pgTable(
	'incidents',
	{
		id: primaryId().primaryKey(),
		title: text('title').notNull(),
		description: text('description'),
		registryStatus: registryStatusEnum('registry_status').notNull().default('pending_verification'),
		registryReasonCode: text('registry_reason_code').notNull().default('awaiting_review'),
		registryReason: text('registry_reason'),
		registryDecidedAt: timestamp('registry_decided_at', { withTimezone: true }),
		registryDecidedBy: text('registry_decided_by'),
		incidentType: incidentTypeEnum('incident_type').notNull().default('undetermined'),
		evidenceLevel: evidenceLevelEnum('evidence_level').notNull().default('claimed'),
		evidenceLevelReason: text('evidence_level_reason'),
		attributionNote: text('attribution_note'),
		...timestamps
	},
	(table) => [
		index('incidents_registry_status_idx').on(table.registryStatus),
		index('incidents_incident_type_idx').on(table.incidentType),
		index('incidents_evidence_level_idx').on(table.evidenceLevel),
		check('incidents_evidence_reason_check', sql`
			${table.registryStatus} <> 'included' OR NULLIF(btrim(${table.evidenceLevelReason}), '') IS NOT NULL
		`),
		check('incidents_registry_decision_check', sql`
			${table.registryStatus} = 'pending_verification' OR (
				NULLIF(btrim(${table.registryReasonCode}), '') IS NOT NULL
				AND ${table.registryReasonCode} <> 'awaiting_review'
				AND NULLIF(btrim(${table.registryReason}), '') IS NOT NULL
				AND ${table.registryDecidedAt} IS NOT NULL
				AND NULLIF(btrim(${table.registryDecidedBy}), '') IS NOT NULL
			)
		`),
		index('incidents_search_trgm_idx').using(
			'gin',
			sql`(COALESCE(${table.title}, '') || ' ' || COALESCE(${table.description}, '')) gin_trgm_ops`
		)
	]
);

export const incidentEvidenceSources = pgTable(
	'incident_evidence_sources',
	{
		id: primaryId().primaryKey(),
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		displayOrder: integer('display_order').notNull(),
		url: text('url'),
		archivedUrl: text('archived_url'),
		title: text('title'),
		publisherName: text('publisher_name'),
		publishedAt: date('published_at'),
		accessedAt: timestamp('accessed_at', { withTimezone: true }),
		sourceCategory: sourceCategoryEnum('source_category'),
		evidencePurpose: evidencePurposeEnum('evidence_purpose'),
		evidenceOrigin: evidenceOriginEnum('evidence_origin'),
		confidenceLevel: confidenceLevelEnum('confidence_level'),
		supportedClaims: stringArrayJson('supported_claims'),
		language: text('language'),
		uncertaintyExplanation: text('uncertainty_explanation'),
		relevanceExplanation: text('relevance_explanation'),
		...timestamps
	},
	(table) => [unique('incident_evidence_sources_incident_id_display_order_key').on(table.incidentId, table.displayOrder)]
);

export const incidentClassifications = pgTable(
	'incident_classifications',
	{
		id: primaryId().primaryKey(),
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		taxonomy: text('taxonomy').notNull().default('ENISA_RSIT'),
		taxonomyVersion: text('taxonomy_version'),
		category: incidentClassificationCategoryEnum('category').notNull(),
		subcategory: text('subcategory').notNull(),
		isPrimary: boolean('is_primary').notNull().default(false),
		confidenceLevel: confidenceLevelEnum('confidence_level'),
		rationale: text('rationale'),
		sourceId: text('source_id'),
		...timestamps
	},
	(table) => [
		foreignKey({
			columns: [table.sourceId],
			foreignColumns: [incidentEvidenceSources.id],
			name: 'incident_classifications_source_fk'
			}).onDelete('set null'),
			index('incident_classifications_incident_idx').on(table.incidentId),
			index('incident_classifications_category_idx').on(table.category, table.subcategory),
			index('incident_classifications_source_idx').on(table.sourceId),
			uniqueIndex('incident_classifications_one_primary_idx')
				.on(table.incidentId)
				.where(sql`${table.isPrimary} IS TRUE`)
			// incident_classifications_rsit_pair_check (migration 0014) limits ENISA_RSIT
			// rows to the official class/type pairs listed in the classification guide.
		]
);

export const incidentVectors = pgTable(
	'incident_vectors',
	{
		id: primaryId().primaryKey(),
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		vector: incidentVectorEnum('vector').notNull(),
		vectorDetail: text('vector_detail'),
		isPrimary: boolean('is_primary').notNull().default(false),
		confidenceLevel: confidenceLevelEnum('confidence_level'),
		sourceId: text('source_id'),
		...timestamps
	},
	(table) => [
		foreignKey({
			columns: [table.sourceId],
			foreignColumns: [incidentEvidenceSources.id],
			name: 'incident_vectors_source_fk'
			}).onDelete('set null'),
			index('incident_vectors_incident_idx').on(table.incidentId),
			index('incident_vectors_vector_idx').on(table.vector),
			index('incident_vectors_source_idx').on(table.sourceId),
			uniqueIndex('incident_vectors_one_primary_idx')
				.on(table.incidentId)
				.where(sql`${table.isPrimary} IS TRUE`)
	]
);

export const victims = pgTable(
	'victims',
	{
		id: primaryId().primaryKey(),
		name: text('name'),
		websiteUrl: text('website_url'),
		domain: text('domain'),
		logoPath: text('logo_path'),
		entitySector: victimSectorEnum('entity_sector'),
		industry: text('industry'),
		organizationType: organizationTypeEnum('organization_type'),
		victimKind: victimKindEnum('victim_kind').notNull().default('organization'),
		criticality: victimCriticalityEnum('criticality').notNull().default('unknown'),
		publicService: boolean('public_service'),
		socialLinks: jsonb('social_links').$type<SocialLink[]>().notNull().default([]),
		...timestamps
	},
	(table) => [
		index('victims_name_idx').on(table.name),
		index('victims_domain_idx').on(table.domain),
		index('victims_search_trgm_idx').using(
			'gin',
			sql`(
				COALESCE(${table.name}, '') || ' ' ||
				COALESCE(${table.domain}, '') || ' ' ||
				COALESCE(${table.industry}, '')
			) gin_trgm_ops`
		)
	]
);
export const incidentVictims = pgTable(
	'incident_victims',
	{
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		victimId: text('victim_id')
			.notNull()
			.references(() => victims.id, { onDelete: 'cascade' }),
		victimName: text('name'),
		websiteUrl: text('website_url'),
		domain: text('domain'),
		sector: victimSectorEnum('sector'),
		industry: text('industry'),
		organizationType: organizationTypeEnum('organization_type'),
		victimKind: victimKindEnum('victim_kind').notNull().default('organization'),
		criticality: victimCriticalityEnum('criticality').notNull().default('unknown'),
		publicService: boolean('public_service'),
		incidentVictimRole: incidentVictimRoleEnum('incident_victim_role').notNull().default('direct_victim'),
		...timestamps
	},
	(table) => [
		primaryKey({ columns: [table.incidentId, table.victimId] }),
		index('incident_victims_victim_idx').on(table.victimId, table.incidentId),
		index('incident_victims_name_idx').on(table.victimName),
		index('incident_victims_search_trgm_idx').using(
			'gin',
			sql`(
				COALESCE(${table.victimName}, '') || ' ' ||
				COALESCE(${table.industry}, '')
			) gin_trgm_ops`
		)
	]
);


export const attackers = pgTable(
	'attackers',
	{
		id: primaryId().primaryKey(),
		name: text('name'),
		logoPath: text('logo_path'),
		aliases: stringArrayJson('aliases'),
		actorType: actorTypeEnum('actor_type'),
		actorForm: actorFormEnum('actor_form'),
		motivation: motivationEnum('motivation'),
		profileSummary: text('profile_summary'),
		knownMalwareTypes: stringArrayJson('known_malware_types'),
		knownMalwareFamilies: stringArrayJson('known_malware_families'),
		knownVariants: stringArrayJson('known_variants'),
		knownAttackVectors: stringArrayJson('known_attack_vectors'),
		...timestamps
	},
	(table) => [
		index('attackers_name_idx').on(table.name),
		index('attackers_search_trgm_idx').using(
			'gin',
			sql`(
				COALESCE(${table.name}, '') || ' ' ||
				COALESCE(${table.profileSummary}, '')
			) gin_trgm_ops`
		)
	]
);

export const incidentAttackers = pgTable(
	'incident_attackers',
	{
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		attackerId: text('attacker_id')
			.notNull()
			.references(() => attackers.id, { onDelete: 'cascade' }),
		name: text('name'),
		aliases: stringArrayJson('aliases'),
		incidentRole: incidentRoleEnum('incident_role'),
		attributionConfidence: confidenceLevelEnum('attribution_confidence'),
		attributionBasis: attributionBasisEnum('attribution_basis'),
		claimSourceId: text('claim_source_id'),
		observedSummary: text('observed_summary'),
		observedMalwareType: text('observed_malware_type'),
		observedMalwareFamily: text('observed_malware_family'),
		observedVariant: text('observed_variant'),
		...timestamps
	},
	(table) => [
		primaryKey({ columns: [table.incidentId, table.attackerId] }),
		index('incident_attackers_attacker_idx').on(table.attackerId, table.incidentId),
		index('incident_attackers_name_idx').on(table.name),
		index('incident_attackers_claim_source_idx').on(table.claimSourceId),
		index('incident_attackers_search_trgm_idx').using(
			'gin',
			sql`(
				COALESCE(${table.name}, '') || ' ' ||
				COALESCE(${table.observedSummary}, '')
			) gin_trgm_ops`
		),
		foreignKey({
			columns: [table.claimSourceId],
			foreignColumns: [incidentEvidenceSources.id],
			name: 'incident_attackers_claim_source_fk'
		}).onDelete('set null'),
		check('incident_attackers_attribution_check', sql`
			${table.incidentRole} IS NOT NULL
			AND ${table.attributionBasis} IS NOT NULL
			AND ${table.attributionConfidence} IN ('low', 'medium', 'high')
			AND (${table.attributionBasis} NOT IN ('actor_claim', 'contested') OR ${table.attributionConfidence} = 'low')
		`)
	]
);

export const incidentDateSummaries = pgTable(
	'incident_date_summaries',
	{
		incidentId: text('incident_id')
			.primaryKey()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		publiclyReportedAt: date('publicly_reported_at'),
		attackerClaimedAt: date('attacker_claimed_at'),
		primaryTimelineDate: date('primary_timeline_date'),
		...timestamps
	},
	(table) => [
		index('incident_date_summaries_primary_date_idx').on(table.primaryTimelineDate),
		index('incident_date_summaries_canonical_date_idx').on(
			sql`(COALESCE(${table.primaryTimelineDate}, ${table.attackerClaimedAt}, ${table.publiclyReportedAt}))`
		)
	]
);

export const incidentChronologyEvents = pgTable(
	'incident_chronology_events',
	{
		id: primaryId().primaryKey(),
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		sequence: integer('sequence').notNull(),
		occurredAt: date('occurred_at'),
		eventType: eventTypeEnum('event_type'),
		description: text('description'),
		...timestamps
	},
	(table) => [unique('incident_chronology_events_incident_id_sequence_key').on(table.incidentId, table.sequence)]
);

export const incidentImpacts = pgTable('incident_impacts', {
	incidentId: text('incident_id')
		.primaryKey()
		.references(() => incidents.id, { onDelete: 'cascade' }),
	exfiltrationClaimed: boolean('exfiltration_claimed'),
	exfiltrationConfirmed: boolean('exfiltration_confirmed'),
	serviceDisrupted: boolean('service_disrupted'),
	estimatedDowntimeHours: integer('estimated_downtime_hours'),
	financialImpact: numeric('financial_impact', { precision: 14, scale: 2 }),
	financialImpactCurrency: text('financial_impact_currency'),
	affectedSystemTypes: stringArrayJson('affected_system_types'),
	exposedDataTypes: stringArrayJson('exposed_data_types'),
	exposedFileTypes: stringArrayJson('exposed_file_types'),
	cveIds: stringArrayJson('cve_ids'),
	exposedRecordCount: integer('exposed_record_count'),
	affectedPersonCount: integer('affected_person_count'),
	confidentialityImpacted: boolean('confidentiality_impacted'),
	integrityImpacted: boolean('integrity_impacted'),
	availabilityImpacted: boolean('availability_impacted'),
	dataImpacted: boolean('data_impacted'),
	peopleImpacted: boolean('people_impacted'),
	systemsImpacted: boolean('systems_impacted'),
	moneyImpacted: boolean('money_impacted'),
	serviceAvailabilityImpacted: boolean('service_availability_impacted'),
	impactDescription: text('impact_description'),
	...timestamps
});

export const incidentSeverityAssessments = pgTable('incident_severity_assessments', {
	incidentId: text('incident_id')
		.primaryKey()
		.references(() => incidents.id, { onDelete: 'cascade' }),
	severityLevel: incidentSeverityLevelEnum('severity_level').notNull().default('unknown'),
	functionalImpact: functionalImpactEnum('functional_impact').notNull().default('unknown'),
	informationImpact: informationImpactEnum('information_impact').notNull().default('unknown'),
	recoverability: recoverabilityEnum('recoverability').notNull().default('unknown'),
	affectedScope: affectedScopeEnum('affected_scope').notNull().default('unknown'),
	criticalServiceImpact: criticalServiceImpactEnum('critical_service_impact').notNull().default('unknown'),
	publicConfidenceImpact: publicConfidenceImpactEnum('public_confidence_impact').notNull().default('unknown'),
	rationale: text('rationale'),
	confidenceLevel: confidenceLevelEnum('confidence_level').notNull().default('unknown'),
	...timestamps
});

export const incidentVerifications = pgTable('incident_verifications', {
	incidentId: text('incident_id')
		.primaryKey()
		.references(() => incidents.id, { onDelete: 'cascade' }),
	hasOfficialStatement: boolean('has_official_statement'),
	strongestSourceUrl: text('strongest_source_url'),
	missingEvidenceItems: stringArrayJson('missing_evidence_items'),
	conflictingEvidenceItems: stringArrayJson('conflicting_evidence_items'),
	analystNotes: stringArrayJson('analyst_notes'),
	verifiedAt: timestamp('verified_at', { withTimezone: true }),
	verifiedBy: text('verified_by'),
	...timestamps
});

// What the sources say was affected or targeted (migration 0015).
export const incidentAssets = pgTable(
	'incident_assets',
	{
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		assetType: assetTypeEnum('asset_type').notNull(),
		isPrimary: boolean('is_primary').notNull().default(false),
		sourceId: text('source_id').references(() => incidentEvidenceSources.id, { onDelete: 'set null' }),
		evidenceLocation: text('evidence_location'),
		evidenceQuote: text('evidence_quote'),
		...timestamps
	},
	(table) => [
		primaryKey({ columns: [table.incidentId, table.assetType] }),
		uniqueIndex('incident_assets_one_primary_idx').on(table.incidentId).where(sql`${table.isPrimary}`),
		index('incident_assets_type_idx').on(table.assetType)
	]
);

// How much data was exposed and who says so (migration 0016).
export const incidentExposureFigures = pgTable(
	'incident_exposure_figures',
	{
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		basis: text('basis', { enum: ['confirmed', 'counted', 'claimed'] }).notNull(),
		unit: text('unit', { enum: ['records', 'people', 'accounts', 'files'] }).notNull(),
		amount: bigint('amount', { mode: 'number' }).notNull(),
		inTotal: boolean('in_total').notNull().default(true),
		overlapGroup: text('overlap_group'),
		sourceId: text('source_id').references(() => incidentEvidenceSources.id, { onDelete: 'set null' }),
		evidenceLocation: text('evidence_location').notNull(),
		evidenceQuote: text('evidence_quote').notNull(),
		note: text('note'),
		...timestamps
	},
	(table) => [primaryKey({ columns: [table.incidentId, table.basis, table.unit] })]
);

// MITRE ATT&CK Enterprise technique stated by a source (migration 0015).
export const incidentAttackTechniques = pgTable(
	'incident_attack_techniques',
	{
		id: primaryId().primaryKey(),
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		attackId: text('attack_id').notNull(),
		attackName: text('attack_name').notNull(),
		tactic: text('tactic').notNull(),
		attackVersion: text('attack_version').notNull(),
		sourceId: text('source_id').references(() => incidentEvidenceSources.id, { onDelete: 'set null' }),
		evidenceQuote: text('evidence_quote').notNull(),
		confidenceLevel: confidenceLevelEnum('confidence_level').notNull(),
		...timestamps
	},
	(table) => [
		unique('incident_attack_techniques_unique').on(table.incidentId, table.attackId, table.tactic),
		index('incident_attack_techniques_incident_idx').on(table.incidentId),
		index('incident_attack_techniques_attack_idx').on(table.attackId)
	]
);

// Named, coordinated operation grouping incidents (STIX 2.1 Campaign).
export const campaigns = pgTable('campaigns', {
	id: primaryId().primaryKey(),
	name: text('name').notNull().unique(),
	aliases: stringArrayJson('aliases'),
	description: text('description').notNull(),
	...timestamps
});

export const incidentCampaigns = pgTable(
	'incident_campaigns',
	{
		incidentId: text('incident_id')
			.notNull()
			.references(() => incidents.id, { onDelete: 'cascade' }),
		campaignId: text('campaign_id')
			.notNull()
			.references(() => campaigns.id, { onDelete: 'cascade' }),
		sourceId: text('source_id').references(() => incidentEvidenceSources.id, { onDelete: 'set null' }),
		evidenceQuote: text('evidence_quote').notNull(),
		...timestamps
	},
	(table) => [
		primaryKey({ columns: [table.incidentId, table.campaignId] }),
		index('incident_campaigns_campaign_idx').on(table.campaignId, table.incidentId)
	]
);

export const recordCorrectionReports = pgTable(
	'record_correction_reports',
	{
		id: primaryId().primaryKey(),
		recordType: reportedRecordTypeEnum('record_type').notNull(),
		recordId: text('record_id').notNull(),
		recordTitle: text('record_title'),
		pageUrl: text('page_url'),
		issue: text('issue').notNull(),
		suggestedCorrection: text('suggested_correction'),
		sourceUrl: text('source_url'),
		contactEmail: text('contact_email'),
		status: userSubmissionStatusEnum('status').notNull().default('new'),
		...timestamps
	},
	(table) => [
		index('record_correction_reports_record_idx').on(table.recordType, table.recordId),
		index('record_correction_reports_status_idx').on(table.status)
	]
);

export const incidentSubmissions = pgTable(
	'incident_submissions',
	{
		id: primaryId().primaryKey(),
		title: text('title').notNull(),
		description: text('description'),
		incidentDate: date('incident_date'),
		targetName: text('target_name'),
		attackerName: text('attacker_name'),
		links: jsonb('links').$type<IncidentSubmissionLink[]>().notNull().default([]),
		contactEmail: text('contact_email'),
		status: userSubmissionStatusEnum('status').notNull().default('new'),
		...timestamps
	},
	(table) => [
		index('incident_submissions_status_idx').on(table.status),
		index('incident_submissions_created_at_idx').on(table.createdAt)
	]
);

export const recordTranslations = pgTable(
	'record_translations',
	{
		id: primaryId().primaryKey(),
		recordType: text('record_type').notNull(),
		recordId: text('record_id').notNull(),
		fieldName: text('field_name').notNull(),
		sourceLocale: text('source_locale').notNull().default('es'),
		targetLocale: text('target_locale').notNull(),
		sourceHash: text('source_hash').notNull(),
		sourceText: text('source_text').notNull(),
		translatedText: text('translated_text').notNull(),
		provider: text('provider').notNull().default('generaltranslation'),
		...timestamps
	},
	(table) => [
		unique('record_translations_source_key').on(
			table.recordType,
			table.recordId,
			table.fieldName,
			table.sourceLocale,
			table.targetLocale,
			table.sourceHash
		),
		index('record_translations_lookup_idx').on(
			table.recordType,
			table.recordId,
			table.targetLocale
		),
		index('record_translations_source_hash_idx').on(table.sourceHash)
	]
);

export const incidentPrimaryClassifications = pgView('incident_primary_classifications', {
	incidentId: text('incident_id'),
	taxonomy: text('taxonomy'),
	taxonomyVersion: text('taxonomy_version'),
	category: incidentClassificationCategoryEnum('category'),
	subcategory: text('subcategory'),
	confidenceLevel: confidenceLevelEnum('confidence_level'),
	rationale: text('rationale')
}).existing();

export const incidentPrimaryVectors = pgView('incident_primary_vectors', {
	incidentId: text('incident_id'),
	vector: incidentVectorEnum('vector'),
	vectorDetail: text('vector_detail'),
	confidenceLevel: confidenceLevelEnum('confidence_level'),
	sourceId: text('source_id')
}).existing();

export const incidentsRelations = relations(incidents, ({ one, many }) => ({
	classifications: many(incidentClassifications),
	vectors: many(incidentVectors),
	victims: many(incidentVictims),
	attackers: many(incidentAttackers),
	dateSummary: one(incidentDateSummaries, {
		fields: [incidents.id],
		references: [incidentDateSummaries.incidentId]
	}),
	chronologyEvents: many(incidentChronologyEvents),
	impact: one(incidentImpacts, {
		fields: [incidents.id],
		references: [incidentImpacts.incidentId]
	}),
	evidenceSources: many(incidentEvidenceSources),
	verification: one(incidentVerifications, {
		fields: [incidents.id],
		references: [incidentVerifications.incidentId]
	}),
	severityAssessment: one(incidentSeverityAssessments, {
		fields: [incidents.id],
		references: [incidentSeverityAssessments.incidentId]
	})
}));

export const incidentClassificationsRelations = relations(incidentClassifications, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentClassifications.incidentId],
		references: [incidents.id]
	})
}));

export const incidentVectorsRelations = relations(incidentVectors, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentVectors.incidentId],
		references: [incidents.id]
	})
}));

export const victimsRelations = relations(victims, ({ many }) => ({
	incidents: many(incidentVictims)
}));

export const attackersRelations = relations(attackers, ({ many }) => ({
	incidents: many(incidentAttackers)
}));

export const incidentVictimsRelations = relations(incidentVictims, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentVictims.incidentId],
		references: [incidents.id]
	}),
	victim: one(victims, {
		fields: [incidentVictims.victimId],
		references: [victims.id]
	})
}));

export const incidentAttackersRelations = relations(incidentAttackers, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentAttackers.incidentId],
		references: [incidents.id]
	}),
	attacker: one(attackers, {
		fields: [incidentAttackers.attackerId],
		references: [attackers.id]
	})
}));

export const incidentDateSummariesRelations = relations(incidentDateSummaries, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentDateSummaries.incidentId],
		references: [incidents.id]
	})
}));

export const incidentChronologyEventsRelations = relations(incidentChronologyEvents, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentChronologyEvents.incidentId],
		references: [incidents.id]
	})
}));

export const incidentImpactsRelations = relations(incidentImpacts, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentImpacts.incidentId],
		references: [incidents.id]
	})
}));

export const incidentSeverityAssessmentsRelations = relations(incidentSeverityAssessments, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentSeverityAssessments.incidentId],
		references: [incidents.id]
	})
}));

export const incidentEvidenceSourcesRelations = relations(incidentEvidenceSources, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentEvidenceSources.incidentId],
		references: [incidents.id]
	})
}));

export const incidentVerificationsRelations = relations(incidentVerifications, ({ one }) => ({
	incident: one(incidents, {
		fields: [incidentVerifications.incidentId],
		references: [incidents.id]
	})
}));

export type Incident = typeof incidents.$inferSelect;
export type NewIncident = typeof incidents.$inferInsert;
export type IncidentClassification = typeof incidentClassifications.$inferSelect;
export type NewIncidentClassification = typeof incidentClassifications.$inferInsert;
export type IncidentVector = typeof incidentVectors.$inferSelect;
export type NewIncidentVector = typeof incidentVectors.$inferInsert;
export type Victim = typeof victims.$inferSelect;
export type NewVictim = typeof victims.$inferInsert;
export type Attacker = typeof attackers.$inferSelect;
export type NewAttacker = typeof attackers.$inferInsert;
export type IncidentSeverityAssessment = typeof incidentSeverityAssessments.$inferSelect;
export type NewIncidentSeverityAssessment = typeof incidentSeverityAssessments.$inferInsert;
export type RecordCorrectionReport = typeof recordCorrectionReports.$inferSelect;
export type NewRecordCorrectionReport = typeof recordCorrectionReports.$inferInsert;
export type IncidentSubmission = typeof incidentSubmissions.$inferSelect;
export type NewIncidentSubmission = typeof incidentSubmissions.$inferInsert;
export type RecordTranslation = typeof recordTranslations.$inferSelect;
export type NewRecordTranslation = typeof recordTranslations.$inferInsert;
