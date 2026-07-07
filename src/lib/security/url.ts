type SafeExternalUrlOptions = {
	allowHttp?: boolean;
};

export function safeExternalUrl(
	value: string | null | undefined,
	options: SafeExternalUrlOptions = {}
) {
	const input = value?.trim();
	if (!input) return undefined;

	try {
		const url = new URL(input);
		const allowedProtocols = options.allowHttp ? ['https:', 'http:'] : ['https:'];
		if (!allowedProtocols.includes(url.protocol)) return undefined;
		if (url.username || url.password) return undefined;
		return url.toString();
	} catch {
		return undefined;
	}
}

export function isSafeExternalUrl(
	value: string | null | undefined,
	options: SafeExternalUrlOptions = {}
) {
	return safeExternalUrl(value, options) !== undefined;
}
