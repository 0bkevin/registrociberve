import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { arrayRefs, fieldRef, translateRefs } from '$lib/server/translation';
import type { RegistryStatus } from '$lib/registry';

import type { PageServerLoad } from './$types';

type AdditionalVictim = {
	id: string | null;
	name: string | null;
	sector: string | null;
	criticality: string | null;
	incident_victim_role: string | null;
	logo_path: string | null;
};

type AdditionalAttacker = {
	id: string | null;
	name: string | null;
	incident_role: string | null;
	logo_path: string | null;
};

type IncidentRecord = {
	incident: {
		id: string;
		registry_status: RegistryStatus;
		registry_reason_code: string;
		registry_reason: string | null;
		registry_decided_at: string | null;
		classification_id: string | null;
		title: string | null;
		short_description: string | null;
		detailed_description: string | null;
		incident_type: string | null;
		rsit_type: string | null;
		incident_category: string | null;
		evidence_level: string | null;
		evidence_level_reason: string | null;
		attribution_note: string | null;
		classification_rationale: string | null;
		classification_confidence: string | null;
		impact_level: string | null;
	};
	victim: {
		id: string | null;
		name: string | null;
		website_url: string | null;
		domain: string | null;
		sector: string | null;
		industry: string | null;
		organization_type: string | null;
		victim_kind: string | null;
		criticality: string | null;
		public_service: boolean | null;
		incident_victim_role: string | null;
		social_links: { platform: string; url: string; handle?: string }[];
		logo_path: string | null;
	};
	additional_victims: AdditionalVictim[];
	attacker: {
		id: string | null;
		name: string | null;
		aliases: string[];
		actor_type: string | null;
		actor_form: string | null;
		motivation: string | null;
		incident_role: string | null;
		attribution_confidence: string | null;
		attribution_basis: string | null;
		summary: string | null;
		attack_vector_id: string | null;
		attack_vector: string | null;
		attack_vector_detail: string | null;
		malware_family: string | null;
		logo_path: string | null;
	};
	additional_attackers: AdditionalAttacker[];
	severity: {
		severity_level: string | null;
		functional_impact: string | null;
		information_impact: string | null;
		recoverability: string | null;
		affected_scope: string | null;
		critical_service_impact: string | null;
		public_confidence_impact: string | null;
		confidence_level: string | null;
		rationale: string | null;
	};
	timeline: {
		best_estimated_incident_date: string | null;
		best_estimated_incident_date_confidence: string | null;
		probable_start_date: string | null;
		first_public_report_date: string | null;
		actor_claim_date: string | null;
		events: {
			id: string;
			date: string | null;
			type: string | null;
			description: string | null;
		}[];
	};
	impact: {
		victim_risk_level: string | null;
		impact_summary: string | null;
		affected_systems: string[];
		compromised_information: string[];
		data_formats: string[];
		cve_ids: string[];
		leaked_record_count: number | null;
		affected_people_count: number | null;
		exfiltration_claimed: boolean | null;
		exfiltration_confirmed: boolean | null;
		service_disrupted: boolean | null;
		estimated_downtime_hours: number | null;
		financial_impact: string | null;
		financial_impact_currency: string | null;
		confidentiality_impacted: boolean | null;
		integrity_impacted: boolean | null;
		availability_impacted: boolean | null;
	};
	sources: {
		id: string;
		url: string | null;
		title: string | null;
		publisher_site: string | null;
		published_at: string | null;
		published_at_raw: string | null;
		source_type: string | null;
		evidence_role: string | null;
		evidence_origin: string | null;
		certainty: string | null;
		supported_claims: string[];
		uncertainty_explanation: string | null;
		relevance_explanation: string | null;
	}[];
	verification: {
		official_statement_exists: boolean | null;
		best_source_url: string | null;
		missing_evidence: string[];
		ambiguities_conflicts: string[];
		review_notes: string[];
		review_recommendation: string | null;
	};
	share_stats: {
		registry_total: number;
		same_type_count: number;
		same_year_count: number | null;
		actor_incident_count: number | null;
		actor_high_impact_count: number | null;
		victim_incident_count: number | null;
		victim_high_impact_count: number | null;
		yearly_counts: { label: string; value: number; highlight: boolean }[];
	};
};

