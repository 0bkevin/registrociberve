/**
 * Shared pure helpers, labels, flow geometry, and scroll attachments for the
 * homepage and interactive statistics visualizations.
 */
import type { Attachment } from 'svelte/attachments';

import { actorTypeLabel, incidentCategoryLabel, sectorLabel, typeLabel } from '$lib/i18n';
import type { Lang } from '$lib/ui';
import type { RegistryIncident } from '$lib/landing/types';

export const ctaOnWine =
	'inline-flex h-12 items-center justify-center gap-2 rounded-md bg-hero-foreground px-7 text-sm font-bold text-hero outline-none transition-[transform,background-color] duration-150 ease-[var(--ease-out)] hover:bg-hero-foreground/90 active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--hero)]';
export const ghostOnWine =
	'inline-flex h-12 items-center justify-center rounded-md border border-hero-line px-7 text-sm font-bold text-hero-foreground outline-none transition-[transform,border-color,background-color] duration-150 ease-[var(--ease-out)] hover:border-hero-foreground/45 hover:bg-hero-panel active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-hero-foreground';
export const textLink =
	'group inline-flex min-h-[36px] items-center gap-1.5 text-sm font-semibold text-brand outline-none transition-colors hover:underline focus-visible:underline';

/** 'YYYY-MM-DD…' → [year, month, day] without timezone drift, or null. */
export function ymd(value: string | null | undefined): [number, number, number] | null {
	if (!value) return null;
	const [y, m, d] = value.slice(0, 10).split('-').map(Number);
	return y && m && d ? [y, m, d] : null;
}

/** Month index (year * 12 + month - 1) for bucketing, or null. */
export function monthIndex(value: string | null | undefined): number | null {
	const p = ymd(value);
	return p ? p[0] * 12 + (p[1] - 1) : null;
}

/** Days since the Unix epoch (UTC), for weekly bucketing and time axes. */
export function dayNumber(value: string | null | undefined): number | null {
	const p = ymd(value);
	return p ? Math.floor(Date.UTC(p[0], p[1] - 1, p[2]) / 86_400_000) : null;
}

export function fromDayNumber(n: number): Date {
	return new Date(n * 86_400_000);
}

export function todayNumber() {
	const n = new Date();
	return Math.floor(Date.UTC(n.getFullYear(), n.getMonth(), n.getDate()) / 86_400_000);
}

export const pad2 = (n: number) => n.toString().padStart(2, '0');
export const pct = (n: number) => `${Math.round(n * 100)}%`;

/** The wine-family categorical ramp from the design tokens, in slot order. */
export const RAMP = [
	'var(--chart-1)',
	'var(--chart-2)',
	'var(--chart-3)',
	'var(--chart-4)',
	'var(--chart-5)',
	'var(--chart-6)'
];

/** Count rows by a key, most frequent first. */
export function tally<T>(rows: T[], key: (r: T) => string | null | undefined, fallback = 'unknown') {
	const map = new Map<string, number>();
	for (const r of rows) {
		const k = key(r) || fallback;
		map.set(k, (map.get(k) ?? 0) + 1);
	}
	return [...map.entries()]
		.map(([label, count]) => ({ label, count }))
		.sort((a, b) => b.count - a.count || a.label.localeCompare(b.label));
}

/** Attachment that marks an element with `data-in` once it scrolls into view. */
export function inview(threshold = 0.2): Attachment<HTMLElement> {
	return (el) => {
		if (typeof IntersectionObserver === 'undefined') {
			el.dataset.in = '';
			return;
		}
		const io = new IntersectionObserver(
			(entries) => {
				for (const e of entries) {
					if (e.isIntersecting) {
						el.dataset.in = '';
						io.disconnect();
					}
				}
			},
			{ threshold }
		);
		io.observe(el);
		return () => io.disconnect();
	};
}

/** Runs `cb` once when the element scrolls into view, or was already passed. */
function once(el: HTMLElement, margin: string, cb: () => void) {
	const io = new IntersectionObserver(
		(entries) => {
			if (!entries.some((e) => e.isIntersecting || e.boundingClientRect.bottom < 0)) return;
			io.disconnect();
			cb();
		},
		{ rootMargin: margin }
	);
	io.observe(el);
	return () => io.disconnect();
}

/**
 * One-time entrance for content that starts below the fold. The markup is
 * visible by default, so nothing depends on scripts to be readable. Reduced
 * motion keeps the fade and drops the movement.
 */
