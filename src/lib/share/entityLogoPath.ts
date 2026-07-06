export const ENTITY_LOGO_PATH_PATTERN = /^\/entity-logos\/(atacantes|victimas)\/[A-Za-z0-9_-]+\.avif$/;

export function sanitizeEntityLogoPath(value: string | null | undefined) {
	const path = String(value ?? '').replace(/\s+/g, ' ').trim();
	return ENTITY_LOGO_PATH_PATTERN.test(path) ? path : undefined;
}
