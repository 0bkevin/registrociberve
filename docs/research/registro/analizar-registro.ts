import { createHash } from 'node:crypto';
const folder = import.meta.dir;
const incidents = await Bun.file(`${folder}/incidentes-todos-20261014.json`).json();
const stats = await Bun.file(`${folder}/estadisticas-20261014.json`).json();
const dateOf = (x: any) => x.best_estimated_incident_date || x.actor_claim_date || x.first_public_report_date;
const years: Record<string, number> = {};
for (const item of incidents) {
	const year = dateOf(item)?.slice(0, 4) || 'sin_fecha';
	years[year] = (years[year] || 0) + 1;
}
const samePeriod = Object.fromEntries([2025, 2026].map(year => [year, incidents.filter((x: any) => {
	const date = dateOf(x);
	return date && date >= `${year}-01-01` && date <= `${year}-09-30`;
}).length]));
if (incidents.length !== stats.summary.total_incidents || new Set(incidents.map((x: any) => x.id)).size !== incidents.length) throw new Error('Inconsistent snapshot');
const files = ['estadisticas-20261014.json', 'incidentes-todos-20261014.json', ...Array.from({ length: 7 }, (_, i) => `incidentes-p${i + 1}-20261014.json`)];
const hashes: Record<string, string> = {};
for (const file of files) hashes[file] = createHash('sha256').update(new Uint8Array(await Bun.file(`${folder}/${file}`).arrayBuffer())).digest('hex');
const output = {
	cutoffDate: '2026-10-14',
	localCaptureCompletionTimesUtc: Object.fromEntries(files.map(file => [file, new Date(Bun.file(`${folder}/${file}`).lastModified).toISOString()])),
	timestampPrecision: 'local file completion times; raw files have no server dataset version',
	sources: ['https://registrociberve.com/estadisticas/datos', 'https://registrociberve.com/api/incidents?show=60&page=1'],
	units: 'included registry records, not independently certified distinct successful attacks',
	dateRule: 'best_estimated_incident_date || actor_claim_date || first_public_report_date; matches app canonical date COALESCE',
	summary: stats.summary,
	years,
	januaryThroughSeptember: samePeriod,
	percentages: {
		unknownVector: 331 / 389 * 100,
		unknownSeverity: 245 / 389 * 100,
		governmentSector: 141 / 389 * 100,
		communicationsSector: 81 / 389 * 100,
		financialSector: 40 / 389 * 100
	},
	filesSha256: hashes,
	notes: ['Live browser statistics confirmed 389 / 268 / 94.', 'Web search cached pages showed inconsistent 408 / 388 totals; not used.', 'Local historic release manifest 314 included is not the live report base.', 'No production/database/site changes made.']
};
await Bun.write(`${folder}/manifest-20261014.json`, JSON.stringify(output, null, 2));
console.log(JSON.stringify({ summary: output.summary, years, samePeriod, percentages: output.percentages }, null, 2));