export function reveal(delay = 0, y = 16): Attachment<HTMLElement> {
	return (el) => {
		if (el.getBoundingClientRect().top < window.innerHeight) return;
		const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
		el.style.opacity = '0';
		return once(el, '0px 0px -10% 0px', () => {
			el.style.opacity = '';
			el.animate([{ opacity: 0, transform: still ? 'none' : `translateY(${y}px)` }, { opacity: 1, transform: 'none' }], {
				duration: 600,
				delay,
				easing: 'cubic-bezier(0.23, 1, 0.32, 1)',
				fill: 'backwards'
			});
		});
	};
}

/**
 * Marks a chart `data-enter="wait"` while it sits below the fold and `"in"`
 * once it is reached, so its marks can enter through CSS transitions.
 */
export function enter(margin = '0px 0px -22% 0px'): Attachment<HTMLElement> {
	return (el) => {
		if (el.getBoundingClientRect().top < window.innerHeight) return;
		el.dataset.enter = 'wait';
		return once(el, margin, () => (el.dataset.enter = 'in'));
	};
}

const EXTRA_INCIDENT_TYPES: Record<string, [es: string, en: string]> = {
	unauthorised_access_to_information_systems: ['Acceso no autorizado a sistemas', 'Unauthorised access to systems'],
	unauthorised_financial_transaction: ['Transacción financiera no autorizada', 'Unauthorised financial transaction'],
	unauthorised_deletion_or_destruction_of_information_claimed: ['Borrado de información reclamado', 'Claimed deletion of information'],
	phishing_via_dns_redirection: ['Suplantación por redirección DNS', 'Phishing via DNS redirection'],
	website_compromise_or_malicious_redirection: ['Sitio comprometido o redirección maliciosa', 'Website compromise or malicious redirection'],
	website_defacement_and_social_media_account_takeover: ['Desfiguración web y robo de cuentas', 'Defacement and account takeover'],
	website_outage_with_public_content_loss: ['Caída de sitio con pérdida de contenido', 'Website outage with content loss'],
	social_media_account_takeover_campaign: ['Campaña de robo de cuentas', 'Account takeover campaign'],
	social_media_account_takeover_and_digital_harassment: ['Robo de cuentas y acoso digital', 'Account takeover and harassment'],
	sim_swap_social_media_account_takeover: ['Robo de cuentas por SIM swap', 'SIM-swap account takeover'],
	remote_access_trojan_spyware_campaign: ['Campaña de troyano espía', 'Spyware RAT campaign'],
	spyware_remote_access_trojan: ['Troyano de acceso remoto espía', 'Spyware remote access trojan'],
	destructive_malware_wiper: ['Malware destructivo (wiper)', 'Destructive wiper malware'],
	banking_platform_outage_or_service_disruption: ['Caída de plataforma bancaria', 'Banking platform outage'],
	telecommunications_service_outage: ['Caída de telecomunicaciones', 'Telecommunications outage'],
	multi_site_government_web_attacks: ['Ataques a varios sitios del Estado', 'Attacks on several government sites'],
	selective_isp_blocking: ['Bloqueo selectivo por proveedores', 'Selective ISP blocking'],
	dns_blocking_or_selective_website_blocking: ['Bloqueo DNS o de sitios web', 'DNS or website blocking'],
	route_leak: ['Fuga de rutas', 'Route leak'],
	brand_or_domain_impersonation: ['Suplantación de marca o dominio', 'Brand or domain impersonation'],
	impersonation_or_false_copyright_complaint: ['Suplantación o denuncia falsa de derechos', 'Impersonation or false copyright claim'],
	covert_cyber_operation_service_disruption: ['Operación encubierta con interrupción', 'Covert operation with disruption'],
	national_power_outage_disputed_cyberattack_claim: ['Apagón con ciberataque en disputa', 'Blackout with disputed cyberattack claim'],
	reported_security_weakness: ['Debilidad de seguridad reportada', 'Reported security weakness']
};

export const incidentTypeName = (value: string | null | undefined, lang: Lang) => {
	const e = value ? EXTRA_INCIDENT_TYPES[value] : undefined;
	return e ? e[lang === 'es' ? 0 : 1] : typeLabel(value, lang);
};

// ── Evidence & completeness helpers ─────────────────────────────────────────

const isKnownValue = (v: string | null | undefined) => !!v && v !== 'unknown' && v !== 'undetermined';

export type FieldKey =
	| 'date'
	| 'type'
	| 'victim'
	| 'sector'
	| 'actor'
	| 'attribution'
	| 'severity'
	| 'vector'
	| 'impact';

