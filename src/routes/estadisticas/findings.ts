/**
 * What each figure says, in one or two plain sentences computed from the data
 * on screen. They head the figures and travel with the shared images, so every
 * sentence must hold for any filter: a clause that no longer says anything
 * (one type left, no actors, too few cases) is dropped.
 */
import { amountText, exposureTotals, roundAmount } from '$lib/exposure';
import { evidenceLevelLabel, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
import type { Statistics } from '$lib/server/statistics';
import type { Lang } from '$lib/ui';

/** Below this many incidents a share says more about chance than about the group. */
export const ENOUGH = 10;

type Incident = Statistics['incidents'][number];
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
	const monthName = (month: string) => new Intl.DateTimeFormat(lang === 'es' ? 'es-VE' : 'en-US', { month: 'long', year: 'numeric', timeZone: 'UTC' }).format(new Date(`${month}-01T00:00:00Z`));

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

	/** Whether two months hold much of everything recorded. */
	function peaks() {
		const top = peaksOf(data).slice(0, 2);
		const count = top.reduce((n, m) => n + m.count, 0);
		if (top.length < 2 || count / total < 0.15) return '';
		const [a, b] = top.map(({ month }) => month).sort().map(monthName);
		return L(`Dos meses, ${a} y ${b}, reúnen ${outOf(count)}.`, `Two months, ${a} and ${b}, hold ${outOf(count)}.`);
	}

	/** The sectors hit early in the record and the ones hit lately. */
	function sectorTime() {
		const rows = sectors
			.filter((s) => s.count >= ENOUGH * 2)
			.map(({ sector: key }) => {
				const own = data.incidents.flatMap((i) => (i.sectors.includes(key) && i.date ? Number(i.date.slice(0, 4)) : [])).sort((a, b) => a - b);
				return { key, early: own[Math.floor((own.length - 1) / 2)], late: own[Math.ceil((own.length - 1) / 2)] };
			});
		const first = rows.toSorted((a, b) => a.early - b.early)[0];
		const latest = rows.toSorted((a, b) => b.late - a.late)[0];
		if (!first || latest.late - first.early < 3) return '';
		return L(
			`La mitad de los incidentes contra ${sector(first.key)} es de ${first.early} o antes; la mitad de los de ${sector(latest.key)}, de ${latest.late} o después.`,
			`Half of the incidents against ${sector(first.key)} date from ${first.early} or earlier; half of those in ${sector(latest.key)}, from ${latest.late} or later.`
		);
	}

	function sides() {
		const { rows, left, right } = sidesOf(data);
		const top = (side: 'left' | 'right') => clearFirst(rows.map((row) => ({ type: row.type, count: row[side] })).sort((a, b) => b.count - a.count));
		const [state, business] = [top('left'), top('right')];
		if (left < ENOUGH || right < ENOUGH || !state || !business) return '';
		return L(
			`Contra el Estado, lo más frecuente es ${type(state.type)} (${percent(state.count, left)}); contra las empresas, ${type(business.type)} (${percent(business.count, right)}).`,
			`Against the State, the most frequent is ${type(state.type)} (${percent(state.count, left)}); against companies, ${type(business.type)} (${percent(business.count, right)}).`
		);
	}

	function repeats() {
		const { targets: again, incidents: hit } = data.repeats;
		const all = data.summary.total_victims;
		if (again < 2) return '';
		return L(
			`${fmt(again)} de los ${fmt(all)} objetivos fueron atacados más de una vez, y aparecen en ${outOf(hit)}.`,
			`${fmt(again)} of the ${fmt(all)} targets were attacked more than once, and appear in ${outOf(hit)}.`
		);
	}

	/** Who leads now and who led before. */
	function turn() {
		const rows = turnOf(data).filter((y) => y.criminal + y.hacktivist >= ENOUGH * 2 && y.criminal !== y.hacktivist);
		const leads = (y: (typeof rows)[number]) => y.criminal > y.hacktivist;
		const now = rows.at(-1);
		const before = now && rows.findLast((y) => leads(y) !== leads(now));
		if (!now || !before) return '';
		const say = (y: typeof now) => {
			const [more, less] = leads(y) ? [y.criminal, y.hacktivist] : [y.hacktivist, y.criminal];
			return { who: leads(y) ? L('los criminales', 'criminals') : L('los hacktivistas', 'hacktivists'), vs: L(`${fmt(more)} incidentes frente a ${fmt(less)}`, `${fmt(more)} incidents to ${fmt(less)}`) };
		};
		const [a, b] = [say(before), say(now)];
		return L(`En ${before.year} predominaban ${a.who} (${a.vs}); en ${now.year}, ${b.who} (${b.vs}).`, `In ${before.year}, ${a.who} led (${a.vs}); in ${now.year}, ${b.who} did (${b.vs}).`);
	}

	function newcomers() {
		const { actors: all, actors_once: once } = data.repeats;
		if (all < ENOUGH || !once) return '';
		return L(`${fmt(once)} de los ${fmt(all)} actores señalados aparecen una sola vez.`, `${fmt(once)} of the ${fmt(all)} named actors appear only once.`);
	}

	/** The share a year holds of something, from its best year to the latest. */
	function fall(shareOf: (rows: Incident[]) => number) {
		const rows = [...years]
			.filter(([, count]) => count >= ENOUGH * 2)
			.sort((a, b) => a[0].localeCompare(b[0]))
			.map(([year]) => {
				const own = data.incidents.filter((i) => i.date?.startsWith(year));
				return { year, n: shareOf(own), of: own.length };
			});
		const now = rows.at(-1);
		const best = rows.slice(0, -1).toSorted((a, b) => b.n / b.of - a.n / a.of)[0];
		return now && best && best.n / best.of - now.n / now.of > 0.2 ? { best, now } : null;
	}

	function levelTrend() {
		const change = fall((rows) => rows.filter((i) => i.level === 'confirmed').length);
		if (!change) return '';
		const { best, now } = change;
		return L(`En ${best.year} se confirmó el ${percent(best.n, best.of)}; en ${now.year}, el ${percent(now.n, now.of)}.`, `In ${best.year}, ${percent(best.n, best.of)} were confirmed; in ${now.year}, ${percent(now.n, now.of)}.`);
	}

	function sourceTrend() {
		const change = fall((rows) => rows.filter((i) => i.sources.includes('media_report')).length);
		if (!change) return '';
		const { best, now } = change;
		return L(
			`En ${best.year}, el ${percent(best.n, best.of)} de los incidentes tenía algún reporte de prensa; en ${now.year}, el ${percent(now.n, now.of)}.`,
			`In ${best.year}, ${percent(best.n, best.of)} of the incidents had a press report; in ${now.year}, ${percent(now.n, now.of)}.`
		);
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
		if (claimed) out.push(L(`${outOf(claimed)} ${claimed === 1 ? 'sigue' : 'siguen'} sin verificar.`, `${outOf(claimed)} ${claimed === 1 ? 'remains' : 'remain'} unverified.`));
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
				`${incidents(claims)} ${claims === 1 ? 'incluye' : 'incluyen'} un reclamo de robo de datos. El afectado o una autoridad ${proven ? `confirmó la exposición en ${fmt(proven)}` : 'no confirmó la exposición en ninguno'}.`,
				`${incidents(claims)} ${claims === 1 ? 'includes' : 'include'} a claim of stolen data. The affected party or an authority confirmed the exposure in ${proven ? fmt(proven) : 'none'}.`
			)
		};
	}

	/** How much data, without adding what is claimed to what is confirmed. */
	function volume() {
		const totals = exposureTotals(data.incidents);
		const { claimed, confirmed } = totals;
		const out: string[] = [];
		if (claimed.incidents)
			out.push(
				L(
					`En ${incidents(claimed.incidents)} se reclama una cantidad: ${claimed.incidents === 1 ? '' : 'suman '}${amountText(claimed.total, claimed.unit, lang)}${claimed.distinct < claimed.total ? `, o ${roundAmount(claimed.distinct, lang)} si solo se cuenta una vez lo que podría repetirse` : ''}.`,
					`${incidents(claimed.incidents)} ${claimed.incidents === 1 ? 'claims' : 'claim'} an amount: ${amountText(claimed.total, claimed.unit, lang)}${claimed.incidents === 1 ? '' : ' in all'}${claimed.distinct < claimed.total ? `, or ${roundAmount(claimed.distinct, lang)} if what may be repeated is counted once` : ''}.`
				)
			);
		if (claimed.incidents > 1)
			out.push(
				L(
					`El mayor reclamo es de ${roundAmount(claimed.largest, lang)}; sin él quedan ${roundAmount(claimed.withoutLargest, lang)}.`,
					`The largest claim is ${roundAmount(claimed.largest, lang)}; without it, ${roundAmount(claimed.withoutLargest, lang)} remain.`
				)
			);
		out.push(
			confirmed.incidents
				? L(`Lo confirmado son ${amountText(confirmed.total, confirmed.unit, lang)}, en ${incidents(confirmed.incidents)}.`, `What is confirmed is ${amountText(confirmed.total, confirmed.unit, lang)}, in ${incidents(confirmed.incidents)}.`)
				: L('Ninguna cantidad está confirmada.', 'No amount is confirmed.')
		);
		return { ...totals, text: out.join(' ') };
	}

	function response() {
		const answered = data.incidents.filter((i) => i.official).length;
		const out = [L(`En ${outOf(answered)} consta un comunicado oficial de la parte afectada.`, `In ${outOf(answered)} there is an official statement from the affected party on record.`)];
		const rates = officialByType(data).filter((r) => r.count >= ENOUGH * 2 && r.type !== 'undetermined');
		const [best, worst] = [rates[0], rates.at(-1)];
		if (best && worst && best.official / best.count - worst.official / worst.count > 0.2)
			out.push(
				L(
					`Es lo habitual en ${type(best.type)} (${percent(best.official, best.count)}) y casi nunca ocurre en ${type(worst.type)} (${percent(worst.official, worst.count)}).`,
					`It is usual in ${type(best.type)} (${percent(best.official, best.count)}) and rare in ${type(worst.type)} (${percent(worst.official, worst.count)}).`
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

	return { summary, activity, peaks, types, targets, sectorTime, sides, repeats, actors, turn, newcomers, evidence, levelTrend, theft, volume, response, sources, sourceTrend, technical };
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

/** Incidents by type on two sides, from the one that leans most to the left to the one that leans most to the right; the undetermined close. */
function splitBy(data: Statistics, left: (i: Incident) => boolean, right: (i: Incident) => boolean) {
	const rows = data.byAttackType
		.map(({ label }) => {
			const own = data.incidents.filter((i) => i.type === label);
			return { type: label, left: own.filter(left).length, right: own.filter(right).length };
		})
		.filter((row) => row.left + row.right > 0)
		.sort((a, b) => Number(a.type === 'undetermined') - Number(b.type === 'undetermined') || b.left - b.right - (a.left - a.right));
	return { rows, left: rows.reduce((n, row) => n + row.left, 0), right: rows.reduce((n, row) => n + row.right, 0) };
}
export type Split = ReturnType<typeof splitBy>;

export const STATE_ORGS = ['government', 'state_owned'];
/** Criminals against hacktivists. */
export const splitOf = (data: Statistics) => splitBy(data, (i) => i.actor_types.includes('criminal'), (i) => i.actor_types.includes('hacktivist'));
/** Public bodies and state companies against private ones. */
export const sidesOf = (data: Statistics) => splitBy(data, (i) => i.orgs.some((org) => STATE_ORGS.includes(org)), (i) => i.orgs.includes('private'));

/** Every year between the first and the last, with or without incidents. */
export function yearsOf(incidents: { date: string | null }[]) {
	const all = incidents.flatMap((i) => (i.date ? Number(i.date.slice(0, 4)) : []));
	if (!all.length) return [];
	const first = Math.min(...all);
	return Array.from({ length: Math.max(...all) - first + 1 }, (_, i) => String(first + i));
}
/** The unit the registry's timeline opens with: a single year reads better by month. */
export const unitOf = (incidents: { date: string | null }[]) => (yearsOf(incidents).length > 1 ? 'year' : 'month');
export const inYear = (data: Statistics, year: string) => data.incidents.filter((i) => i.date?.startsWith(year));

export const turnOf = (data: Statistics) =>
	yearsOf(data.incidents).map((year) => {
		const own = inYear(data, year);
		const of = (kind: string) => own.filter((i) => i.actor_types.includes(kind)).length;
		return { year, criminal: of('criminal'), hacktivist: of('hacktivist') };
	});

/** Official statements by type, from the most to the least usual. */
export const officialByType = (data: Statistics) =>
	data.byAttackType
		.map(({ label, count }) => ({ type: label, count, official: data.incidents.filter((i) => i.type === label && i.official).length }))
		.sort((a, b) => b.official / b.count - a.official / a.count || b.count - a.count);

/** Every month from the first incident to the last. */
export function monthsOf(data: Statistics) {
	const counts = tally(data.incidents, (i) => i.date?.slice(0, 7));
	const known = [...counts.keys()].sort();
	if (!known.length) return [];
	const index = (month: string) => Number(month.slice(0, 4)) * 12 + Number(month.slice(5, 7)) - 1;
	const first = index(known[0]);
	return Array.from({ length: index(known[known.length - 1]) - first + 1 }, (_, i) => {
		const month = `${Math.floor((first + i) / 12)}-${String(((first + i) % 12) + 1).padStart(2, '0')}`;
		return { month, count: counts.get(month) ?? 0 };
	});
}

/** The months that stand out, at least a year apart, with who and what filled them. */
export function peaksOf(data: Statistics) {
	const months = monthsOf(data).map((m, at) => ({ ...m, at }));
	const chosen: typeof months = [];
	for (const m of months.toSorted((a, b) => b.count - a.count || a.at - b.at)) {
		if (m.count < ENOUGH || chosen.length === 3) break;
		if (chosen.every((c) => Math.abs(c.at - m.at) >= 12)) chosen.push(m);
	}
	return chosen.map((m) => {
		const own = data.incidents.filter((i) => i.date?.startsWith(m.month));
		const first = (counts: Map<string, number>) => [...counts].sort((a, b) => b[1] - a[1])[0];
		const count = (keysOf: (i: Incident) => (string | number)[]) => {
			const counts = new Map<string, number>();
			for (const i of own) for (const key of keysOf(i)) counts.set(String(key), (counts.get(String(key)) ?? 0) + 1);
			return first(counts);
		};
		const actor = count((i) => i.actors);
		const campaign = count((i) => i.campaigns);
		return {
			...m,
			type: count((i) => [i.type])[0],
			// Named only when they explain the month, not when they merely appear in it.
			actor: actor && actor[1] / m.count >= 0.3 ? { name: data.byAttacker[Number(actor[0])].label, count: actor[1] } : null,
			campaign: campaign && campaign[1] >= ENOUGH ? { ...data.campaigns.find((c) => c.id === campaign[0])!, count: campaign[1] } : null
		};
	});
}
