import { error } from '@sveltejs/kit';

import { createSql } from '$lib/server/db/runtime';
import { arrayRefs, fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type IncidentRecord = {
	incident: {
		id: string;
		title: string | null;
		short_description: string | null;
		detailed_description: string | null;
		incident_type: string | null;
		impact_level: string | null;
		incident_status: string | null;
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
		country: string | null;
		country_code: string | null;
		state: string | null;
		city: string | null;
		social_links: { platform: string; url: string; handle?: string }[];
		logo_path: string | null;
	};
	attacker: {
		id: string | null;
		name: string | null;
		aliases: string[];
		actor_type: string | null;
		actor_form: string | null;
		motivation: string | null;
		attribution_confidence: string | null;
		attribution_basis: string | null;
		summary: string | null;
		attack_vector: string | null;
		malware_family: string | null;
		logo_path: string | null;
	};
	timeline: {
		best_estimated_incident_date: string | null;
		best_estimated_incident_date_confidence: string | null;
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
		leaked_record_count: number | null;
		affected_people_count: number | null;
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
		certainty: string | null;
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
	const sql = createSql(platform);

	try {
		const [record] = await sql<IncidentRecord[]>`
			SELECT
				jsonb_build_object(
					'id', i.id::text,
					'title', i.title,
					'short_description', i.description,
					'detailed_description', i.description,
					'incident_type', c.subcategory,
					'impact_level', severity.severity_level,
					'incident_status', i.incident_status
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
					'country', NULL::text,
					'country_code', NULL::text,
					'state', NULL::text,
					'city', NULL::text,
					'social_links', COALESCE(vv.social_links, '[]'::jsonb),
					'logo_path', vv.logo_path
				) AS victim,
				jsonb_build_object(
					'id', a.attacker_id::text,
					'name', a.name,
					'logo_path', aa.logo_path,
					'aliases', COALESCE(a.aliases, '[]'::jsonb),
					'actor_type', aa.actor_type,
					'actor_form', aa.actor_form,
					'motivation', aa.motivation,
					'attribution_confidence', a.attribution_confidence,
					'attribution_basis', a.attribution_basis,
					'summary', a.observed_summary,
					'attack_vector', vec.vector,
					'malware_family', a.observed_malware_family
				) AS attacker,
				jsonb_build_object(
					'best_estimated_incident_date', t.primary_timeline_date::text,
					'best_estimated_incident_date_confidence', null,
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
					'leaked_record_count', imp.exposed_record_count,
					'affected_people_count', imp.affected_person_count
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
			LEFT JOIN incident_victims v ON v.incident_id = i.id
			LEFT JOIN victims vv ON vv.id = v.victim_id
			LEFT JOIN incident_attackers a ON a.incident_id = i.id
			LEFT JOIN attackers aa ON aa.id = a.attacker_id
			LEFT JOIN incident_primary_classifications c ON c.incident_id = i.id
			LEFT JOIN incident_primary_vectors vec ON vec.incident_id = i.id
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
						'certainty', confidence_level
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
					FROM incidents yi
					LEFT JOIN incident_date_summaries yt ON yt.incident_id = yi.id
					WHERE COALESCE(yt.primary_timeline_date, yt.attacker_claimed_at, yt.publicly_reported_at) IS NOT NULL
					GROUP BY year
				)
				SELECT jsonb_build_object(
					'registry_total', (SELECT count(*)::int FROM incidents),
					'same_type_count', (
						SELECT count(*)::int
						FROM incident_primary_classifications same_type
						WHERE same_type.subcategory = c.subcategory
					),
					'same_year_count', (
						SELECT count(*)::int
						FROM incidents same_year
						LEFT JOIN incident_date_summaries same_date ON same_date.incident_id = same_year.id
						CROSS JOIN current_dates cd
						WHERE cd.incident_year IS NOT NULL
							AND date_part('year', COALESCE(same_date.primary_timeline_date, same_date.attacker_claimed_at, same_date.publicly_reported_at))::int = cd.incident_year
					),
					'actor_incident_count', CASE
						WHEN a.attacker_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT actor_link.incident_id)::int
							FROM incident_attackers actor_link
							WHERE actor_link.attacker_id = a.attacker_id
						)
					END,
					'actor_high_impact_count', CASE
						WHEN a.attacker_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT actor_link.incident_id)::int
							FROM incident_attackers actor_link
							JOIN incident_severity_assessments actor_severity ON actor_severity.incident_id = actor_link.incident_id
							WHERE actor_link.attacker_id = a.attacker_id
								AND actor_severity.severity_level IN ('high', 'severe', 'emergency')
						)
					END,
					'victim_incident_count', CASE
						WHEN v.victim_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT victim_link.incident_id)::int
							FROM incident_victims victim_link
							WHERE victim_link.victim_id = v.victim_id
						)
					END,
					'victim_high_impact_count', CASE
						WHEN v.victim_id IS NULL THEN NULL
						ELSE (
							SELECT count(DISTINCT victim_link.incident_id)::int
							FROM incident_victims victim_link
							JOIN incident_severity_assessments victim_severity ON victim_severity.incident_id = victim_link.incident_id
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
		`;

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
				data_formats: stringArray(record.impact.data_formats)
			},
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
		await sql.end({ timeout: 1 });
	}
};
