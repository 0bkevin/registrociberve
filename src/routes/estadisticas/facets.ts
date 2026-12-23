/** The page's filters: URL parameters, their options and how each reads. */
import {
	actorTypeLabel,
	assetTypeLabel,
	attackTacticLabel,
	criticalityLabel,
	evidenceLevelLabel,
	evidenceLevelLetter,
	motivationLabel,
	orgTypeLabel,
	sectorLabel,
	technicalDescriptorLabel,
	typeLabel
} from '$lib/i18n';
import type { StatsFilterOptions } from '$lib/server/statistics';
import type { Lang } from '$lib/ui';

/** URL parameter → its key in the filters the server parsed. */
export const FILTER_KEYS = {
	type: 'type',
	level: 'level',
	asset: 'asset',
	tactic: 'tactic',
	technique: 'technique',
	scope: 'scope',
	sector: 'sector',
	org: 'org',
	victim: 'victim',
	criticality: 'criticality',
	public_service: 'publicService',
	actor: 'actor',
	actor_type: 'actorType',
	motivation: 'motivation',
	attribution_confidence: 'attributionConfidence',
	source: 'source',
	source_count: 'sourceCount',
	lag: 'lag',
	response: 'response',
	response_delay: 'responseDelay',
	publisher: 'publisher',
	evidence: 'evidence',
	exposed: 'exposed',
	data_type: 'dataType',
	impact_dim: 'impactDim',
	must: 'must'
} as const;
export type FacetParam = keyof typeof FILTER_KEYS;
export const isFacetParam = (name: string): name is FacetParam => name in FILTER_KEYS;
export const facetParams = Object.keys(FILTER_KEYS).filter(isFacetParam);

type Names = Record<string, [es: string, en: string]>;

const BUCKETS: Names = {
	'0': ['0 fuentes', '0 sources'],
	'1': ['1 fuente', '1 source'],
	'2_3': ['2 a 3', '2 to 3'],
	'4_5': ['4 a 5', '4 to 5'],
	'6_plus': ['6+', '6+'],
	under_100k: ['<100k', '<100k'],
	'100k_1m': ['100k–1M', '100k–1M'],
	'1m_10m': ['1M–10M', '1M–10M'],
	'10m_plus': ['10M+', '10M+']
};
const DELAYS: Names = {
	before_claim: ['Antes del reclamo', 'Before claim'],
	same_day: ['Mismo día', 'Same day'],
	'1_7_days': ['1–7 días', '1–7 days'],
	'8_30_days': ['8–30 días', '8–30 days'],
	'31_plus_days': ['31+ días', '31+ days']
};
const CONFIDENCE: Names = { high: ['Alta', 'High'], medium: ['Media', 'Medium'], low: ['Baja', 'Low'], unknown: ['Desconocida', 'Unknown'] };
const PUBLIC_SERVICE: Names = { yes: ['Servicio público', 'Public service'], no: ['Otros objetivos', 'Other targets'] };
const IMPACT: Names = {
	confidentiality: ['Confidencialidad', 'Confidentiality'],
	integrity: ['Integridad', 'Integrity'],
	availability: ['Disponibilidad', 'Availability'],
	data: ['Datos', 'Data'],
	people: ['Personas', 'People'],
	systems: ['Sistemas', 'Systems'],
	money: ['Dinero', 'Money'],
	service_availability: ['Servicio disponible', 'Service availability']
};
const SCOPE: Names = {
	single_user: ['Un usuario', 'Single user'],
	multiple_users: ['Varios usuarios', 'Multiple users'],
	single_system: ['Un sistema', 'Single system'],
	multiple_systems: ['Varios sistemas', 'Multiple systems'],
	organization: ['Organización', 'Organization'],
	sector: ['Sector', 'Sector'],
	cross_sector: ['Varios sectores', 'Cross-sector'],
	national: ['Nacional', 'National']
};
const SOURCES: Names = {
	official_statement: ['Comunicado oficial', 'Official statement'],
	media_report: ['Reporte de medios', 'Media report'],
	threat_actor_claim: ['Reclamo de actor', 'Threat actor claim'],
	security_research: ['Investigación de seguridad', 'Security research'],
	public_record: ['Registro público', 'Public record'],
	social_media: ['Redes sociales', 'Social media'],
	archive: ['Archivo', 'Archive'],
	other: ['Otro', 'Other']
};
const RESPONSE: Names = { responded: ['Respondió', 'Responded'], no_response: ['Sin respuesta', 'No response'] };
const EVIDENCE: Names = {
	with_official_source: ['Con fuente oficial', 'With official source'],
	strong_evidence_bundle: ['Evidencia robusta', 'Strong evidence bundle'],
	two_plus_high_confidence: ['2+ fuentes de alta confianza', '2+ high-confidence sources'],
	actor_claim_no_official: ['Solo reclamo de actor', 'Actor claim only']
};
const MUST: Names = {
	official_response: ['Respuesta oficial', 'Official response'],
	official_source: ['Fuente oficial', 'Official source'],
	archived_source: ['Fuente archivada', 'Archived source'],
	high_confidence_source: ['Fuente de alta confianza', 'High-confidence source'],
	two_plus_sources: ['2+ fuentes', '2+ sources'],
	service_disrupted: ['Interrupción de servicio', 'Service disruption'],
	exfiltration_claimed: ['Robo de datos reclamado', 'Data theft claimed'],
	exfiltration_confirmed: ['Exposición de datos confirmada', 'Data exposure confirmed'],
	exposed_records: ['Cantidad de datos', 'Amount of data']
};

