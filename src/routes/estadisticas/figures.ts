/**
 * What the page draws: the rows of its rankings and, for every figure, its
 * title, the sentence that goes with it, its shared image and its data as a
 * table. All of it follows the filters.
 */
import type { EChartsOption } from 'echarts';

import { bandsBetween, horizontalBar, mix, shareLines, stackedBars, type ChartFilterMeta, type ChartTokens, type Row } from '$lib/components/charts/statsOptions';
import { actorTypeLabel, assetTypeLabel, EVIDENCE_LEVELS, evidenceLevelLabel, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
import { localizedPath } from '$lib/seo';
import type { Statistics } from '$lib/server/statistics';
import type { Lang } from '$lib/ui';
import { sourceCategoryLabel, type FacetParam } from './facets';
import { ENOUGH, findingsOf, inYear, levelsByType, monthsOf, officialByType, percent, sectorsOf, sidesOf, splitOf, tally, turnOf, yearsOf } from './findings';
import { DIMS, flowOf, NONE, REST, type ActorView, type Dim } from './flow';
import type { RankRow } from './RankBars.svelte';
import type { TimelineRow } from './Timelines.svelte';
import type { YearRow } from './YearGrid.svelte';

export type Figure = {
	title: string;
	/** When the image draws less than the page does. */
	imageTitle?: string;
	/** What it says, in a sentence; also printed under the shared image. */
	finding?: string;
	option?: (tokens: ChartTokens) => EChartsOption;
	/** Its data, with a header row. */
	table: () => (string | number)[][];
};

export const by = (param: FacetParam, value: string): ChartFilterMeta => ({ filters: [{ param, values: [value] }] });

/** Kinds of source, as the share of each year's incidents that has one. */
export type SourceTrend = { years: number[]; lines: { key: string; label: string; shares: number[] }[] };

function sourceTrendOf(data: Statistics, lang: Lang): SourceTrend {
	const years = yearsOf(data.incidents)
		.map((year) => ({ year: Number(year), own: inYear(data, year) }))
		.filter(({ own }) => own.length >= ENOUGH);
	const counts = new Map<string, number>();
	for (const i of data.incidents) for (const source of i.sources) if (source !== 'other' && source !== 'unknown') counts.set(source, (counts.get(source) ?? 0) + 1);
	const keys = [...counts].sort((a, b) => b[1] - a[1]).slice(0, 4).map(([key]) => key);
	return {
		years: years.map(({ year }) => year),
		lines: keys.map((key) => ({ key, label: sourceCategoryLabel(key, lang), shares: years.map(({ own }) => own.filter((i) => i.sources.includes(key)).length / own.length) }))
	};
}

/** The rows of the rankings and grids, each with the filter it stands for. */
export function rowsOf(data: Statistics, lang: Lang) {
	const fmt = (n: number) => formatNumber(n, lang);
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	const sectors = sectorsOf(data);
	const yearsBy = (has: (i: Statistics['incidents'][number]) => boolean) => tally(data.incidents.filter(has), (i) => i.date?.slice(0, 4));

	const entities = (rows: Statistics['byVictim'], place: 'victims' | 'actors', param: FacetParam, base: string): TimelineRow[] =>
		rows.map(({ label, count, id, logo }, at) => ({
			label,
			value: count,
			logo,
			filter: by(param, label),
			href: id ? localizedPath(`${base}/${id}`, lang) : undefined,
			months: tally(data.incidents.filter((i) => i[place].includes(at)), (i) => i.date?.slice(0, 7))
		}));

	const meaning: Record<string, string> = {
		data_leak: L('Alguien publica o vende datos de la organización.', 'Someone publishes or sells the organization’s data.'),
		service_disruption: L('Un sitio o servicio deja de funcionar.', 'A site or service stops working.'),
		ransomware: L('Bloquean o roban información y exigen un pago.', 'Information is locked or stolen for a ransom.'),
		defacement: L('Cambian el contenido de una página.', 'The content of a page is changed.'),
		account_takeover: L('Otra persona toma el control de una cuenta.', 'Someone else takes control of an account.'),
		intrusion: L('Entran a un sistema sin permiso.', 'Someone enters a system without permission.'),
		fraud: L('Se hacen pasar por la organización para engañar.', 'Someone poses as the organization to deceive.'),
		undetermined: L('Las fuentes no permiten saberlo.', 'The sources do not say enough to tell.')
	};

	// A rate over a handful of cases misleads, so small groups stay out while there are larger ones.
	const enough = <T extends { count: number }>(rows: T[]) => {
		const large = rows.filter((r) => r.count >= ENOUGH);
		return large.length ? large : rows;
	};

	return {
		types: data.byAttackType.map(({ label, count }): YearRow => ({ key: label, label: typeLabel(label, lang), glyph: label, meaning: meaning[label], count, years: yearsBy((i) => i.type === label) })),
		sectors: sectors
			.filter((s) => s.sector !== 'unknown')
			.map(
				({ sector, count, top }): YearRow => ({
					key: sector,
					label: sectorLabel(sector, lang),
					meaning: top && count >= ENOUGH ? L(`Lo más frecuente: ${typeLabel(top.key, lang).toLowerCase()} (${fmt(top.count)})`, `Most frequent: ${typeLabel(top.key, lang).toLowerCase()} (${fmt(top.count)})`) : undefined,
					count,
					years: yearsBy((i) => i.sectors.includes(sector))
				})
			),
		victims: entities(data.byVictim, 'victims', 'victim', '/victimas'),
		actors: entities(data.byAttacker, 'actors', 'actor', '/atacantes'),
		officialBySector: enough(sectors)
			.toSorted((a, b) => b.official / b.count - a.official / a.count || b.count - a.count)
			.map(({ sector, count, official }): RankRow => ({ label: sectorLabel(sector, lang), value: official, of: count, filter: by('sector', sector) })),
		officialByType: enough(officialByType(data)).map(({ type, count, official }): RankRow => ({ label: typeLabel(type, lang), glyph: type, value: official, of: count, filter: by('type', type) })),
		sources: data.bySourceCategory.map((r): RankRow => ({ label: sourceCategoryLabel(r.label, lang), value: r.count, filter: by('source', r.label) })),
		assets: data.byPrimaryAsset.map((r): RankRow => ({ label: assetTypeLabel(r.label, lang), value: r.count, filter: by('asset', r.label) }))
	};
}

/** What a name in the flow reads as. */
export function flowLabel(dim: Dim, key: string, view: ActorView, lang: Lang) {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	if (key === NONE) return L('Sin actor señalado', 'No named actor');
	if (key === REST) return dim === 'actor' ? L('Otros actores', 'Other actors') : L('Otros sectores', 'Other sectors');
	if (dim === 'sector') return sectorLabel(key, lang);
	if (dim === 'type') return typeLabel(key, lang);
	if (view === 'name') return key;
	const kinds: Record<string, string> = { criminal: L('Criminales', 'Criminals'), hacktivist: L('Hacktivistas', 'Hacktivists'), state_linked: L('Vinculados a un Estado', 'State-linked'), unknown: L('Actor de tipo desconocido', 'Actor of unknown kind') };
	return kinds[key] ?? actorTypeLabel(key, lang);
}

export function figuresOf(data: Statistics, lang: Lang) {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	const fmt = (n: number) => formatNumber(n, lang);
	const findings = findingsOf(data, lang);
	const rows = rowsOf(data, lang);
	const years = yearsOf(data.incidents);
	const split = splitOf(data);
	const sides = sidesOf(data);
	const trend = sourceTrendOf(data, lang);

	const count = L('Incidentes', 'Incidents');
	const [year, type, sector] = [L('Año', 'Year'), L('Tipo', 'Type'), 'Sector'];
	const levelNames = EVIDENCE_LEVELS.map((level) => evidenceLevelLabel(level, lang));

	const ranking = (list: Row[]) => (tokens: ChartTokens) => horizontalBar(list.slice(0, 8), tokens, fmt);
	const totals = (list: YearRow[]) => ranking(list.map((r) => ({ label: r.label, value: r.count })));
	const rates = (list: RankRow[]) => (tokens: ChartTokens) =>
		horizontalBar(
			list.map(({ label, value, of = 0 }) => ({ label: `${label} (${fmt(value)} ${L('de', 'of')} ${fmt(of)})`, value: of ? Math.round((value / of) * 100) : 0 })),
			tokens,
			(n) => `${n}%`,
			100
		);
	const listed = (name: string, list: Row[], unit = count) => () => [[name, unit], ...list.map((r) => [r.label, r.value])];
	const rated = (name: string, list: RankRow[]) => () => [[name, L('Con comunicado oficial', 'With an official statement'), count], ...list.map((r) => [r.label, r.value, r.of ?? 0])];
	const byYear = (name: string, list: YearRow[]) => () => [[name, ...years, 'Total'], ...list.map((r) => [r.label, ...years.map((y) => r.years.get(y) ?? 0), r.count])];
	const byMonth = (name: string, list: TimelineRow[]) => () => [[name, L('Mes', 'Month'), count], ...list.flatMap((r) => [...r.months].sort().map(([month, n]) => [r.label, month, n]))];
	const twoSided = (left: string, right: string, from: typeof split) => () => [[type, left, right], ...from.rows.map((r) => [typeLabel(r.type, lang), r.left, r.right])];

	const greys = (tokens: ChartTokens) => mix(tokens.foreground, tokens.card, 0.38);
	const levelSeries = (counts: Map<string, number>[], tokens: ChartTokens, share = false) =>
		EVIDENCE_LEVELS.map((level) => ({
			name: evidenceLevelLabel(level, lang),
			color: { confirmed: tokens.brand, corroborated: mix(tokens.brand, tokens.card, 0.45), claimed: mix(tokens.brand, tokens.card, 0.78), disputed: tokens.muted }[level],
			values: counts.map((levels) => {
				const n = levels.get(level) ?? 0;
				const all = [...levels.values()].reduce((a, b) => a + b, 0);
				return share ? Math.round((n / Math.max(1, all)) * 1000) / 10 : n;
			})
		}));
	const levelsOfYear = years.map((y) => tally(inYear(data, y), (i) => i.level));
	const opposite = (left: string, right: string, from: typeof split) => (tokens: ChartTokens) =>
		stackedBars(
			from.rows.map((row) => typeLabel(row.type, lang)),
			[
				{ name: left, color: tokens.brand, values: from.rows.map((row) => row.left) },
				{ name: right, color: greys(tokens), values: from.rows.map((row) => row.right) }
			],
			tokens,
			fmt,
			{ horizontal: true, grouped: true }
		);
	const [criminals, hacktivists] = [L('Criminales', 'Criminals'), L('Hacktivistas', 'Hacktivists')];
	const [state, companies] = [L('Estado', 'State'), L('Empresas privadas', 'Private companies')];

	const figures = {
		activity: {
			title: L('Incidentes por año y nivel de evidencia', 'Incidents by year and evidence level'),
			finding: findings.activity(),
			option: (tokens) => stackedBars(years, levelSeries(levelsOfYear, tokens), tokens, fmt),
			table: () => [[year, ...levelNames], ...years.map((y, i) => [y, ...EVIDENCE_LEVELS.map((level) => levelsOfYear[i].get(level) ?? 0)])]
		},
		peaks: {
			title: L('Los meses que sobresalen', 'The months that stand out'),
			finding: findings.peaks(),
			option: (tokens) => stackedBars(monthsOf(data).map((m) => m.month), [{ name: count, color: tokens.brand, values: monthsOf(data).map((m) => m.count) }], tokens, fmt),
			table: () => [[L('Mes', 'Month'), count], ...monthsOf(data).map((m) => [m.month, m.count])]
		},
		types: {
			title: L('Tipos de incidente, año por año', 'Incident types, year by year'),
			imageTitle: L('Incidentes por tipo', 'Incidents by type'),
			finding: findings.types(),
			option: totals(rows.types),
			table: byYear(type, rows.types)
		},
		sectors: {
			title: L('Sectores afectados, año por año', 'Affected sectors, year by year'),
			imageTitle: L('Incidentes por sector', 'Incidents by sector'),
			finding: findings.targets(),
			option: totals(rows.sectors),
			table: byYear(sector, rows.sectors)
		},
		sides: { title: L('Qué le hacen al Estado y qué a las empresas', 'What is done to the State and what to companies'), finding: findings.sides(), option: opposite(state, companies, sides), table: twoSided(state, companies, sides) },
		victims: {
			title: L('Quiénes han sido atacados más veces', 'Who has been attacked most often'),
			finding: findings.repeats(),
			option: ranking(rows.victims),
			table: byMonth(L('Objetivo', 'Target'), rows.victims)
		},
		// The id it had before, so that links already shared keep leading to it.
		sankey: {
			title: L('Del actor al incidente', 'From actor to incident'),
			finding: findings.actors(),
			option: (tokens) => {
				const { nodes, paths } = flowOf(data, 'kind');
				const tone = (key: string) =>
					({ criminal: tokens.brand, hacktivist: greys(tokens), unknown: mix(tokens.brand, tokens.card, 0.45), state_linked: mix(tokens.brand, tokens.card, 0.45) })[key] ?? mix(tokens.foreground, tokens.card, 0.72);
				// The image has a single row of bands per pair of nodes, in the color of its actor on the first step.
				const pairs = new Map<string, { source: string; target: string; value: number; color: string }>();
				for (const p of paths)
					for (const [from, to] of [['actor', 'sector'], ['sector', 'type']] as const) {
						const [source, target] = [`${from}|${p[from]}`, `${to}|${p[to]}`];
						const link = pairs.get(`${source}>${target}`);
						if (link) link.value += p.count;
						else pairs.set(`${source}>${target}`, { source, target, value: p.count, color: from === 'actor' ? tone(p.actor) : mix(tokens.foreground, tokens.card, 0.6) });
					}
				return bandsBetween(
					DIMS.flatMap((dim) => nodes[dim].map((n) => ({ name: `${dim}|${n.key}`, label: `${flowLabel(dim, n.key, 'kind', lang)} ${fmt(n.count)}`, color: dim === 'actor' ? tone(n.key) : tokens.foreground }))),
					[...pairs.values()],
					tokens
				);
			},
			table: () => [[L('Tipo de actor', 'Kind of actor'), sector, type, count], ...flowOf(data, 'kind').paths.map((p) => [...DIMS.map((dim) => flowLabel(dim, p[dim], 'kind', lang)), p.count])]
		},
		turn: {
			title: L('Criminales y hacktivistas, año por año', 'Criminals and hacktivists, year by year'),
			finding: findings.turn(),
			option: (tokens) =>
				stackedBars(
					years,
					[
						{ name: criminals, color: tokens.brand, values: turnOf(data).map((y) => y.criminal) },
						{ name: hacktivists, color: greys(tokens), values: turnOf(data).map((y) => y.hacktivist) }
					],
					tokens,
					fmt,
					{ grouped: true }
				),
			table: () => [[year, criminals, hacktivists], ...turnOf(data).map((y) => [y.year, y.criminal, y.hacktivist])]
		},
		actorTypes: { title: L('Qué hacen los criminales y qué hacen los hacktivistas', 'What criminals do and what hacktivists do'), option: opposite(criminals, hacktivists, split), table: twoSided(criminals, hacktivists, split) },
		actors: { title: L('Cuándo actuaron los más activos', 'When the most active ones acted'), finding: findings.newcomers(), option: ranking(rows.actors), table: byMonth('Actor', rows.actors) },
		evidenceLevels: {
			title: L('Nivel de evidencia por tipo de incidente', 'Evidence level by incident type'),
			finding: findings.evidence(),
			option: (tokens) => {
				const own = levelsByType(data);
				return stackedBars(own.map((row) => typeLabel(row.type, lang)), levelSeries(own.map((row) => row.levels), tokens), tokens, fmt, { horizontal: true });
			},
			table: () => [[type, ...levelNames], ...levelsByType(data).map((row) => [typeLabel(row.type, lang), ...EVIDENCE_LEVELS.map((level) => row.levels.get(level) ?? 0)])]
		},
		levelYears: {
			title: L('Cuánto se confirma cada año', 'How much is confirmed each year'),
			finding: findings.levelTrend(),
			option: (tokens) => stackedBars(years, levelSeries(levelsOfYear, tokens, true), tokens, (n) => `${n}%`, { max: 100 }),
			table: () => [[year, ...levelNames.map((name) => `${name} (%)`), count], ...years.map((y, i) => [y, ...levelSeries([levelsOfYear[i]], NO_TOKENS, true).map((s) => s.values[0]), inYear(data, y).length])]
		},
		theft: {
			title: L('Robo de datos: reclamado y confirmado', 'Data theft: claimed and confirmed'),
			table: () => {
				const { claims, proven } = findings.theft();
				return [[L('Robo de datos', 'Data theft'), count], [L('Reclamado', 'Claimed'), claims], [L('De ellos, confirmado', 'Of them, confirmed'), proven]];
			}
		},
		responseTypes: { title: L('Comunicados oficiales por tipo de incidente', 'Official statements by incident type'), finding: findings.response(), option: rates(rows.officialByType), table: rated(type, rows.officialByType) },
		response: { title: L('Comunicados oficiales por sector', 'Official statements by sector'), option: rates(rows.officialBySector), table: rated(sector, rows.officialBySector) },
		sourceMix: { title: L('De dónde vienen las fuentes', 'Where the sources come from'), finding: findings.sources(), option: ranking(rows.sources), table: listed(L('Categoría', 'Category'), rows.sources, L('Fuentes', 'Sources')) },
		sourceYears: {
			title: L('Quién documenta los incidentes, año por año', 'Who documents the incidents, year by year'),
			finding: findings.sourceTrend(),
			option: (tokens) =>
				shareLines(
					trend.years,
					trend.lines.map((line, i) => ({
						name: line.label,
						color: [tokens.brand, tokens.foreground, mix(tokens.brand, tokens.card, 0.45), mix(tokens.foreground, tokens.card, 0.5)][i],
						values: line.shares.map((share) => Math.round(share * 100))
					})),
					tokens
				),
			table: () => [[year, ...trend.lines.map((line) => `${line.label} (%)`)], ...trend.years.map((y, i) => [y, ...trend.lines.map((line) => Math.round(line.shares[i] * 100))])]
		},
		assets: { title: L('Qué fue atacado', 'What was attacked'), option: ranking(rows.assets), table: listed(L('Activo', 'Asset'), rows.assets) },
		techniques: {
			title: L('Técnicas de ataque (MITRE ATT&CK)', 'Attack techniques (MITRE ATT&CK)'),
			finding: findings.technical(),
			option: ranking(data.topAttackTechniques.map((t) => ({ label: t.attack_name, value: t.count }))),
			table: () => [['ID', L('Técnica', 'Technique'), count], ...data.topAttackTechniques.map((t) => [t.attack_id, t.attack_name, t.count])]
		}
	} satisfies Record<string, Figure>;

	return { figures, findings, rows, split, sides, trend };
}

/** Colors nobody will see: the table only reads the values. */
const NO_TOKENS: ChartTokens = { brand: '', foreground: '', muted: '', border: '', track: '', card: '', font: '' };

/** A table as CSV, readable by a spreadsheet: quoted where needed, and never taken for a formula. */
export function csvOf(table: (string | number)[][]) {
	const cell = (value: string | number) => {
		if (typeof value === 'number') return String(value);
		const text = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
		return /[",\n\r]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
	};
	return `${table.map((row) => row.map(cell).join(',')).join('\r\n')}\r\n`;
}
