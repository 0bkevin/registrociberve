/**
 * Crosswalks from the registry's own vocabularies to external standards, used
 * by the data exports and documented in docs/incident-taxonomy-alignment-20261219.
 * Each mapping is the closest equivalent, not an identity: the registry keeps
 * its own labels for the public site.
 *
 * Verified against (2026-12-19):
 * - MITRE ATT&CK Enterprise v20.1 (attack-stix-data);
 * - STIX 2.1 OASIS Standard (threat-actor-type-ov, attack-motivation-ov,
 *   industry-sector-ov);
 * - VERIS 1.4.0 (verisc-enum.json, asset.assets.variety);
 * - NIS2 Directive (EU) 2022/2555, Annex I and II sectors;
 * - Admiralty code information-credibility scale 1–6 (MISP admiralty-scale).
 */

export const ATTACK_VERSION = '20.1';
export const ATTACK_DOMAIN = 'enterprise-attack';

/** ATT&CK v20.1 Enterprise tactics, in matrix order. */
export const ATTACK_TACTICS = [
	{ shortname: 'reconnaissance', id: 'TA0043', name: 'Reconnaissance' },
	{ shortname: 'resource-development', id: 'TA0042', name: 'Resource Development' },
	{ shortname: 'initial-access', id: 'TA0001', name: 'Initial Access' },
	{ shortname: 'execution', id: 'TA0002', name: 'Execution' },
	{ shortname: 'persistence', id: 'TA0003', name: 'Persistence' },
	{ shortname: 'privilege-escalation', id: 'TA0004', name: 'Privilege Escalation' },
	{ shortname: 'stealth', id: 'TA0005', name: 'Stealth' },
	{ shortname: 'defense-impairment', id: 'TA0112', name: 'Defense Impairment' },
	{ shortname: 'credential-access', id: 'TA0006', name: 'Credential Access' },
	{ shortname: 'discovery', id: 'TA0007', name: 'Discovery' },
	{ shortname: 'lateral-movement', id: 'TA0008', name: 'Lateral Movement' },
	{ shortname: 'collection', id: 'TA0009', name: 'Collection' },
	{ shortname: 'command-and-control', id: 'TA0011', name: 'Command and Control' },
	{ shortname: 'exfiltration', id: 'TA0010', name: 'Exfiltration' },
	{ shortname: 'impact', id: 'TA0040', name: 'Impact' }
] as const;

export const attackTechniqueUrl = (attackId: string) =>
	`https://attack.mitre.org/techniques/${attackId.replace('.', '/')}/`;

/** STIX 2.1 threat-actor-type-ov. `insider` uses the open vocabulary's
 * extension point: STIX only has insider-accidental/-disgruntled, and the
 * registry does not code intent. */
export const STIX_THREAT_ACTOR_TYPE: Record<string, string[]> = {
	criminal: ['criminal'],
	hacktivist: ['activist'],
	state_linked: ['nation-state'],
	insider: ['insider'],
	unknown: ['unknown']
};

/** STIX 2.1 attack-motivation-ov (primary_motivation). Espionage is a goal in
 * STIX, not a motivation; organizational-gain is its closest motivation. */
export const STIX_ATTACK_MOTIVATION: Record<string, string | null> = {
	financial: 'personal-gain',
	political: 'ideology',
	espionage: 'organizational-gain',
	notoriety: 'notoriety',
	unknown: null
};

/** STIX 2.1 industry-sector-ov. */
export const STIX_INDUSTRY_SECTORS: Record<string, string[]> = {
	government: ['government'],
	defense_security: ['defense'],
	finance: ['financial-services'],
	telecommunications: ['telecommunications'],
	media: ['communications'],
	energy_utilities: ['energy', 'utilities'],
	health: ['healthcare'],
	education: ['education'],
	commerce_industry: ['commercial'],
	transport: ['transportation'],
	technology: ['technology'],
	civil_society: ['non-profit'],
	individuals: [],
	other: [],
	unknown: []
};

/** NIS2 Directive sector (Annex I = high criticality, Annex II = other
 * critical). Null where the registry sector has no single unambiguous NIS2
 * equivalent (including `finance`, which mixes banks, insurers, exchanges and
 * payment firms, and `energy_utilities`, which mixes energy and non-energy
 * utilities) or falls outside NIS2 (defence, media, natural persons). */
export const NIS2_SECTOR: Record<string, { annex: 'I' | 'II'; sector: string } | null> = {
	government: { annex: 'I', sector: 'Public administration' },
	defense_security: null,
	finance: null,
	telecommunications: { annex: 'I', sector: 'Digital infrastructure' },
	media: null,
	energy_utilities: null,
	health: { annex: 'I', sector: 'Health' },
	education: null,
	commerce_industry: null,
	transport: { annex: 'I', sector: 'Transport' },
	technology: null,
	civil_society: null,
	individuals: null,
	other: null,
	unknown: null
};

/** Closest VERIS 1.4 asset variety. */
export const VERIS_ASSET_VARIETY: Record<string, string> = {
	website: 'S - Web application',
	database: 'S - Database',
	internal_system: 'S - Unknown',
	email: 'S - Mail',
	social_account: 'S - Web application',
	user_device: 'U - Unknown',
	network_infrastructure: 'N - Unknown',
	ot_ics: 'S - ICS',
	cloud_hosting: 'S - Unknown',
	documents: 'M - Documents',
	people: 'P - Unknown',
	unknown: 'Unknown'
};

/** Approximate Admiralty-code information credibility (1–6) for the evidence
 * level. The registry letters A–D are NOT Admiralty source-reliability letters. */
export const ADMIRALTY_CREDIBILITY: Record<string, { code: number; label: string }> = {
	confirmed: { code: 1, label: 'Confirmed by other sources' },
	corroborated: { code: 2, label: 'Probably true' },
	claimed: { code: 6, label: 'Truth cannot be judged' },
	disputed: { code: 4, label: 'Doubtful' }
};