const stringArray = (value: unknown) => (Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : []);

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	const connection = createDb(platform);

	try {
		const [record] = await connection.db.execute<IncidentRecord>(sql`
			SELECT
				jsonb_build_object(
					'id', i.id::text,
					'registry_status', i.registry_status,
					'registry_reason_code', i.registry_reason_code,
					'registry_reason', i.registry_reason,
					'registry_decided_at', i.registry_decided_at,
					'classification_id', c.id::text,
					'title', i.title,
					'short_description', i.description,
					'detailed_description', i.description,
					'incident_type', i.incident_type,
					'rsit_type', c.subcategory,
					'incident_category', c.category,
					'evidence_level', i.evidence_level,
					'evidence_level_reason', i.evidence_level_reason,
					'attribution_note', i.attribution_note,
					'classification_rationale', c.rationale,
					'classification_confidence', c.confidence_level,
					'impact_level', severity.severity_level
				) AS incident,
				jsonb_build_object(
					'id', v.victim_id::text,
					'name', v.name,
					'website_url', v.website_url,
					'domain', v.domain,
					'sector', v.sector,
					'industry', v.industry,
					'organization_type', v.organization_type,
					'victim_kind', v.victim_kind,
					'criticality', v.criticality,
					'public_service', v.public_service,
					'incident_victim_role', v.incident_victim_role,
					'social_links', COALESCE(vv.social_links, '[]'::jsonb),
					'logo_path', vv.logo_path
				) AS victim,
				COALESCE(extra_victims.items, '[]'::jsonb) AS additional_victims,
				jsonb_build_object(
					'id', a.attacker_id::text,
					'name', a.name,
					'logo_path', aa.logo_path,
					'aliases', COALESCE(a.aliases, '[]'::jsonb),
					'actor_type', aa.actor_type,
					'actor_form', aa.actor_form,
					'motivation', aa.motivation,
					'incident_role', a.incident_role,
					'attribution_confidence', a.attribution_confidence,
					'attribution_basis', a.attribution_basis,
					'summary', a.observed_summary,
					'attack_vector_id', vec.id::text,
					'attack_vector', vec.vector,
					'attack_vector_detail', vec.vector_detail,
					'malware_family', a.observed_malware_family
				) AS attacker,
				COALESCE(extra_attackers.items, '[]'::jsonb) AS additional_attackers,
				jsonb_build_object(
					'severity_level', severity.severity_level,
					'functional_impact', severity.functional_impact,
					'information_impact', severity.information_impact,
					'recoverability', severity.recoverability,
					'affected_scope', severity.affected_scope,
					'critical_service_impact', severity.critical_service_impact,
					'public_confidence_impact', severity.public_confidence_impact,
					'confidence_level', severity.confidence_level,
					'rationale', severity.rationale
				) AS severity,
				jsonb_build_object(
					'best_estimated_incident_date', t.primary_timeline_date::text,
					'best_estimated_incident_date_confidence', t.best_estimated_incident_date_confidence,
					'probable_start_date', t.probable_start_date::text,
					'first_public_report_date', t.publicly_reported_at::text,
					'actor_claim_date', t.attacker_claimed_at::text,
					'events', COALESCE(events.items, '[]'::jsonb)
				) AS timeline,
				jsonb_build_object(
					'victim_risk_level', severity.severity_level,
					'impact_summary', imp.impact_description,
					'affected_systems', COALESCE(imp.affected_system_types, '[]'::jsonb),
					'compromised_information', COALESCE(imp.exposed_data_types, '[]'::jsonb),
					'data_formats', COALESCE(imp.exposed_file_types, '[]'::jsonb),
					'cve_ids', COALESCE(imp.cve_ids, '[]'::jsonb),
					'leaked_record_count', imp.exposed_record_count,
					'affected_people_count', imp.affected_person_count,
					'exfiltration_claimed', imp.exfiltration_claimed,
					'exfiltration_confirmed', imp.exfiltration_confirmed,
					'service_disrupted', imp.service_disrupted,
					'estimated_downtime_hours', imp.estimated_downtime_hours,
					'financial_impact', imp.financial_impact::text,
					'financial_impact_currency', imp.financial_impact_currency,
					'confidentiality_impacted', imp.confidentiality_impacted,
					'integrity_impacted', imp.integrity_impacted,
					'availability_impacted', imp.availability_impacted
				) AS impact,
				COALESCE(sources.items, '[]'::jsonb) AS sources,
				jsonb_build_object(
					'official_statement_exists', ver.has_official_statement,
					'best_source_url', ver.strongest_source_url,
					'missing_evidence', COALESCE(ver.missing_evidence_items, '[]'::jsonb),
					'ambiguities_conflicts', COALESCE(ver.conflicting_evidence_items, '[]'::jsonb),
					'review_notes', COALESCE(ver.analyst_notes, '[]'::jsonb),
					'review_recommendation', NULL::text
				) AS verification,
				share.stats AS share_stats
			FROM incidents i
			LEFT JOIN LATERAL (
					SELECT iv.*
					FROM incident_victims iv
					WHERE iv.incident_id = i.id
					ORDER BY
						CASE iv.incident_victim_role WHEN 'direct_victim' THEN 0 ELSE 1 END,
						iv.name ASC NULLS LAST,
						iv.victim_id ASC
					LIMIT 1
				) v ON true
				LEFT JOIN LATERAL (
					SELECT jsonb_agg(
						jsonb_build_object(
							'id', ranked.victim_id::text,
							'name', ranked.name,
							'sector', ranked.sector,
							'criticality', ranked.criticality,
							'incident_victim_role', ranked.incident_victim_role,
							'logo_path', rv.logo_path
						)
						ORDER BY ranked.ord
					) AS items
					FROM (
						SELECT iv.*, row_number() OVER (
							ORDER BY
								CASE iv.incident_victim_role WHEN 'direct_victim' THEN 0 ELSE 1 END,
								iv.name ASC NULLS LAST,
								iv.victim_id ASC
						) AS ord
						FROM incident_victims iv
						WHERE iv.incident_id = i.id
					) ranked
					LEFT JOIN victims rv ON rv.id = ranked.victim_id
					WHERE ranked.ord > 1
				) extra_victims ON true
			LEFT JOIN victims vv ON vv.id = v.victim_id
			LEFT JOIN LATERAL (
					SELECT ia.*
					FROM incident_attackers ia
					WHERE ia.incident_id = i.id
					ORDER BY
						CASE ia.incident_role WHEN 'perpetrator' THEN 0 ELSE 1 END,
						CASE ia.attribution_confidence WHEN 'high' THEN 0 WHEN 'medium' THEN 1 ELSE 2 END,
						ia.name ASC NULLS LAST,
						ia.attacker_id ASC
					LIMIT 1
				) a ON true
			LEFT JOIN attackers aa ON aa.id = a.attacker_id
			LEFT JOIN LATERAL (
					SELECT jsonb_agg(
						jsonb_build_object(
							'id', ranked.attacker_id::text,
							'name', ranked.name,
							'incident_role', ranked.incident_role,
							'logo_path', ra.logo_path
						)
						ORDER BY ranked.ord
					) AS items
					FROM (
						SELECT ia.*, row_number() OVER (
							ORDER BY
								CASE ia.incident_role WHEN 'perpetrator' THEN 0 ELSE 1 END,
								CASE ia.attribution_confidence WHEN 'high' THEN 0 WHEN 'medium' THEN 1 ELSE 2 END,
								ia.name ASC NULLS LAST,
								ia.attacker_id ASC
						) AS ord
						FROM incident_attackers ia
						WHERE ia.incident_id = i.id
					) ranked
					LEFT JOIN attackers ra ON ra.id = ranked.attacker_id
					WHERE ranked.ord > 1
				) extra_attackers ON true
				LEFT JOIN LATERAL (
					SELECT classification.*
					FROM incident_classifications classification
					WHERE classification.incident_id = i.id
					ORDER BY classification.is_primary DESC, classification.created_at ASC, classification.id ASC
					LIMIT 1
				) c ON true
				LEFT JOIN LATERAL (
					SELECT vector.*
					FROM incident_vectors vector
					WHERE vector.incident_id = i.id
					ORDER BY vector.is_primary DESC, vector.created_at ASC, vector.id ASC
					LIMIT 1
				) vec ON true
			LEFT JOIN incident_severity_assessments severity ON severity.incident_id = i.id
			LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
			LEFT JOIN incident_verifications ver ON ver.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT jsonb_agg(
					jsonb_build_object(
						'id', id::text,
						'date', occurred_at::text,
						'type', event_type,
						'description', description
					)
					ORDER BY sequence
				) AS items
				FROM incident_chronology_events
				WHERE incident_id = i.id
			) events ON true
			LEFT JOIN LATERAL (
				SELECT jsonb_agg(
					jsonb_build_object(
						'id', id::text,
						'url', url,
						'title', title,
						'publisher_site', publisher_name,
						'published_at', published_at::text,
						'published_at_raw', NULL::text,
						'source_type', source_category,
						'evidence_role', evidence_purpose,
						'evidence_origin', evidence_origin,
						'certainty', confidence_level,
						'supported_claims', COALESCE(supported_claims, '[]'::jsonb),
						'uncertainty_explanation', uncertainty_explanation,
						'relevance_explanation', relevance_explanation
					)
					ORDER BY display_order
				) AS items
				FROM incident_evidence_sources
				WHERE incident_id = i.id
			) sources ON true
			LEFT JOIN LATERAL (
				WITH current_dates AS (
					SELECT
						COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) AS incident_date,
						date_part('year', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS incident_year
				),
				year_counts AS (
					SELECT
						date_part('year', COALESCE(yt.primary_timeline_date, yt.attacker_claimed_at, yt.publicly_reported_at))::int AS year,
						count(*)::int AS value
					FROM main_registry_incidents yi
					LEFT JOIN registry_incident_date_summaries yt ON yt.incident_id = yi.id
					WHERE COALESCE(yt.primary_timeline_date, yt.attacker_claimed_at, yt.publicly_reported_at) IS NOT NULL
					GROUP BY year
				)
				SELECT jsonb_build_object(
					'registry_total', (SELECT count(*)::int FROM main_registry_incidents),
					'same_type_count', (
						SELECT count(*)::int
						FROM main_registry_incidents same_type
						WHERE same_type.incident_type = i.incident_type
					),
					'same_year_count', (
						SELECT count(*)::int
						FROM main_registry_incidents same_year
						LEFT JOIN registry_incident_date_summaries same_date ON same_date.incident_id = same_year.id
						CROSS JOIN current_dates cd
						WHERE cd.incident_year IS NOT NULL
							AND date_part('year', COALESCE(same_date.primary_timeline_date, same_date.attacker_claimed_at, same_date.publicly_reported_at))::int = cd.incident_year
					),
					'actor_incident_count', CASE
						WHEN a.attacker_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT actor_link.incident_id)::int
							FROM registry_incident_attackers actor_link
							WHERE actor_link.attacker_id = a.attacker_id
						)
					END,
					'actor_high_impact_count', CASE
						WHEN a.attacker_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT actor_link.incident_id)::int
							FROM registry_incident_attackers actor_link
							JOIN registry_incident_severity_assessments actor_severity ON actor_severity.incident_id = actor_link.incident_id
							WHERE actor_link.attacker_id = a.attacker_id
								AND actor_severity.severity_level IN ('high', 'severe', 'emergency')
						)
					END,
					'victim_incident_count', CASE
						WHEN v.victim_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT victim_link.incident_id)::int
							FROM registry_incident_victims victim_link
							WHERE victim_link.victim_id = v.victim_id
						)
					END,
					'victim_high_impact_count', CASE
						WHEN v.victim_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT victim_link.incident_id)::int
							FROM registry_incident_victims victim_link
							JOIN registry_incident_severity_assessments victim_severity ON victim_severity.incident_id = victim_link.incident_id
							WHERE victim_link.victim_id = v.victim_id
								AND victim_severity.severity_level IN ('high', 'severe', 'emergency')
						)
					END,
					'yearly_counts', (
						SELECT COALESCE(
							jsonb_agg(
								jsonb_build_object(
									'label', year::text,
									'value', value,
									'highlight', year = (SELECT incident_year FROM current_dates)
								)
								ORDER BY year
							),
							'[]'::jsonb
						)
						FROM year_counts
					)
				) AS stats
			) share ON true
			WHERE i.id::text = ${params.id}
			ORDER BY i.updated_at DESC
			LIMIT 1
		`);

		if (!record) {
			error(404, 'Incident not found.');
		}

		const socialLinks = Array.isArray(record.victim.social_links)
			? record.victim.social_links.filter(
					(link): link is { platform: string; url: string; handle?: string } =>
						!!link && typeof link.platform === 'string' && typeof link.url === 'string'
				)
			: [];

		const translatedRecord = {
			...record,
			victim: {
				...record.victim,
				social_links: socialLinks
			},
			attacker: {
				...record.attacker,
				aliases: stringArray(record.attacker.aliases)
			},
			impact: {
				...record.impact,
				affected_systems: stringArray(record.impact.affected_systems),
				compromised_information: stringArray(record.impact.compromised_information),
				data_formats: stringArray(record.impact.data_formats),
				cve_ids: stringArray(record.impact.cve_ids)
			},
			sources: record.sources.map((source) => ({
				...source,
				supported_claims: stringArray(source.supported_claims)
			})),
			verification: {
				...record.verification,
				missing_evidence: stringArray(record.verification.missing_evidence),
				ambiguities_conflicts: stringArray(record.verification.ambiguities_conflicts),
				review_notes: stringArray(record.verification.review_notes)
			}
		};

		await translateRefs(
			locals.lang,
			[
				fieldRef(translatedRecord.incident, 'registry_reason', {
					context: 'Registry inclusion decision explanation',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'registry_reason'
				}),
				fieldRef(translatedRecord.incident, 'evidence_level_reason', {
					context: 'Why the incident has this evidence level',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'evidence_level_reason'
				}),
				fieldRef(translatedRecord.incident, 'attribution_note', {
					context: 'Why the incident is not attributed to an actor',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'attribution_note'
				}),
				fieldRef(translatedRecord.incident, 'title', {
					context: 'Incident title',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'title'
				}),
				fieldRef(translatedRecord.incident, 'short_description', {
					context: 'Incident short description',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'description'
				}),
				fieldRef(translatedRecord.incident, 'detailed_description', {
					context: 'Incident detailed description',
					recordType: 'incident',
					recordId: translatedRecord.incident.id,
					fieldName: 'description'
				}),
				fieldRef(translatedRecord.victim, 'industry', {
					context: 'Affected organization industry',
					recordType: 'incident_victim',
					recordId: translatedRecord.victim.id
						? `${translatedRecord.incident.id}:${translatedRecord.victim.id}`
						: null,
					fieldName: 'industry'
				}),
				fieldRef(translatedRecord.attacker, 'summary', {
					context: 'Threat actor incident summary',
					recordType: 'incident_attacker',
					recordId: translatedRecord.attacker.id
						? `${translatedRecord.incident.id}:${translatedRecord.attacker.id}`
						: null,
					fieldName: 'observed_summary'
				}),
				fieldRef(translatedRecord.impact, 'impact_summary', {
					context: 'Incident impact summary',
					recordType: 'incident_impact',
					recordId: translatedRecord.incident.id,
					fieldName: 'impact_description'
				}),
				fieldRef(translatedRecord.incident, 'classification_rationale', {
					context: 'Incident classification rationale',
					recordType: 'incident_classification',
					recordId: translatedRecord.incident.classification_id,
					fieldName: 'rationale'
				}),
				fieldRef(translatedRecord.severity, 'rationale', {
					context: 'Incident severity assessment rationale',
					recordType: 'incident_severity_assessment',
					recordId: translatedRecord.incident.id,
					fieldName: 'rationale'
				}),
				fieldRef(translatedRecord.attacker, 'attack_vector_detail', {
					context: 'Incident attack vector detail',
					recordType: 'incident_vector',
					recordId: translatedRecord.attacker.attack_vector_id,
					fieldName: 'vector_detail'
				}),
				fieldRef(translatedRecord.verification, 'review_recommendation', {
					context: 'Incident review recommendation',
					recordType: 'incident_verification',
					recordId: translatedRecord.incident.id,
					fieldName: 'review_recommendation'
				}),
				...translatedRecord.timeline.events.flatMap((event) => [
					fieldRef(event, 'description', {
						context: 'Incident timeline event description',
						recordType: 'incident_chronology_event',
						recordId: event.id,
						fieldName: 'description'
					})
				]),
				...translatedRecord.sources.flatMap((source) => [
					fieldRef(source, 'title', {
						context: 'Incident evidence source title',
						recordType: 'incident_evidence_source',
						recordId: source.id,
						fieldName: 'title'
					}),
					fieldRef(source, 'uncertainty_explanation', {
						context: 'Evidence source limitations',
						recordType: 'incident_evidence_source',
						recordId: source.id,
						fieldName: 'uncertainty_explanation'
					}),
					fieldRef(source, 'relevance_explanation', {
						context: 'Evidence source relevance',
						recordType: 'incident_evidence_source',
						recordId: source.id,
						fieldName: 'relevance_explanation'
					}),
					...arrayRefs(source.supported_claims, {
						context: 'Claim supported by an evidence source',
						recordType: 'incident_evidence_source',
						recordId: source.id,
						fieldName: 'supported_claims'
					})
				]),
				...arrayRefs(translatedRecord.impact.affected_systems, {
					context: 'Affected system type',
					recordType: 'incident_impact',
					recordId: translatedRecord.incident.id,
					fieldName: 'affected_system_types'
				}),
				...arrayRefs(translatedRecord.impact.compromised_information, {
					context: 'Compromised information type',
					recordType: 'incident_impact',
					recordId: translatedRecord.incident.id,
					fieldName: 'exposed_data_types'
				}),
				...arrayRefs(translatedRecord.impact.data_formats, {
					context: 'Exposed data format',
					recordType: 'incident_impact',
					recordId: translatedRecord.incident.id,
					fieldName: 'exposed_file_types'
				}),
				...arrayRefs(translatedRecord.verification.missing_evidence, {
					context: 'Missing evidence note',
					recordType: 'incident_verification',
					recordId: translatedRecord.incident.id,
					fieldName: 'missing_evidence_items'
				}),
				...arrayRefs(translatedRecord.verification.ambiguities_conflicts, {
					context: 'Evidence ambiguity or conflict note',
					recordType: 'incident_verification',
					recordId: translatedRecord.incident.id,
					fieldName: 'conflicting_evidence_items'
				}),
				...arrayRefs(translatedRecord.verification.review_notes, {
					context: 'Incident verification analyst note',
					recordType: 'incident_verification',
					recordId: translatedRecord.incident.id,
					fieldName: 'analyst_notes'
				})
			],
			platform
		);

		return { record: translatedRecord };
	} catch (cause) {
		if (cause && typeof cause === 'object' && 'status' in cause) {
			throw cause;
		}

		console.error(cause);
		error(500, 'Unable to load incident from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