export const COMPLETENESS_FIELDS: {
	key: FieldKey;
	es: string;
	en: string;
	known: (i: RegistryIncident) => boolean;
}[] = [
	{ key: 'date', es: 'Fecha', en: 'Date', known: (i) => !!i.date },
	{ key: 'type', es: 'Tipo', en: 'Type', known: (i) => isKnownValue(i.type) },
	{ key: 'victim', es: 'Organización', en: 'Organization', known: (i) => !!i.victim_id },
	{ key: 'sector', es: 'Sector', en: 'Sector', known: (i) => isKnownValue(i.sector) },
	{ key: 'actor', es: 'Actor', en: 'Actor', known: (i) => !!i.actor_id },
	{ key: 'attribution', es: 'Atribución', en: 'Attribution', known: (i) => isKnownValue(i.attribution_confidence) },
	{ key: 'severity', es: 'Severidad', en: 'Severity', known: (i) => isKnownValue(i.severity) },
	{ key: 'vector', es: 'Vector', en: 'Vector', known: (i) => isKnownValue(i.vector) },
	{
		key: 'impact',
		es: 'Impacto',
		en: 'Impact',
		known: (i) => !!(i.confidentiality || i.integrity || i.availability)
	}
];

export type EvidenceTier = 'official' | 'verified' | 'sourced' | 'none';
export const tierOf = (i: RegistryIncident): EvidenceTier =>
	i.official ? 'official' : i.verified ? 'verified' : i.sources > 0 ? 'sourced' : 'none';

// ── Actor → category → sector flow model & Sankey geometry ──────────────────

export const OTHER = '__other';
export const UNKNOWN = '__unknown';

export type Dim = 'actor' | 'category' | 'sector';
export const DIMS: Dim[] = ['actor', 'category', 'sector'];

export type FlowNode = { dim: Dim; key: string; count: number };
export type FlowPath = { actor: string; category: string; sector: string; count: number };

function ranked(values: (string | null)[], keep: number, drop: (v: string) => boolean) {
	const counts = new Map<string, number>();
	for (const v of values) if (v && !drop(v)) counts.set(v, (counts.get(v) ?? 0) + 1);
	return [...counts.entries()]
		.sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
		.slice(0, keep)
		.map(([k]) => k);
}

export function buildFlow(incidents: RegistryIncident[]) {
	const actorKeep = ranked(
		incidents.map((i) => i.actor_type),
		3,
		(v) => v === 'unknown'
	);
	const catKeep = ranked(
		incidents.map((i) => i.category),
		4,
		(v) => v === 'undetermined' || v === 'unknown'
	);
	const sectorKeep = ranked(
		incidents.map((i) => i.sector),
		6,
		(v) => v === 'other' || v === 'unknown'
	);

	const keyOf = {
		actor: (i: RegistryIncident) =>
			!i.actor_type || i.actor_type === 'unknown' ? UNKNOWN : actorKeep.includes(i.actor_type) ? i.actor_type : OTHER,
		category: (i: RegistryIncident) => (i.category && catKeep.includes(i.category) ? i.category : OTHER),
		sector: (i: RegistryIncident) => (i.sector && sectorKeep.includes(i.sector) ? i.sector : OTHER)
	};

	const map = new Map<string, FlowPath>();
	for (const i of incidents) {
		const p = { actor: keyOf.actor(i), category: keyOf.category(i), sector: keyOf.sector(i) };
		const id = `${p.actor}|${p.category}|${p.sector}`;
		const hit = map.get(id);
		if (hit) hit.count++;
		else map.set(id, { ...p, count: 1 });
	}
	const paths = [...map.values()];

	const order: Record<Dim, string[]> = {
		actor: [...actorKeep, OTHER, UNKNOWN],
		category: [...catKeep, OTHER],
		sector: [...sectorKeep, OTHER]
	};
	const nodes = {} as Record<Dim, FlowNode[]>;
	for (const d of DIMS) {
		nodes[d] = order[d]
			.map((key) => ({ dim: d, key, count: paths.filter((p) => p[d] === key).reduce((s, p) => s + p.count, 0) }))
			.filter((n) => n.count > 0);
	}
	return { paths, nodes, keyOf, total: incidents.length };
}

export type Flow = ReturnType<typeof buildFlow>;

export const SK = { W: 1000, H: 460, NODE: 10, PAD: 12 } as const;

export type Ribbon = FlowPath & { id: string; seg: 0 | 1; d: string };
export type NodeBox = FlowNode & { x: number; y: number; h: number };

