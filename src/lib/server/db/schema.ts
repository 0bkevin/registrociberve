import { relations } from 'drizzle-orm';
import { nanoid } from 'nanoid';
import {
	boolean,
	date,
	index,
	integer,
	jsonb,
	numeric,
	pgEnum,
	pgTable,
	primaryKey,
	text,
	timestamp,
	unique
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

export const incidentTypeEnum = pgEnum('incident_type', [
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

export const impactLevelEnum = pgEnum('impact_level', ['low', 'medium', 'high', 'critical', 'unknown']);

export const incidentStatusEnum = pgEnum('incident_status', [
	'suspected',
	'active',
	'contained',
	'resolved',
	'disputed',
	'unknown'
]);

export const verificationStatusEnum = pgEnum('verification_status', [
	'unverified',
	'partially_verified',
	'verified',
	'disputed',
	'retracted'
]);

export const actorTypeEnum = pgEnum('actor_type', [
	'ransomware_group',
	'hacktivist',
	'state_actor',
	'cybercriminal',
	'insider',
	'other',
	'unknown'
]);

export const incidentRoleEnum = pgEnum('incident_role', [
	'claimed_actor',
	'attributed_actor',
	'suspected_actor',
	'facilitator',
	'other',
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

export const victimRiskRatingEnum = pgEnum('victim_risk_rating', [
	'low',
	'medium',
	'high',
	'critical',
	'unknown'
]);

export const victimSectorEnum = pgEnum('victim_sector', [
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

export const incidents = pgTable(
	'incidents',
	{
		id: primaryId().primaryKey(),
		title: text('title').notNull(),
		description: text('description'),
		incidentType: incidentTypeEnum('incident_type').notNull(),
		impactLevel: impactLevelEnum('impact_level'),
		incidentStatus: incidentStatusEnum('incident_status'),
		verificationStatus: verificationStatusEnum('verification_status'),
		...timestamps
	},
	(table) => [index('incidents_type_idx').on(table.incidentType)]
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
		socialLinks: jsonb('social_links').$type<SocialLink[]>().notNull().default([]),
		...timestamps
	},
	(table) => [
		index('victims_name_idx').on(table.name),
		index('victims_domain_idx').on(table.domain)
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
		...timestamps
	},
	(table) => [
		primaryKey({ columns: [table.incidentId, table.victimId] }),
		index('incident_victims_name_idx').on(table.victimName)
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
		profileSummary: text('profile_summary'),
		knownMalwareTypes: stringArrayJson('known_malware_types'),
		knownMalwareFamilies: stringArrayJson('known_malware_families'),
		knownVariants: stringArrayJson('known_variants'),
		knownAttackVectors: stringArrayJson('known_attack_vectors'),
		...timestamps
	},
	(table) => [index('attackers_name_idx').on(table.name)]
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
		observedSummary: text('observed_summary'),
		observedMalwareType: text('observed_malware_type'),
		observedMalwareFamily: text('observed_malware_family'),
		observedVariant: text('observed_variant'),
		observedAttackVector: text('observed_attack_vector'),
		...timestamps
	},
	(table) => [primaryKey({ columns: [table.incidentId, table.attackerId] })]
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
	(table) => [index('incident_date_summaries_primary_date_idx').on(table.primaryTimelineDate)]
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
	serviceDisrupted: boolean('service_disrupted').notNull().default(false),
	estimatedDowntimeHours: integer('estimated_downtime_hours'),
	financialImpact: numeric('financial_impact', { precision: 14, scale: 2 }),
	financialImpactCurrency: text('financial_impact_currency'),
	affectedSystemTypes: stringArrayJson('affected_system_types'),
	exposedDataTypes: stringArrayJson('exposed_data_types'),
	exposedFileTypes: stringArrayJson('exposed_file_types'),
	cveIds: stringArrayJson('cve_ids'),
	exposedRecordCount: integer('exposed_record_count'),
	affectedPersonCount: integer('affected_person_count'),
	victimRiskRating: victimRiskRatingEnum('victim_risk_rating'),
	impactDescription: text('impact_description'),
	...timestamps
});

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
		confidenceLevel: confidenceLevelEnum('confidence_level'),
		supportedClaims: stringArrayJson('supported_claims'),
		language: text('language'),
		uncertaintyExplanation: text('uncertainty_explanation'),
		relevanceExplanation: text('relevance_explanation'),
		...timestamps
	},
	(table) => [unique('incident_evidence_sources_incident_id_display_order_key').on(table.incidentId, table.displayOrder)]
);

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
		unique('record_translations_current_key').on(
			table.recordType,
			table.recordId,
			table.fieldName,
			table.sourceLocale,
			table.targetLocale
		),
		index('record_translations_lookup_idx').on(
			table.recordType,
			table.recordId,
			table.targetLocale
		),
		index('record_translations_source_hash_idx').on(table.sourceHash)
	]
);






export const incidentsRelations = relations(incidents, ({ one, many }) => ({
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
export type Victim = typeof victims.$inferSelect;
export type NewVictim = typeof victims.$inferInsert;
export type Attacker = typeof attackers.$inferSelect;
export type NewAttacker = typeof attackers.$inferInsert;
export type RecordCorrectionReport = typeof recordCorrectionReports.$inferSelect;
export type NewRecordCorrectionReport = typeof recordCorrectionReports.$inferInsert;
export type IncidentSubmission = typeof incidentSubmissions.$inferSelect;
export type NewIncidentSubmission = typeof incidentSubmissions.$inferInsert;
export type RecordTranslation = typeof recordTranslations.$inferSelect;
export type NewRecordTranslation = typeof recordTranslations.$inferInsert;
