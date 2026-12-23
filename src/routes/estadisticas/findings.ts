/**
 * What each figure says, in one or two plain sentences computed from the data
 * on screen. They head the figures and travel with the shared images, so every
 * sentence must hold for any filter: a clause that no longer says anything
 * (one type left, no actors, too few cases) is dropped.
 */
import { evidenceLevelLabel, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
import type { Statistics } from '$lib/server/statistics';
import type { Lang } from '$lib/ui';

/** Below this many incidents a share says more about chance than about the group. */
export const ENOUGH = 10;

export type Phrase = { text: string; href?: string };

type Counted = { count: number };
const lower = (text: string) => text.charAt(0).toLocaleLowerCase() + text.slice(1);

export const percent = (n: number, total: number) => {
	const share = total ? (n / total) * 100 : 0;
	return share > 0 && share < 1 ? '<1%' : `${Math.round(share)}%`;
};

export function tally<T>(rows: T[], keyOf: (row: T) => string | null | undefined) {
	const counts = new Map<string, number>();
	for (const row of rows) {
		const key = keyOf(row);
		if (key) counts.set(key, (counts.get(key) ?? 0) + 1);
	}
	return counts;
}

/** The largest entry, unless it is tied: a tie has no "most frequent". */
function leader(counts: Map<string, number>) {
	const [first, second] = [...counts].sort((a, b) => b[1] - a[1]);
	return first && first[1] !== second?.[1] ? { key: first[0], count: first[1] } : null;
}
const clearFirst = <T extends Counted>(rows: T[]) => (rows.length > 1 && rows[0].count > rows[1].count ? rows[0] : null);

/** Sectors with their incidents, their most frequent type and their official statements. */
export function sectorsOf(data: Statistics) {
	const sectors = new Map<string, { sector: string; count: number; official: number; types: Map<string, number> }>();
	for (const row of data.bySectorType) {
		const entry = sectors.get(row.sector) ?? { sector: row.sector, count: 0, official: 0, types: new Map<string, number>() };
		entry.count += row.count;
		entry.official += row.official;
		entry.types.set(row.type, row.count);
		sectors.set(row.sector, entry);
	}
	return [...sectors.values()]
		.map(({ types, ...entry }) => ({ ...entry, top: leader(types) }))
		.sort((a, b) => b.count - a.count || a.sector.localeCompare(b.sector));
}

/** How each type splits by evidence level. */
export function levelsByType(data: Statistics) {
	return data.byAttackType.map(({ label, count }) => ({
		type: label,
		count,
		levels: tally(
			data.incidents.filter((i) => i.type === label),
			(i) => i.level
		)
	}));
}

export function findingsOf(data: Statistics, lang: Lang) {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	const fmt = (n: number) => formatNumber(n, lang);
	const type = (value: string) => lower(typeLabel(value, lang));
	const sector = (value: string) => lower(sectorLabel(value, lang));
	const total = data.summary.total_incidents;
	const incidents = (n: number) => `${fmt(n)} ${n === 1 ? L('incidente', 'incident') : L('incidentes', 'incidents')}`;
	/** "150 de 535 incidentes (28%)" */
	const outOf = (n: number, of = total) => `${fmt(n)} ${L('de', 'of')} ${incidents(of)} (${percent(n, of)})`;

	const years = tally(data.incidents, (i) => i.date?.slice(0, 4));
	const levels = new Map(data.byEvidenceLevel.map((r) => [r.label, r.count]));
	const confirmed = levels.get('confirmed') ?? 0;
	const claimed = levels.get('claimed') ?? 0;
	const topType = clearFirst(data.byAttackType);
	const sectors = sectorsOf(data).filter((s) => s.sector !== 'unknown');
	const topSector = clearFirst(sectors);

	/** The page in one breath; its key terms lead to their figures. */
	function summary(): Phrase[] {
		const first = [...years.keys()].sort()[0];
		const since = years.size > 1 ? L('Desde', 'Since') : L('En', 'In');
		const out: Phrase[] = [
			{ text: first ? `${since} ${first}, ${L('el registro documenta ', 'the registry documents ')}` : L('El registro documenta ', 'The registry documents ') },
			{ text: incidents(total), href: '#cuando' }
		];
		const targets = data.summary.total_victims;
		if (targets)
			out.push(
				{ text: L(' contra ', ' against ') },
				{ text: `${fmt(targets)} ${targets === 1 ? L('organización o persona', 'organization or person') : L('organizaciones y personas', 'organizations and people')}`, href: '#afectados' }
			);
		out.push({ text: '. ' });
		if (topType) out.push({ text: L('El tipo más frecuente es ', 'The most frequent type is ') }, { text: type(topType.label), href: '#tipos' }, { text: ` (${percent(topType.count, total)})` });
		if (topSector)
			out.push(
				{ text: topType ? L(' y el sector más afectado, ', ' and the most affected sector is ') : L('El sector más afectado es ', 'The most affected sector is ') },
				{ text: sector(topSector.sector), href: '#afectados' },
				{ text: ` (${percent(topSector.count, total)})` }
			);
		if (topType || topSector) out.push({ text: '. ' });
		if (confirmed && claimed && total >= ENOUGH)
			out.push(
				{ text: L('La víctima o una autoridad confirmó ', 'The victim or an authority confirmed ') },
				{ text: L(`el ${percent(confirmed, total)}`, `${percent(confirmed, total)}`), href: '#evidencia' },
				{ text: L(`; el ${percent(claimed, total)} sigue sin verificar.`, `; ${percent(claimed, total)} remain unverified.`) }
			);
		return out;
	}

	function activity() {
		const peak = leader(years);
		if (years.size < 2) return peak ? L(`${incidents(peak.count)} en ${peak.key}.`, `${incidents(peak.count)} in ${peak.key}.`) : '';
		if (!peak) return '';
		return L(`${peak.key} es el año con más registros: ${outOf(peak.count)}.`, `${peak.key} is the year with the most records: ${outOf(peak.count)}.`);
	}

	function types() {
		if (!topType) return '';
		const out = [L(`${typeLabel(topType.label, lang)} es el tipo más frecuente: ${outOf(topType.count)}.`, `${typeLabel(topType.label, lang)} is the most frequent type: ${outOf(topType.count)}.`)];
		// The last earlier year, with enough incidents, that a different type led.
		const before = [...years]
			.sort((a, b) => b[0].localeCompare(a[0]))
			.filter(([, count]) => count >= ENOUGH * 2)
			.map(([year]) => ({ year, top: leader(tally(data.incidents.filter((i) => i.date?.startsWith(year)), (i) => i.type)) }))
			.find(({ top }) => top && top.key !== topType.label);
		if (before?.top)
			out.push(L(`No siempre fue así: en ${before.year} predominó ${type(before.top.key)}.`, `It was not always so: in ${before.year}, ${type(before.top.key)} led.`));
		return out.join(' ');
	}

	function targets() {
		if (!topSector) return '';
		const name = sectorLabel(topSector.sector, lang);
		const out = [L(`${name} es el sector más afectado: ${outOf(topSector.count)}.`, `${name} is the most affected sector: ${outOf(topSector.count)}.`)];
		const others = sectors
			.slice(1)
			.filter((s) => s.count >= ENOUGH && s.top && s.top.key !== topSector.top?.key)
			.slice(0, 2);
		if (others.length)
			out.push(
				`${L('El ataque cambia con el sector: en', 'The attack changes with the sector: in')} ${others
					.map((s) => L(`${sector(s.sector)} predomina ${type(s.top!.key)}`, `${sector(s.sector)}, ${type(s.top!.key)} leads`))
					.join(L('; en ', '; in '))}.`
			);
		return out.join(' ');
	}

	function actors() {
		const without = total - data.attribution.with_actor;
		const main = (actorType: string) => {
			const rows = data.byActorType.filter((r) => r.actor_type === actorType);
			const all = rows.reduce((n, r) => n + r.count, 0);
			const first = clearFirst(rows);
			return first && all >= ENOUGH ? type(first.type) : null;
		};
		const criminal = main('criminal');
		const hacktivist = main('hacktivist');
		return [
			without ? L(`En ${outOf(without)} no se conoce al responsable.`, `In ${outOf(without)}, who did it is unknown.`) : '',
			criminal && hacktivist && criminal !== hacktivist
				? L(
						`Cuando se señala a alguien, los criminales aparecen sobre todo en ${criminal}; los hacktivistas, en ${hacktivist}.`,
						`When someone is named, criminals appear mostly in ${criminal}; hacktivists, in ${hacktivist}.`
					)
				: ''
		]
			.filter(Boolean)
			.join(' ');
	}

	function evidence() {
		const out: string[] = [];
		if (claimed) out.push(L(`${outOf(claimed)} ${claimed === 1 ? 'sigue' : 'siguen'} sin verificar.`, `${outOf(claimed)} remain unverified.`));
		const rates = levelsByType(data)
			.filter((row) => row.count >= ENOUGH * 2 && row.type !== 'undetermined')
			.map((row) => ({ ...row, confirmed: row.levels.get('confirmed') ?? 0 }))
			.sort((a, b) => b.confirmed / b.count - a.confirmed / a.count);
		const [best, worst] = [rates[0], rates.at(-1)];
		if (best && worst && best.confirmed / best.count - worst.confirmed / worst.count > 0.2)
			out.push(
				L(
					`Depende mucho del tipo: en ${type(best.type)} está confirmado el ${percent(best.confirmed, best.count)}; en ${type(worst.type)}, el ${percent(worst.confirmed, worst.count)}.`,
					`It depends heavily on the type: ${percent(best.confirmed, best.count)} of ${type(best.type)} is confirmed; of ${type(worst.type)}, ${percent(worst.confirmed, worst.count)}.`
				)
			);
		return out.join(' ');
	}

	function theft() {
		const claims = data.incidents.filter((i) => i.theft_claimed).length;
		const proven = data.incidents.filter((i) => i.theft_claimed && i.theft_confirmed).length;
		return {
			claims,
			proven,
			text: L(
				`${incidents(claims)} ${claims === 1 ? 'incluye' : 'incluyen'} un reclamo de robo de datos. ${proven ? `El robo está confirmado en ${fmt(proven)}.` : 'En ninguno está confirmado el robo.'}`,
				`${incidents(claims)} ${claims === 1 ? 'includes' : 'include'} a claim of stolen data. ${proven ? `The theft is confirmed in ${fmt(proven)}.` : 'The theft is confirmed in none.'}`
			)
		};
	}

	function response() {
		const answered = data.incidents.filter((i) => i.official).length;
		const out = [L(`En ${outOf(answered)} consta un comunicado oficial de la parte afectada.`, `In ${outOf(answered)} there is an official statement from the affected party on record.`)];
		const rates = sectors.filter((s) => s.count >= ENOUGH * 2).sort((a, b) => b.official / b.count - a.official / a.count);
		const [best, worst] = [rates[0], rates.at(-1)];
		if (best && worst && best.official / best.count - worst.official / worst.count > 0.2)
			out.push(
				L(
					`Por sector, la proporción más alta es la de ${sector(best.sector)} (${percent(best.official, best.count)}) y la más baja, la de ${sector(worst.sector)} (${percent(worst.official, worst.count)}).`,
					`By sector, the highest share is ${sector(best.sector)} (${percent(best.official, best.count)}) and the lowest, ${sector(worst.sector)} (${percent(worst.official, worst.count)}).`
				)
			);
		return out.join(' ');
	}

	function sources() {
		const { avg, one } = data.sourcesPerIncident;
		const average = new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US', { maximumFractionDigits: 1 }).format(avg);
		const out = [L(`${fmt(data.summary.total_sources)} fuentes citadas, ${average} por incidente en promedio.`, `${fmt(data.summary.total_sources)} cited sources, ${average} per incident on average.`)];
		if (one) out.push(L(`${incidents(one)} ${one === 1 ? 'depende' : 'dependen'} de una sola.`, `${incidents(one)} ${one === 1 ? 'depends' : 'depend'} on a single one.`));
		return out.join(' ');
	}

	function technical() {
		return L(`${outOf(data.attackCoverage.with_technique)} ${data.attackCoverage.with_technique === 1 ? 'tiene' : 'tienen'} al menos una técnica documentada.`, `${outOf(data.attackCoverage.with_technique)} ${data.attackCoverage.with_technique === 1 ? 'has' : 'have'} at least one documented technique.`);
	}

	return { summary, activity, types, targets, actors, evidence, theft, response, sources, technical };
}

/** "1 confirmado, 12 corroborados": a reading of a column or a bar. */
export const levelsText = (levels: Map<string, number>, order: readonly string[], lang: Lang) =>
	order
		.filter((level) => levels.get(level))
		.map((level) => {
			const n = levels.get(level) ?? 0;
			return `${formatNumber(n, lang)} ${lower(evidenceLevelLabel(level, lang))}${lang === 'es' && n !== 1 ? 's' : ''}`;
		})
		.join(', ');

/** Incidents by type with a criminal and with a hacktivist actor. */
export function splitOf(data: Statistics) {
	const count = (actorType: string, type: string) => data.byActorType.find((r) => r.actor_type === actorType && r.type === type)?.count ?? 0;
	const rows = data.byAttackType
		.map(({ label }) => ({ type: label, criminal: count('criminal', label), hacktivist: count('hacktivist', label) }))
		.filter((row) => row.criminal + row.hacktivist > 0);
	const lean = (row: (typeof rows)[number]) => row.criminal - row.hacktivist;
	return {
		rows: rows.sort((a, b) => lean(b) - lean(a)),
		criminal: rows.reduce((n, row) => n + row.criminal, 0),
		hacktivist: rows.reduce((n, row) => n + row.hacktivist, 0)
	};
}
