/**
 * What the page draws: the rows of its rankings and, for every figure, its
 * title, the sentence that goes with it and its data as a
 * table. All of it follows the filters.
 */
import { amountText, EXPOSURE_BASES, roundAmount, type ExposureTotal } from '$lib/exposure';
import { actorTypeLabel, assetTypeLabel, EVIDENCE_LEVELS, evidenceLevelLabel, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
import { localizedPath } from '$lib/seo';
import type { Statistics } from '$lib/server/statistics';
import { ATTACK_VERSION } from '$lib/taxonomy/crosswalks';
import type { Lang } from '$lib/ui';
import { sourceCategoryLabel, type FacetParam } from './facets';
import { ENOUGH, findingsOf, inYear, levelsByType, monthsOf, officialByType, percent, sectorsOf, sidesOf, splitOf, tally, turnOf, unitOf, yearsOf } from './findings';
import { DIMS, flowOf, NONE, REST, type ActorView, type Dim } from './flow';
import type { FigureName } from './names';
import type { ChartFilterMeta, Row } from './rows';
import type { RankRow } from './RankBars.svelte';
import type { TimelineRow } from './Timelines.svelte';
import type { YearRow } from './YearGrid.svelte';

export type Figure = {
	title: string;
	/** What it says, in a sentence; also printed on the shared picture. */
	finding?: string;
	/** What it takes to read it right. */
	note?: string;
	/** What to keep in mind about its data; the page says it once for the whole chapter. */
	caveat?: string;
	/** With these filters there is nothing to draw. */
	empty?: boolean;
	/** Its data, with a header row, for the view chosen in the figure itself when it has several. */
	table: (view: string) => (string | number)[][];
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
		officialBySector: enough(sectors.filter((s) => s.sector !== 'unknown'))
			.toSorted((a, b) => b.official / b.count - a.official / a.count || b.count - a.count)
			.map(({ sector, count, official }): RankRow => ({ label: sectorLabel(sector, lang), value: official, of: count, filter: by('sector', sector) })),
		officialByType: enough(officialByType(data)).map(({ type, count, official }): RankRow => ({ label: typeLabel(type, lang), glyph: type, value: official, of: count, filter: by('type', type) })),
		sources: data.bySourceCategory.map((r): RankRow => ({ label: sourceCategoryLabel(r.label, lang), value: r.count, filter: by('source', r.label) })),
		assets: data.byPrimaryAsset.map((r): RankRow => ({ label: assetTypeLabel(r.label, lang), value: r.count, filter: by('asset', r.label) }))
	};
}

const actorView = (view: string): ActorView => (view === 'name' ? 'name' : 'kind');
/** A band keeps the color of who is behind it, also when it stands for a single actor. */
export const actorKind = (data: Statistics, key: string, view: ActorView) => (view === 'kind' || key === REST ? key : (data.byAttacker.find((a) => a.label === key)?.actor_type ?? key));

/** What a name in the flow reads as. */
export function flowLabel(dim: Dim, key: string, view: ActorView, lang: Lang) {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	if (key === NONE) return L('Sin actor señalado', 'No named actor');
	if (key === REST) return { actor: L('Otros actores', 'Other actors'), sector: L('Otros sectores', 'Other sectors'), type: L('Otros tipos', 'Other types') }[dim];
	if (dim === 'sector') return sectorLabel(key, lang);
	if (dim === 'type') return typeLabel(key, lang);
	if (view === 'name') return key;
	const kinds: Record<string, string> = { criminal: L('Criminales', 'Criminals'), hacktivist: L('Hacktivistas', 'Hacktivists'), state_linked: L('Vinculados a un Estado', 'State-linked'), unknown: L('Actor de tipo desconocido', 'Actor of unknown kind') };
	return kinds[key] ?? actorTypeLabel(key, lang);
}

