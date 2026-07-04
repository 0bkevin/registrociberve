<script lang="ts">
	import { page } from '$app/state';

	import {
		DEFAULT_ROBOTS,
		DEFAULT_SOCIAL_IMAGE,
		DEFAULT_SOCIAL_IMAGE_ALT,
		DEFAULT_SOCIAL_IMAGE_HEIGHT,
		DEFAULT_SOCIAL_IMAGE_WIDTH,
		SITE_NAME,
		type JsonLd,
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
		robots?: string;
		structuredData?: JsonLd | JsonLd[];
	};

	let {
		title,
		description,
		canonicalPath,
		socialPath,
		type = 'website',
		image = DEFAULT_SOCIAL_IMAGE,
		imageAlt = DEFAULT_SOCIAL_IMAGE_ALT,
		imageWidth = DEFAULT_SOCIAL_IMAGE_WIDTH,
		imageHeight = DEFAULT_SOCIAL_IMAGE_HEIGHT,
		locale = 'es_VE',
		robots = DEFAULT_ROBOTS,
		structuredData = []
	}: Props = $props();

	const origin = $derived(page.url.origin);
	const canonicalHref = $derived(toAbsoluteUrl(canonicalPath ?? page.url.pathname, origin));
	const socialHref = $derived(toAbsoluteUrl(socialPath ?? canonicalPath ?? page.url.pathname, origin));
	const imageHref = $derived(toAbsoluteUrl(image, origin));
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

	<meta property="og:title" content={title} />
	<meta property="og:description" content={description} />
	<meta property="og:type" content={type === 'article' ? 'article' : 'website'} />
	<meta property="og:url" content={socialHref} />
	<meta property="og:site_name" content={SITE_NAME} />
	<meta property="og:locale" content={locale} />
	<meta property="og:image" content={imageHref} />
	<meta property="og:image:secure_url" content={imageHref} />
	<meta property="og:image:type" content="image/png" />
	<meta property="og:image:width" content={imageWidth.toString()} />
	<meta property="og:image:height" content={imageHeight.toString()} />
	<meta property="og:image:alt" content={imageAlt} />

	<meta name="twitter:card" content="summary_large_image" />
	<meta name="twitter:title" content={title} />
	<meta name="twitter:description" content={description} />
	<meta name="twitter:image" content={imageHref} />
	<meta name="twitter:image:alt" content={imageAlt} />

	{@html jsonLdTag}
</svelte:head>
