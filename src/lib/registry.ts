import type { Lang } from '$lib/ui';
import { formatNumber } from '$lib/i18n';

export type RegistryStatus = 'included' | 'pending_verification' | 'excluded';

export function registryCopy(lang: Lang) {
	return lang === 'es' ? {
		title: 'Reclamos y registros excluidos',
		intro: 'Documentación conservada fuera del listado principal y sus estadísticas. Un reclamo pendiente puede incorporarse si aparece evidencia suficiente; un registro excluido conserva la explicación de la decisión.',
		outside: 'Fuera del registro principal y sus estadísticas',
		back: 'Ver incidentes del registro principal',
		all: 'Todos', search: 'Buscar registros', filter: 'Estado', apply: 'Filtrar',
		empty: 'No hay registros que coincidan con estos filtros.',
		previous: 'Anterior', next: 'Siguiente', reason: 'Motivo de la decisión',
		included: 'Incluido en el registro',
		pending_verification: 'Pendiente de verificación',
		excluded: 'Excluido / contextual',
		sources: (n: number) => n === 1 ? '1 fuente conservada' : `${formatNumber(n, lang)} fuentes conservadas`,
		page: (n: number, total: number) => `Página ${formatNumber(n, lang)} de ${formatNumber(total, lang)}`,
		count: (n: number) => `${formatNumber(n, lang)} ${n === 1 ? 'registro' : 'registros'} fuera del listado principal`
	} : {
		title: 'Claims and excluded records',
		intro: 'Documentation preserved outside the main incident list and its statistics. A pending claim can be included if sufficient evidence emerges; an excluded record retains the explanation for its disposition.',
		outside: 'Outside the main registry and its statistics',
		back: 'View main-registry incidents',
		all: 'All', search: 'Search records', filter: 'Status', apply: 'Filter',
		empty: 'No records match these filters.',
		previous: 'Previous', next: 'Next', reason: 'Reason for the decision',
		included: 'Included in the registry',
		pending_verification: 'Pending verification',
		excluded: 'Excluded / contextual',
		sources: (n: number) => n === 1 ? '1 preserved source' : `${formatNumber(n, lang)} preserved sources`,
		page: (n: number, total: number) => `Page ${formatNumber(n, lang)} of ${formatNumber(total, lang)}`,
		count: (n: number) => `${formatNumber(n, lang)} ${n === 1 ? 'record' : 'records'} outside the main list`
	};
}

export function registryReasonLabel(code: string, lang: Lang) {
	const reasons: Record<string, [string, string]> = {
		awaiting_review: ['Pendiente de revisión editorial', 'Awaiting editorial review'],
		registry_criteria_met: ['Cumple los criterios del registro', 'Meets registry criteria'],
		insufficient_evidence: ['Evidencia insuficiente', 'Insufficient evidence'],
		duplicate_record: ['Registro duplicado', 'Duplicate record'],
		aggregate_record: ['Resumen de múltiples incidentes', 'Multi-incident summary'],
		possible_duplicate: ['Posible duplicado: relación por resolver', 'Possible duplicate: relationship unresolved'],
		event_identity_unresolved: ['Límites del incidente sin resolver', 'Incident boundaries unresolved'],
		debunked_claim: ['Reclamo desmentido', 'Debunked claim'],
		no_incident_described: ['No describe un incidente', 'No incident described'],
		maintenance_notice: ['Aviso de mantenimiento sin evidencia de incidente', 'Maintenance notice without incident evidence'],
		technical_failure: ['Falla técnica sin vínculo cibernético establecido', 'Technical fault without an established cyber connection'],
		outside_scope: ['Contexto fuera del alcance principal', 'Context outside the main scope']
	};
	return reasons[code]?.[lang === 'es' ? 0 : 1] ?? (lang === 'es' ? 'Decisión editorial' : 'Editorial decision');
}
