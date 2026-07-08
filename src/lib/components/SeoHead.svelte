<script lang="ts">
	import { page } from '$app/state';

	import {
		DEFAULT_ROBOTS,
		DEFAULT_SOCIAL_IMAGE_HEIGHT,
		DEFAULT_SOCIAL_IMAGE_WIDTH,
		SITE_NAME,
		type JsonLd,
		type SeoLang,
		defaultSocialImageAltFor,
		defaultSocialImageFor,
		localizedUrl,
		schemaLanguageFor,
		toAbsoluteUrl
	} from '$lib/seo';

	type Props = {
		title: string;
		description: string;
		canonicalPath?: string;
		socialPath?: string;
		type?: 'website' | 'article' | 'profile';
		image?: string;
		imageAlt?: string;
		imageWidth?: number;
		imageHeight?: number;
		locale?: string;
		lang?: SeoLang;
		robots?: string;
		structuredData?: JsonLd | JsonLd[];
	};

	let {
		title,
		description,
		canonicalPath,
		socialPath,
		type = 'website',
		image,
		imageAlt,
		imageWidth = DEFAULT_SOCIAL_IMAGE_WIDTH,
		imageHeight = DEFAULT_SOCIAL_IMAGE_HEIGHT,
		locale = 'es_VE',
		lang,
		robots = DEFAULT_ROBOTS,
		structuredData = []
	}: Props = $props();

	const origin = $derived(page.url.origin);
	const contentLang = $derived(lang ?? (locale === 'en_US' ? 'en' : 'es'));
	const canonicalBasePath = $derived(canonicalPath ?? page.url.pathname);
	const socialBasePath = $derived(socialPath ?? canonicalBasePath);
	const canonicalHref = $derived(localizedUrl(canonicalBasePath, origin, contentLang));
	const socialHref = $derived(localizedUrl(socialBasePath, origin, contentLang));
	const alternateEsHref = $derived(localizedUrl(canonicalBasePath, origin, 'es'));
	const alternateEnHref = $derived(localizedUrl(canonicalBasePath, origin, 'en'));
	const alternateDefaultHref = $derived(toAbsoluteUrl(canonicalBasePath, origin));
	// Fall back to the language-matched default OG card when a page supplies no image.
	const resolvedImage = $derived(image ?? defaultSocialImageFor(contentLang));
	const resolvedImageAlt = $derived(imageAlt ?? defaultSocialImageAltFor(contentLang));
	const imageHref = $derived(toAbsoluteUrl(resolvedImage, origin));
	const imageType = $derived(imageHref.split('?')[0]?.endsWith('.svg') ? 'image/svg+xml' : 'image/png');
	const schemaLanguage = $derived(schemaLanguageFor(contentLang));
	const structuredItems = $derived(Array.isArray(structuredData) ? structuredData : [structuredData]);
	const jsonLd = $derived(
		JSON.stringify({
			'@context': 'https://schema.org',
			'@graph': [
				{
					'@type': type === 'profile' ? 'ProfilePage' : 'WebPage',
					'@id': `${canonicalHref}#webpage`,
					name: title,
					description,
					url: canonicalHref,
					image: imageHref,
					inLanguage: schemaLanguage,
					isAccessibleForFree: true,
					primaryImageOfPage: {
						'@type': 'ImageObject',
						url: imageHref,
						width: imageWidth,
						height: imageHeight
					},
					isPartOf: {
						'@type': 'WebSite',
						'@id': `${origin}/#website`,
						name: SITE_NAME,
						url: origin
					},
					publisher: {
						'@type': 'Organization',
						'@id': `${origin}/#organization`,
						name: SITE_NAME
					}
				},
				...structuredItems
			]
		}).replace(/</g, '\\u003c')
	);
	const jsonLdTag = $derived(
		`<script type="application/ld+json">${jsonLd}<` + '/script>'
	);
</script>

<svelte:head>
	<title>{title}</title>
	<meta name="description" content={description} />
	<meta name="robots" content={robots} />
	<link rel="canonical" href={canonicalHref} />
	<link rel="alternate" hreflang="es-VE" href={alternateEsHref} />
	<link rel="alternate" hreflang="en" href={alternateEnHref} />
	<link rel="alternate" hreflang="x-default" href={alternateDefaultHref} />

	<meta property="og:title" content={title} />
	<meta property="og:description" content={description} />
	<meta property="og:type" content={type === 'article' ? 'article' : 'website'} />
	<meta property="og:url" content={socialHref} />
	<meta property="og:site_name" content={SITE_NAME} />
	<meta property="og:locale" content={locale} />
	<meta property="og:locale:alternate" content={locale === 'en_US' ? 'es_VE' : 'en_US'} />
	<meta property="og:image" content={imageHref} />
	<meta property="og:image:secure_url" content={imageHref} />
	<meta property="og:image:type" content={imageType} />
	<meta property="og:image:width" content={imageWidth.toString()} />
	<meta property="og:image:height" content={imageHeight.toString()} />
	<meta property="og:image:alt" content={resolvedImageAlt} />

	<meta name="twitter:card" content="summary_large_image" />
	<meta name="twitter:title" content={title} />
	<meta name="twitter:description" content={description} />
	<meta name="twitter:url" content={socialHref} />
	<meta name="twitter:image" content={imageHref} />
	<meta name="twitter:image:alt" content={resolvedImageAlt} />

	{@html jsonLdTag}
</svelte:head>