export function layoutSankey(flow: Flow) {
	if (!flow.total) {
		return { boxes: { actor: [], category: [], sector: [] } as Record<Dim, NodeBox[]>, ribbons: [] as Ribbon[] };
	}
	const cols: Dim[] = DIMS;
	const xs = [0, (SK.W - SK.NODE) / 2, SK.W - SK.NODE];
	const k = Math.min(...cols.map((d) => (SK.H - SK.PAD * Math.max(0, flow.nodes[d].length - 1)) / flow.total));

	const boxes = {} as Record<Dim, NodeBox[]>;
	cols.forEach((d, c) => {
		const used = flow.total * k + SK.PAD * Math.max(0, flow.nodes[d].length - 1);
		let y = (SK.H - used) / 2;
		boxes[d] = flow.nodes[d].map((n) => {
			const b = { ...n, x: xs[c], y, h: n.count * k };
			y += b.h + SK.PAD;
			return b;
		});
	});
	const idx = (d: Dim, key: string) => flow.nodes[d].findIndex((n) => n.key === key);
	const box = (d: Dim, key: string) => boxes[d][idx(d, key)];

	const offsets = new Map<string, number>();
	const stack = (d: Dim, side: 'in' | 'out', sortKeys: Dim[], seg: 0 | 1) => {
		for (const n of flow.nodes[d]) {
			let y = box(d, n.key).y;
			const mine = flow.paths
				.filter((p) => p[d] === n.key)
				.sort((a, b) => {
					for (const s of sortKeys) {
						const diff = idx(s, a[s]) - idx(s, b[s]);
						if (diff) return diff;
					}
					return 0;
				});
			for (const p of mine) {
				offsets.set(`${side}|${seg}|${p.actor}|${p.category}|${p.sector}`, y);
				y += p.count * k;
			}
		}
	};
	stack('actor', 'out', ['category', 'sector'], 0);
	stack('category', 'in', ['actor', 'sector'], 0);
	stack('category', 'out', ['sector', 'actor'], 1);
	stack('sector', 'in', ['category', 'actor'], 1);

	const ribbon = (x0: number, y0: number, x1: number, y1: number, t: number) => {
		const m = (x0 + x1) / 2;
		return `M${x0},${y0} C${m},${y0} ${m},${y1} ${x1},${y1} L${x1},${y1 + t} C${m},${y1 + t} ${m},${y0 + t} ${x0},${y0 + t} Z`;
	};
	const ribbons: Ribbon[] = [];
	for (const p of flow.paths) {
		const id = `${p.actor}|${p.category}|${p.sector}`;
		const t = p.count * k;
		ribbons.push({
			...p,
			id,
			seg: 0,
			d: ribbon(xs[0] + SK.NODE, offsets.get(`out|0|${id}`)!, xs[1], offsets.get(`in|0|${id}`)!, t)
		});
		ribbons.push({
			...p,
			id,
			seg: 1,
			d: ribbon(xs[1] + SK.NODE, offsets.get(`out|1|${id}`)!, xs[2], offsets.get(`in|1|${id}`)!, t)
		});
	}
	ribbons.sort((a, b) => b.count - a.count);
	return { boxes, ribbons };
}

const SHORT_CATEGORY: Record<Lang, Record<string, string>> = {
	es: { information_content_security: 'Seguridad de la información' },
	en: { information_content_security: 'Information security' }
};

export function flowNameOf(dim: Dim, key: string, lang: Lang): string {
	if (key === OTHER) return lang === 'es' ? 'Otros' : 'Other';
	if (key === UNKNOWN) return lang === 'es' ? 'Sin identificar' : 'Unidentified';
	if (dim === 'actor') return actorTypeLabel(key, lang);
	if (dim === 'category') return SHORT_CATEGORY[lang][key] ?? incidentCategoryLabel(key, lang);
	return sectorLabel(key, lang);
}

export const DIM_TITLE: Record<Lang, Record<Dim, string>> = {
	es: { actor: 'Tipo de actor', category: 'Categoría', sector: 'Sector' },
	en: { actor: 'Actor type', category: 'Category', sector: 'Sector' }
};

const ACTOR_TONES = ['var(--chart-1)', 'var(--chart-4)', 'var(--chart-2)'];
export const NEUTRAL_TONE = 'color-mix(in oklch, var(--foreground) 38%, var(--background))';
export function actorTone(key: string, order: string[]): string {
	if (key === UNKNOWN || key === OTHER) return NEUTRAL_TONE;
	return ACTOR_TONES[Math.max(0, order.indexOf(key)) % ACTOR_TONES.length];
}