export type Drawn = ReturnType<typeof figuresOf>;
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

	const listed = (name: string, list: Row[], unit = count) => () => [[name, unit], ...list.map((r) => [r.label, r.value])];
	const rated = (name: string, list: RankRow[]) => () => [[name, L('Con comunicado oficial', 'With an official statement'), count], ...list.map((r) => [r.label, r.value, r.of ?? 0])];
	const byYear = (name: string, list: YearRow[]) => () => [[name, ...years, 'Total'], ...list.map((r) => [r.label, ...years.map((y) => r.years.get(y) ?? 0), r.count])];
	const byMonth = (name: string, list: TimelineRow[]) => () => [[name, L('Mes', 'Month'), count], ...list.flatMap((r) => [...r.months].sort().map(([month, n]) => [r.label, month, n]))];
	const twoSided = (left: string, right: string, from: typeof split) => () => [[type, left, right], ...from.rows.map((r) => [typeLabel(r.type, lang), r.left, r.right])];

	const levelsOfYear = years.map((y) => tally(inYear(data, y), (i) => i.level));
	const [criminals, hacktivists] = [L('Criminales', 'Criminals'), L('Hacktivistas', 'Hacktivists')];
	const [state, companies] = [L('Estado', 'State'), L('Empresas privadas', 'Private companies')];

	/** The timeline's columns, by the unit it shows. */
	const periodsOf = (view: string) =>
		(view || unitOf(data.incidents)) === 'month'
			? monthsOf(data).map(({ month }) => ({ name: month, levels: tally(data.incidents.filter((i) => i.date?.startsWith(month)), (i) => i.level) }))
			: years.map((name, i) => ({ name, levels: levelsOfYear[i] }));
	const quarters = L('Cada círculo es un trimestre.', 'Each circle is a quarter.');
	const { with_actor, self_claimed } = data.attribution;
	const attribution = self_claimed
		? L(
				`Atribuir es difícil: en ${fmt(self_claimed)} de los ${fmt(with_actor)} incidentes con un actor señalado, la base es lo que el propio actor afirmó.`,
				`Attribution is hard: in ${fmt(self_claimed)} of the ${fmt(with_actor)} incidents with a named actor, the basis is the actor’s own claim.`
			)
		: '';
	const ofType = (kind: string) => data.byActorType.filter((r) => r.actor_type === kind).reduce((n, r) => n + r.count, 0);
	const [unknownActors, stateActors] = [ofType('unknown'), ofType('state_linked')];
	const incCount = (n: number) => `${fmt(n)} ${n === 1 ? L('incidente', 'incident') : L('incidentes', 'incidents')}`;
	const turnNote =
		unknownActors && stateActors
			? L(
					`No incluye a los actores de tipo desconocido (${incCount(unknownActors)}) ni a los vinculados a un Estado (${incCount(stateActors)}).`,
					`It leaves out actors of unknown type (${incCount(unknownActors)}) and state-linked ones (${incCount(stateActors)}).`
				)
			: unknownActors
				? L(
						`No incluye a los actores de tipo desconocido (${incCount(unknownActors)}).`,
						`It leaves out actors of unknown type (${incCount(unknownActors)}).`
					)
				: stateActors
					? L(
							`No incluye a los actores vinculados a un Estado (${incCount(stateActors)}).`,
							`It leaves out state-linked actors (${incCount(stateActors)}).`
						)
					: '';
	const knownSectorCount = sectorsOf(data).filter((s) => s.sector !== 'unknown').length;
	const allOfficialTypes = officialByType(data).length;
	const theft = findings.theft();
	const theftRows = [
		{ label: L('Robo reclamado', 'Claimed theft'), value: theft.claims },
		{ label: L('Exposición confirmada por el afectado o una autoridad', 'Exposure confirmed by the affected party or an authority'), value: theft.proven }
	];
	const volume = findings.volume();
	const basisNames = {
		claimed: L('Reclamado', 'Claimed'),
		counted: L('Contado por un tercero que tuvo los datos', 'Counted by a third party that had the data'),
		confirmed: L('Confirmado por el afectado o una autoridad', 'Confirmed by the affected party or an authority')
	};
	const withIncidents = ({ total, incidents, unit }: ExposureTotal) =>
		incidents ? `${unit === 'records' ? roundAmount(total, lang) : amountText(total, unit, lang)} · ${incCount(incidents)}` : '0';
	const volumeRows: RankRow[] = [
		{ label: basisNames.claimed, value: volume.claimed.total, ink: 'claimed', shown: withIncidents(volume.claimed) },
		{ label: L('Reclamado, contando una vez lo que podría repetirse', 'Claimed, counting once what may be repeated'), value: volume.claimed.distinct, ink: 'claimed', shown: roundAmount(volume.claimed.distinct, lang) },
		{ label: basisNames.counted, value: volume.counted.total, ink: 'corroborated', shown: withIncidents(volume.counted) },
		{ label: basisNames.confirmed, value: volume.confirmed.total, shown: withIncidents(volume.confirmed) }
	];
	const statements = L('Que no conste un comunicado no prueba que no exista.', 'No statement on record does not prove there was none.');

	const figures: Record<FigureName, Figure> = {
		activity: {
			title: L('Incidentes por fecha y nivel de evidencia', 'Incidents by date and evidence level'),
			finding: findings.activity(),
			caveat: L(
				'El registro solo recoge lo que se hace público. Más registros en un año no significa necesariamente más ataques.',
				'The registry only holds what becomes public. More records in a year do not necessarily mean more attacks.'
			),
			table: (view) => {
				const periods = periodsOf(view);
				return [[periods[0]?.name.length === 7 ? L('Mes', 'Month') : year, ...levelNames], ...periods.map((p) => [p.name, ...EVIDENCE_LEVELS.map((level) => p.levels.get(level) ?? 0)])];
			}
		},
		peaks: {
			empty: !monthsOf(data).length,
			title: L('Los meses que sobresalen', 'The months that stand out'),
			finding: findings.peaks(),
			table: () => [[L('Mes', 'Month'), count], ...monthsOf(data).map((m) => [m.month, m.count])]
		},
		types: {
			empty: !rows.types.length,
			title: L('Tipos de incidente, año por año', 'Incident types, year by year'),
			finding: findings.types(),
			table: byYear(type, rows.types)
		},
		sectors: {
			empty: !rows.sectors.length,
			title: L('Sectores afectados, año por año', 'Affected sectors, year by year'),
			finding: findings.targets(),
			table: byYear(sector, rows.sectors)
		},
		sides: { empty: !sides.rows.length, title: L('Qué le hacen al Estado y qué a las empresas', 'What is done to the State and what to companies'), finding: findings.sides(), table: twoSided(state, companies, sides) },
		victims: {
			empty: !rows.victims.length,
			note: quarters,
			title: L('Quiénes han sido atacados más veces', 'Who has been attacked most often'),
			finding: findings.repeats(),
			table: byMonth(L('Objetivo', 'Target'), rows.victims)
		},
		// The id it had before, so that links already shared keep leading to it.
		sankey: {
			caveat: attribution,
			title: L('Del actor al incidente', 'From actor to incident'),
			finding: findings.actors(),
			table: (chosen) => {
				const view = actorView(chosen);
				return [[view === 'kind' ? L('Tipo de actor', 'Kind of actor') : 'Actor', sector, type, count], ...flowOf(data, view).paths.map((p) => [...DIMS.map((dim) => flowLabel(dim, p[dim], view, lang)), p.count])];
			}
		},
		turn: {
			empty: !split.rows.length,
			note: turnNote,
			title: L('Criminales y hacktivistas, año por año', 'Criminals and hacktivists, year by year'),
			finding: findings.turn(),
			table: () => [[year, criminals, hacktivists], ...turnOf(data).map((y) => [y.year, y.criminal, y.hacktivist])]
		},
		actorTypes: { empty: !split.rows.length, title: L('Qué hacen los criminales y qué hacen los hacktivistas', 'What criminals do and what hacktivists do'), table: twoSided(criminals, hacktivists, split) },
		actors: { empty: !rows.actors.length, note: quarters, title: L('Cuándo actuaron los más activos', 'When the most active ones acted'), finding: findings.newcomers(), table: byMonth('Actor', rows.actors) },
		evidenceLevels: {
			title: L('Nivel de evidencia por tipo de incidente', 'Evidence level by incident type'),
			finding: findings.evidence(),
			table: () => [[type, ...levelNames], ...levelsByType(data).map((row) => [typeLabel(row.type, lang), ...EVIDENCE_LEVELS.map((level) => row.levels.get(level) ?? 0)])]
		},
		levelYears: {
			note: L('Un incidente reciente todavía puede confirmarse más adelante.', 'A recent incident may still be confirmed later on.'),
			title: L('Cuánto se confirma cada año', 'How much is confirmed each year'),
			finding: findings.levelTrend(),
			table: () => [[year, ...levelNames.map((name) => `${name} (%)`), count], ...years.map((y, i) => [y, ...EVIDENCE_LEVELS.map((level) => Math.round(((levelsOfYear[i].get(level) ?? 0) / Math.max(1, inYear(data, y).length)) * 1000) / 10), inYear(data, y).length])]
		},
		theft: {
			title: L('Robo de datos reclamado y exposición confirmada', 'Claimed data theft and confirmed exposure'),
			finding: theft.text,
			empty: !theft.claims,
			table: listed(L('Robo de datos', 'Data theft'), theftRows)
		},
		volume: {
			title: L('Cuántos datos, según quién lo dice', 'How much data, by who says it'),
			finding: volume.text,
			note: L(
				'Un registro es una fila de datos, no una persona. De cada incidente cuenta su cifra más alta de registros, personas o cuentas. No se suman archivos ni gigabytes.',
				'A record is a row of data, not a person. Each incident counts with its largest amount of records, people or accounts. Files and gigabytes are not added.'
			),
			empty: !EXPOSURE_BASES.some((basis) => volume[basis].incidents),
			table: () => [
				[L('Según', 'According to'), count, L('Registros', 'Records'), L('Sin posibles repeticiones', 'Without possible repeats'), L('Sin posibles repeticiones ni la cifra mayor', 'Without possible repeats or the largest amount'), L('Mediana', 'Median')],
				...EXPOSURE_BASES.map((basis) => [basisNames[basis], volume[basis].incidents, volume[basis].total, volume[basis].distinct, volume[basis].withoutLargest, volume[basis].median])
			]
		},
		responseTypes: { empty: !rows.officialByType.length, note: rows.officialByType.length < allOfficialTypes ? L(`Solo tipos con ${ENOUGH} incidentes o más.`, `Only types with ${ENOUGH} incidents or more.`) : undefined, caveat: statements, title: L('Comunicados oficiales por tipo de incidente', 'Official statements by incident type'), finding: findings.response(), table: rated(type, rows.officialByType) },
		response: { empty: !rows.officialBySector.length, note: rows.officialBySector.length < knownSectorCount ? L(`Solo sectores con ${ENOUGH} incidentes o más.`, `Only sectors with ${ENOUGH} incidents or more.`) : undefined, caveat: statements, title: L('Comunicados oficiales por sector', 'Official statements by sector'), table: rated(sector, rows.officialBySector) },
		sourceMix: { empty: !rows.sources.length, title: L('De dónde vienen las fuentes', 'Where the sources come from'), finding: findings.sources(), table: listed(L('Categoría', 'Category'), rows.sources, L('Fuentes', 'Sources')) },
		sourceYears: {
			empty: trend.years.length < 2,
			note: L('Depende también de qué fuentes se revisan para el registro en cada época.', 'It also depends on which sources are reviewed for the registry in each period.'),
			title: L('Quién documenta los incidentes, año por año', 'Who documents the incidents, year by year'),
			finding: findings.sourceTrend(),
			table: () => [[year, ...trend.lines.map((line) => `${line.label} (%)`)], ...trend.years.map((y, i) => [y, ...trend.lines.map((line) => Math.round(line.shares[i] * 100))])]
		},
		assets: { empty: !rows.assets.length, title: L('Qué fue atacado', 'What was attacked'), table: listed(L('Activo', 'Asset'), rows.assets) },
		techniques: {
			empty: !data.topAttackTechniques.length,
			caveat: L(
				`MITRE ATT&CK Enterprise v${ATTACK_VERSION}, con sus nombres oficiales. Una técnica se registra solo cuando una fuente describe el método.`,
				`MITRE ATT&CK Enterprise v${ATTACK_VERSION}, with its official names. A technique is recorded only when a source describes the method.`
			),
			title: L('Técnicas de ataque (MITRE ATT&CK)', 'Attack techniques (MITRE ATT&CK)'),
			finding: findings.technical(),
			table: () => [['ID', L('Técnica', 'Technique'), count], ...data.topAttackTechniques.map((t) => [t.attack_id, t.attack_name, t.count])]
		}
	};

	return { data, figures, findings, rows, volumeRows, split, sides, trend };
}

/** A table as CSV, readable by a spreadsheet: quoted where needed, and never taken for a formula. */
export function csvOf(table: (string | number)[][]) {
	const cell = (value: string | number) => {
		if (typeof value === 'number') return String(value);
		const text = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
		return /[",\n\r]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
	};
	return `${table.map((row) => row.map(cell).join(',')).join('\r\n')}\r\n`;
}
