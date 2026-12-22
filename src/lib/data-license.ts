/** Licence of the public registry data. The scope is explained in LICENSE-DATA.md. */
export const DATA_LICENSE = {
	id: 'CC-BY-4.0',
	name: 'Creative Commons Attribution 4.0 International',
	url: 'https://creativecommons.org/licenses/by/4.0/'
} as const;

/** Notice that MITRE requires in every copy of ATT&CK content. */
export const ATTACK_NOTICE =
	'© 2026 The MITRE Corporation. This work is reproduced and distributed with the permission of The MITRE Corporation.';

export const ATTACK_TERMS_URL =
	'https://attack.mitre.org/resources/legal-and-branding/terms-of-use/';

/** RFC 8288 header, so formats without a metadata block (CSV) also carry the licence. */
export const LICENSE_LINK_HEADER = `<${DATA_LICENSE.url}>; rel="license"`;