const humanize = (value: string, lang: Lang) => (value === 'unknown' ? (lang === 'es' ? 'Desconocido' : 'Unknown') : value.replaceAll('_', ' '));
const from = (names: Names) => (value: string, lang: Lang) => names[value]?.[lang === 'es' ? 0 : 1] ?? humanize(value, lang);

export const sourceCategoryLabel = from(SOURCES);
/** Values of the filters that are reached from another page or an old link, without a menu. */
export const looseLabel = (param: FacetParam, value: string, lang: Lang) => (param === 'data_type' ? technicalDescriptorLabel(value, lang) : humanize(value, lang));

export type Facet = { param: FacetParam; label: string; options: { value: string; label: string }[] };

export type FacetGroup = { title: string; facets: Facet[] };

export function facetGroups(all: StatsFilterOptions, lang: Lang): FacetGroup[] {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	const facet = (param: FacetParam, label: string, values: string[], read: (value: string, lang: Lang) => string): Facet => ({
		param,
		label,
		options: values.map((value) => ({ value, label: read(value, lang) }))
	});
	const asIs = (value: string) => value;
	return [
		{
			title: L('Incidente', 'Incident'),
			facets: [
				facet('type', L('Tipo', 'Type'), all.types, typeLabel),
				facet('level', L('Nivel de evidencia', 'Evidence level'), all.evidenceLevels, (value) => `${evidenceLevelLetter(value)} · ${evidenceLevelLabel(value, lang)}`),
				facet('asset', L('Activo afectado', 'Affected asset'), all.assetTypes, assetTypeLabel),
				facet('scope', L('Alcance', 'Scope'), all.affectedScopes, from(SCOPE)),
				facet('tactic', L('Táctica ATT&CK', 'ATT&CK tactic'), all.tactics, attackTacticLabel),
				// ATT&CK technique names stay in their official English form.
				{ param: 'technique', label: L('Técnica ATT&CK', 'ATT&CK technique'), options: all.techniques.map(({ value, label }) => ({ value, label: `${value} · ${label}` })) }
			]
		},
		{
			title: L('Objetivo', 'Target'),
			facets: [
				facet('sector', 'Sector', all.sectors, sectorLabel),
				facet('org', L('Organización', 'Organization'), all.orgTypes, orgTypeLabel),
				facet('victim', L('Objetivo', 'Target'), all.victims, asIs),
				facet('criticality', L('Criticidad', 'Criticality'), all.criticalities, criticalityLabel),
				facet('public_service', L('Servicio público', 'Public service'), Object.keys(PUBLIC_SERVICE), from(PUBLIC_SERVICE))
			]
		},
		{
			title: 'Actor',
			facets: [
				facet('actor', 'Actor', all.actors, asIs),
				facet('actor_type', L('Tipo de actor', 'Actor type'), all.actorTypes, actorTypeLabel),
				facet('motivation', L('Motivación', 'Motivation'), all.motivations, motivationLabel),
				facet('attribution_confidence', L('Confianza atribución', 'Attribution confidence'), all.attributionConfidences, from(CONFIDENCE))
			]
		},
		{
			title: L('Evidencia', 'Evidence'),
			facets: [
				facet('source', L('Tiene fuente', 'Has source'), all.sourceCategories, sourceCategoryLabel),
				facet('source_count', L('Fuentes', 'Sources'), ['0', '1', '2_3', '4_5', '6_plus'], from(BUCKETS)),
				facet('evidence', L('Evidencia', 'Evidence'), Object.keys(EVIDENCE), from(EVIDENCE)),
				facet('must', L('Debe incluir', 'Must include'), Object.keys(MUST), from(MUST))
			]
		},
		{
			title: L('Impacto y respuesta', 'Impact and response'),
			facets: [
				facet('impact_dim', L('Dimensión de impacto', 'Impact dimension'), Object.keys(IMPACT), from(IMPACT)),
				facet('exposed', L('Registros', 'Records'), ['under_100k', '100k_1m', '1m_10m', '10m_plus'], from(BUCKETS)),
				facet('lag', L('Demora', 'Delay'), ['before_claim', 'same_day', '1_7_days', '8_30_days', '31_plus_days'], from(DELAYS)),
				facet('response', L('Respuesta', 'Response'), ['responded', 'no_response', 'unknown'], from(RESPONSE)),
				facet('response_delay', L('Demora respuesta', 'Response delay'), ['same_day', '1_7_days', '8_30_days', '31_plus_days'], from(DELAYS))
			]
		}
	];
}
