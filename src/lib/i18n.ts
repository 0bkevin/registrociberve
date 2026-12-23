import { ATTACK_TACTICS } from '$lib/taxonomy/crosswalks';
import type { Lang } from '$lib/ui';

/**
 * Shared UI copy and enum label maps.
 * Database-backed free text is translated server-side through General Translation.
 */

type Dict = {
	common: {
		close: string;
		pagination: string;
		shareFootnote: string;
		invalidShareImage: string;
	};
	nav: {
		directory: string;
		statistics: string;
		actors: string;
		campaigns: string;
		targets: string;
		claims: string;
		about: string;
		menu: string;
		closeMenu: string;
		langName: string;
		otherLangName: string;
		searchPlaceholder: string;
		noResults: string;
		searching: string;
	};
	search: {
		trigger: string;
		open: string;
		placeholder: string;
		groupIncidents: string;
		groupActors: string;
		groupObjectives: string;
		searching: string;
		prompt: string;
		promptHint: string;
		noResults: (q: string) => string;
		loadError: string;
		linkedCount: (n: number) => string;
		viewAll: string;
		hintNavigate: string;
		hintOpen: string;
		hintClose: string;
	};
	hero: {
		registry: string;
		updated: string;
		statement: string;
		headline: string;
		lede: string;
		ctaPrimary: string;
		ctaSecondary: string;
		descend: string;
		coverage: string;
		mostActive: string;
		mostTargeted: string;
	};
	stats: {
		incidents: string;
		organizations: string;
		actors: string;
		sources: string;
	};
	record: {
		heading: string;
		lede: string;
		peak: (year: number, count: string) => string;
		peakMonth: (month: string, count: string) => string;
		seriesAria: (span: string, count: string, year: number) => string;
	};
	archive: {
		edition: string;
		stateOfRecord: string;
		documented: string;
		methodTitle: string;
		methodBody: string;
		cite: string;
	};
	overview: {
		eyebrow: string;
		heading: string;
		lede: string;
		byIncidents: string;
		share: (pct: string) => string;
	};
	targets: {
		heading: string;
		sectorsTitle: string;
		typesTitle: string;
		orgsTitle: string;
	};
	actors: {
		heading: string;
		lede: string;
		typesTitle: string;
		viewAll: string;
	};
	cards: {
		actors: string;
		orgTypes: string;
	};
	evidence: {
		heading: string;
		statement: (total: string, sources: string) => string;
	};
	recent: {
		heading: string;
		lede: string;
		lead: string;
		latestEntry: string;
		viewEntry: string;
		viewAll: string;
		target: string;
		actor: string;
		date: string;
		entry: string;
		sources: string;
		unknownTarget: string;
		unknownActor: string;
		undated: string;
		empty: string;
		sourceCount: (count: number) => string;
	};
	cta: {
		heading: string;
		body: string;
		browse: string;
		statistics: string;
	};
	incident: {
		back: string;
		target: string;
		threatActor: string;
		knownImpact: string;
		overview: string;
		impactDetails: string;
		timeline: string;
		evidence: string;
		verificationNote: string;
		missingEvidence: string;
		targetProfile: string;
		attackerProfile: string;
		aliases: string;
		location: string;
		sector: string;
		orgType: string;
		domain: string;
		industry: string;
		website: string;
		malwareFamily: string;
		secondaryEffects: string;
		affectedAssets: string;
		primaryAsset: string;
		attackTechniques: string;
		attackVersionNote: (version: string) => string;
		attackTechniquesNote: string;
		tactic: string;
		sourceQuote: string;
		recordedExcerpt: string;
		evidenceSourceLabel: string;
		evidenceFromDescription: string;
		evidenceFromImpact: string;
		assetEvidenceToggle: string;
		campaigns: (n: number) => string;
		exposedRecords: string;
		affectedPeople: string;
		backActors: string;
		backTargets: string;
		linkedIncidents: string;
		statIncidents: string;
		confirmedCount: string;
		firstSeen: string;
		latestSeen: string;
		actorProfile: string;
		actorType: string;
		variant: string;
		employees: string;
		noIncidents: string;
		filterSearchTargets: string;
		filterSearchActors: string;
		filterEvidence: string;
		filterNoMatches: string;
		sortTargetAsc: string;
		sortActorAsc: string;
		noAliases: string;
		viewEvidence: string;
		inspectSite: string;
		noDescription: string;
		noShortDescription: string;
		showMore: string;
		showLess: string;
		noTimeline: string;
		noSources: string;
		unknown: string;
	};
	directory: {
		metaTitle: string;
		metaDescription: string;
		eyebrow: string;
		title: string;
		lede: string;
		searchPlaceholder: string;
		addFilter: string;
		filterValueSearch: string;
		anyOption: string;
		selectedCount: (n: number) => string;
		statIncidents: string;
		statActors: string;
		statTypes: string;
		statSectors: string;
		statYears: string;
		cols: { incident: string; targetActor: string; date: string; sources: string; actions: string };
		open: string;
		sort: string;
		show: string;
		showAll: string;
		pageInfo: (current: number, total: number) => string;
		prevPage: string;
		nextPage: string;
		clearAll: string;
		resultCount: (shown: number, total: number) => string;
		facets: {
			type: string;
			sector: string;
			evidence: string;
			actor: string;
			year: string;
			sources: string;
		};
		withSources: string;
		sortOptions: {
			date_desc: string;
			date_asc: string;
			title_asc: string;
			victim_asc: string;
			evidence_desc: string;
		};
		emptyTitle: string;
		clearFilters: string;
		loadMore: string;
		loadingMore: string;
		endOfResults: string;
		loadError: string;
		retry: string;
	};
	campaigns: {
		metaTitle: string;
		metaDescription: string;
		title: string;
		lede: string;
		count: (n: number) => string;
		kicker: string;
		back: string;
		dateRange: string;
		statCampaigns: string;
		statIncidents: string;
		empty: string;
		detailDescription: (name: string, incidents: number) => string;
	};
	entity: {
		actorsMetaTitle: string;
		actorsMetaDescription: string;
		victimsMetaTitle: string;
		victimsMetaDescription: string;
		actorsCount: (n: number) => string;
		victimsCount: (n: number) => string;
		searchActors: string;
		searchVictims: string;
		actorTypeFacet: string;
		sectorFacet: string;
		sortMost: string;
		sortLatest: string;
		sortName: string;
		statsRecords: string;
		statsActorTypes: string;
		statsSectors: string;
		statsIncidentRelationships: string;
		chartActorTypes: string;
		chartTopActors: string;
		chartSectors: string;
		chartTopTargets: string;
		incidents: (n: number) => string;
		untyped: string;
		noSector: string;
		emptyActors: string;
		emptyVictims: string;
	};
	about: {
		metaTitle: string;
		metaDescription: string;
		heading: string;
		lede: string;
		updatedLabel: string;
		updatedDate: string;
		tocTitle: string;
		summaryTitle: string;
		summaryParagraphs: string[];
		sections: { id: string; title: string; paragraphs: string[] }[];
		methodologyTitle: string;
		methodologyLede: string;
		methodologyColumns: { dimension: string; criterion: string; references: string };
		methodologyRows: { dimension: string; criterion: string; references: string }[];
		categoryGuideTitle: string;
		categoryGuideLede: string;
		categoryGuideRows: { category: string; meaning: string }[];
		evidenceGuideTitle: string;
		evidenceGuideLede: string;
		evidenceGuideRows: { level: string; meaning: string }[];
		limitationsTitle: string;
		limitations: string[];
		exportsTitle: string;
		exportsLede: string;
		exportsItems: { label: string; format: string; href: string; description: string }[];
		exportsNote: string;
		exportsLicense: string;
		exportsLicenseLink: string;
		exportsLicenseScope: string;
		referencesTitle: string;
		retrievedPrefix: string;
		retrievedFrom: string;
		authorTitle: string;
		authorCredit: string;
		authorName: string;
		authorBio: string;
		authorImageAlt: string;
		authorWebsiteUrl: string;
	};
	footer: {
		tagline: string;
		disclaimer: string;
		rights: string;
		appearance: string;
		language: string;
		light: string;
		dark: string;
		madeBy: string;
	};
	error: {
		notFoundLabel: string;
		notFoundTitle: string;
		notFoundBody: string;
		genericTitle: string;
		genericBody: string;
		requestedPath: string;
		home: string;
		search: string;
		directory: string;
		retry: string;
		detailLabel: string;
	};
};

const es: Dict = {
	common: {
		close: 'Cerrar', pagination: 'Paginación',
		shareFootnote: 'Registro público de incidentes de ciberseguridad en Venezuela.',
		invalidShareImage: 'No se pudo generar la imagen con los datos proporcionados.'
	},
	nav: {
		directory: 'Incidentes',
		statistics: 'Estadísticas',
		actors: 'Actores',
		campaigns: 'Campañas',
		targets: 'Objetivos',
		claims: 'Reclamos',
		about: 'Acerca de',
		menu: 'Menú',
		closeMenu: 'Cerrar menú',
		langName: 'ES',
		otherLangName: 'English',
		searchPlaceholder: 'Buscar...',
		noResults: 'No se encontraron incidentes',
		searching: 'Buscando...'
	},
	search: {
		trigger: 'Buscar en el registro',
		open: 'Abrir búsqueda',
		placeholder: 'Buscar incidentes...',
		groupIncidents: 'Incidentes',
		groupActors: 'Actores',
		groupObjectives: 'Objetivos',
		searching: 'Buscando…',
		prompt: 'Busca en todo el registro',
		promptHint: 'Incidentes, actores de amenaza y organizaciones afectadas.',
		noResults: (q) => `Sin resultados para «${q}»`,
		loadError: 'No se pudo realizar la búsqueda. Inténtalo de nuevo.',
		linkedCount: (n) => `${formatNumber(n, 'es')} ${n === 1 ? 'incidente' : 'incidentes'}`,
		viewAll: 'Ver todos los incidentes',
		hintNavigate: 'navegar',
		hintOpen: 'abrir',
		hintClose: 'cerrar'
	},
	hero: {
		registry: 'Registro de ciberincidentes · Venezuela',
		updated: 'Actualizado',
		statement: 'Los ciberataques en Venezuela, en cifras.',
		headline: 'Registro de incidentes de ciberseguridad en Venezuela',
		lede: 'Quién ataca, a quién y cuándo: un registro abierto de actores, objetivos y fechas.',
		ctaPrimary: 'Explorar el registro',
		ctaSecondary: 'Buscar una organización',
		descend: 'Desciende por el registro',
		coverage: 'Cobertura',
		mostActive: 'Actor más activo',
		mostTargeted: 'Más atacada'
	},
	stats: {
		incidents: 'Incidentes',
		organizations: 'Organizaciones',
		actors: 'Actores de amenaza',
		sources: 'Fuentes'
	},
	record: {
		heading: 'Actividad mensual',
		lede: 'Incidentes documentados mes a mes.',
		peak: (year, count) => `El pico llegó en ${year}: ${count} incidentes en un solo año.`,
		peakMonth: (month, count) => `Mes más activo: ${month}, ${count} incidentes.`,
		seriesAria: (span, count, year) => `Incidentes por mes, ${span}. Máximo de ${count} en ${year}.`
	},
	archive: {
		edition: 'Registro vivo',
		stateOfRecord: 'El estado del registro',
		documented: 'documentados de fuentes públicas',
		methodTitle: 'Cómo se compila',
		methodBody:
			'Cada entrada se recopila de fuentes públicas y conserva sus fuentes, fechas y notas de evidencia. Nada consta sin respaldo.',
		cite: 'Un registro abierto: cada entrada cita sus fuentes y puede consultarse y citarse.'
	},
	overview: {
		eyebrow: 'El registro, en datos',
		heading: 'Distribución de los incidentes',
		lede: 'Por tipo de ataque, sector y organización afectada.',
		byIncidents: 'por número de incidentes',
		share: (pct) => `${pct} del registro`
	},
	targets: {
		heading: 'Sobre quién recae',
		sectorsTitle: 'Sectores afectados',
		typesTitle: 'Tipos de incidente',
		orgsTitle: 'Organizaciones más atacadas'
	},
	actors: {
		heading: 'Principales actores',
		lede: 'Quiénes acumulan más incidentes en el registro.',
		typesTitle: 'Tipos de actor',
		viewAll: 'Ver todos los actores'
	},
	cards: {
		actors: 'Actores más activos',
		orgTypes: 'Tipo de organización afectada'
	},
	evidence: {
		heading: 'Evidencia y fuentes',
		statement: (total, sources) =>
			`${total} incidentes documentados citan ${sources} fuentes públicas.`
	},
	recent: {
		heading: 'Incidentes recientes',
		lede: 'Los últimos casos documentados en el registro.',
		lead: 'Más reciente',
		latestEntry: 'Última entrada',
		viewEntry: 'Ver la entrada',
		viewAll: 'Ver el registro completo',
		target: 'Objetivo',
		actor: 'Actor',
		date: 'Fecha',
		entry: 'Entrada',
		sources: 'Fuentes',
		unknownTarget: 'Objetivo desconocido',
		unknownActor: 'No atribuido',
		undated: 'Sin fecha',
		empty: 'Aún no hay entradas en el registro.',
		sourceCount: (count) => (count === 1 ? '1 fuente' : `${formatNumber(count, 'es')} fuentes`)
	},
	incident: {
		back: 'Todos los incidentes',
		target: 'Objetivo',
		threatActor: 'Actor de amenaza',
		knownImpact: 'Impacto conocido',
		overview: 'Resumen',
		impactDetails: 'Detalles del impacto',
		timeline: 'Cronología',
		evidence: 'Evidencia y fuentes',
		verificationNote: 'Nota de verificación',
		missingEvidence: 'Evidencia faltante',
		targetProfile: 'Perfil del objetivo',
		attackerProfile: 'Perfil del atacante',
		aliases: 'Alias conocidos',
		location: 'Ubicación',
		sector: 'Sector',
		orgType: 'Tipo de organización',
		domain: 'Dominio',
		industry: 'Industria',
		website: 'Sitio web',
		malwareFamily: 'Familia de malware',
		secondaryEffects: 'Efectos secundarios',
		affectedAssets: 'Activos afectados',
		primaryAsset: 'Principal',
		attackTechniques: 'Técnicas observadas',
		attackVersionNote: (version) => `MITRE ATT&CK v${version}`,
		attackTechniquesNote: 'Solo se registran técnicas descritas por una fuente; la confianza depende del origen de esa fuente.',
		tactic: 'Táctica',
		sourceQuote: 'Cita de la fuente',
		recordedExcerpt: 'Extracto registrado de la fuente',
		evidenceSourceLabel: 'Fuente',
		evidenceFromDescription: 'Descripción del registro',
		evidenceFromImpact: 'Impacto del registro',
		assetEvidenceToggle: 'Ver evidencia de activos',
		campaigns: (n) => (n === 1 ? 'Campaña' : 'Campañas'),
		exposedRecords: 'Registros expuestos',
		affectedPeople: 'Personas afectadas',
		backActors: 'Todos los actores',
		backTargets: 'Todos los objetivos',
		linkedIncidents: 'Incidentes vinculados',
		statIncidents: 'Incidentes',
		confirmedCount: 'A · Confirmados',
		firstSeen: 'Primer registro',
		latestSeen: 'Último registro',
		actorProfile: 'Perfil del actor',
		actorType: 'Tipo de actor',
		variant: 'Variante',
		employees: 'Empleados',
		noIncidents: 'No hay incidentes vinculados.',
		filterSearchTargets: 'Buscar por título, objetivo o descripción',
		filterSearchActors: 'Buscar por título, actor o descripción',
		filterEvidence: 'Evidencia',
		filterNoMatches: 'Ningún incidente coincide',
		sortTargetAsc: 'Objetivo A–Z',
		sortActorAsc: 'Actor A–Z',
		noAliases: 'Sin alias registrados.',
		viewEvidence: 'Ver evidencia principal',
		inspectSite: 'Inspeccionar sitio del objetivo',
		noDescription: 'No hay una descripción detallada de este incidente.',
		noShortDescription: 'No hay una descripción breve de este incidente.',
		showMore: 'Ver más',
		showLess: 'Ver menos',
		noTimeline: 'No hay eventos de cronología estructurados para este incidente.',
		noSources: 'No hay fuentes de evidencia asociadas a este incidente.',
		unknown: 'Desconocido'
	},
	cta: {
		heading: 'Consulta el registro completo',
		body: 'Busca por organización, sector o actor. Cada incidente cita sus fuentes.',
		browse: 'Explorar incidentes',
		statistics: 'Ver estadísticas'
	},
	directory: {
		metaTitle: 'Incidentes de ciberseguridad',
		metaDescription:
			'Busca por tipo, sector, organización, actor o año. Cada ficha conserva fechas y fuentes para revisar el caso.',
		eyebrow: 'El registro completo',
		title: 'Registro de incidentes',
		lede: 'Cada incidente documentado, con sus objetivos, actores y fuentes. Filtra y ordena para llegar a lo que buscas.',
		searchPlaceholder: 'Buscar por título, organización, sector o actor',
		addFilter: 'Filtrar',
		filterValueSearch: 'Buscar…',
		anyOption: 'Cualquiera',
		selectedCount: (n) => `${formatNumber(n, 'es')} seleccionados`,
		statIncidents: 'Incidentes',
		statActors: 'Actores',
		statTypes: 'Tipos',
		statSectors: 'Sectores',
		statYears: 'Años',
		cols: {
			incident: 'Incidente',
			targetActor: 'Objetivo / Actor',
			date: 'Fecha',
			sources: 'Fuentes',
			actions: 'Acciones'
		},
		open: 'Abrir',
		sort: 'Ordenar',
		show: 'Mostrar',
		showAll: 'Todos',
		pageInfo: (current, total) => `Página ${formatNumber(current, 'es')} de ${formatNumber(total, 'es')}`,
		prevPage: 'Página anterior',
		nextPage: 'Página siguiente',
		clearAll: 'Limpiar todo',
		resultCount: (shown, total) =>
			shown === total
				? `${formatNumber(total, 'es')} ${total === 1 ? 'incidente' : 'incidentes'}`
				: `${formatNumber(shown, 'es')} de ${formatNumber(total, 'es')}`,
		facets: {
			type: 'Tipo',
			sector: 'Sector',
			evidence: 'Nivel de evidencia',
			actor: 'Actor',
			year: 'Año',
			sources: 'Con fuentes'
		},
		withSources: 'Solo con fuentes',
		sortOptions: {
			date_desc: 'Más recientes',
			date_asc: 'Más antiguos',
			title_asc: 'Título A–Z',
			victim_asc: 'Objetivo A–Z',
			evidence_desc: 'Más fuentes'
		},
		emptyTitle: 'Ningún incidente coincide',
		clearFilters: 'Limpiar filtros',
		loadMore: 'Cargar más incidentes',
		loadingMore: 'Cargando…',
		endOfResults: 'Fin del registro',
		loadError: 'No se pudieron cargar más incidentes.',
		retry: 'Reintentar'
	},
	campaigns: {
		metaTitle: 'Campañas',
		metaDescription: 'Operaciones coordinadas que agrupan incidentes cibernéticos documentados en Venezuela, con alias, fechas y los incidentes vinculados por fuentes públicas.',
		title: 'Campañas',
		lede: 'Operaciones con nombre que agrupan varios incidentes. Un incidente solo se vincula cuando una fuente lo relaciona con la campaña.',
		count: (n) => (n === 1 ? '1 campaña' : `${n} campañas`),
		kicker: 'Campaña',
		back: 'Todas las campañas',
		dateRange: 'Periodo',
		statCampaigns: 'campañas',
		statIncidents: 'incidentes vinculados',
		empty: 'No hay campañas registradas.',
		detailDescription: (name, incidents) =>
			`${name} agrupa ${incidents === 1 ? '1 incidente documentado' : `${incidents} incidentes documentados`} en RegistroCiberVE.`
	},
	entity: {
		actorsMetaTitle: 'Actores de amenaza',
		actorsMetaDescription:
			'Consulta actores vinculados a incidentes de ciberseguridad en Venezuela y los casos donde aparecen.',
		victimsMetaTitle: 'Objetivos afectados',
		victimsMetaDescription:
			'Consulta organizaciones y servicios afectados y los incidentes vinculados en el registro.',
		actorsCount: (n) => `${formatNumber(n, 'es')} ${n === 1 ? 'actor' : 'actores'}`,
		victimsCount: (n) => `${formatNumber(n, 'es')} ${n === 1 ? 'objetivo' : 'objetivos'}`,
		searchActors: 'Buscar por nombre, alias, familia o vector',
		searchVictims: 'Buscar por nombre, dominio o sector',
		actorTypeFacet: 'Tipo de actor',
		sectorFacet: 'Sector',
		sortMost: 'Más incidentes',
		sortLatest: 'Actividad reciente',
		sortName: 'Nombre A–Z',
		statsRecords: 'Registros',
		statsActorTypes: 'Tipos de actor',
		statsSectors: 'Sectores',
		statsIncidentRelationships: 'Relaciones con incidentes',
		chartActorTypes: 'Distribución por tipo',
		chartTopActors: 'Actores con más incidentes',
		chartSectors: 'Distribución por sector',
		chartTopTargets: 'Objetivos con más incidentes',
		incidents: (n) => `${formatNumber(n, 'es')} ${n === 1 ? 'incidente' : 'incidentes'}`,
		untyped: 'Sin tipo',
		noSector: 'Sin sector',
		emptyActors: 'Ningún actor coincide',
		emptyVictims: 'Ninguna organización coincide'
	},
	about: {
		metaTitle: 'Metodología del registro',
		metaDescription:
			'Consulta los criterios usados para definir, clasificar y documentar incidentes, actores, objetivos, impactos y fuentes.',
		heading: 'Criterios de clasificación del registro',
		lede:
			'El criterio central es separar hechos verificables, inferencias y reclamos de terceros.',
		updatedLabel: 'Actualizado',
		updatedDate: '23 de diciembre de 2026',
		tocTitle: 'Contenido',
		summaryTitle: 'Resumen',
		summaryParagraphs: [
			'RegistroCiberVE usa el término incidente de ciberseguridad para nombrar sucesos que comprometen o amenazan la confidencialidad, integridad o disponibilidad de sistemas o datos, o que vulneran políticas de seguridad. Esta definición sigue la terminología del National Institute of Standards and Technology (NIST) y permite registrar hechos sin presumir intención ni autoría (National Institute of Standards and Technology, n.d.-a, n.d.-b).',
			'La función de RegistroCiberVE es documental. Queda fuera del rol de un Computer Security Incident Response Team (CSIRT), de una autoridad nacional o de un canal oficial de reporte. Recoge fuentes públicas, separa hechos de inferencias y conserva el nivel de confianza asociado a cada dato.'
		],
		sections: [
			{
				id: 'registro',
				title: 'Qué es RegistroCiberVE',
				paragraphs: [
					'RegistroCiberVE es un registro público y bilingüe de incidentes de ciberseguridad que afectan a organizaciones, servicios, plataformas, sistemas, datos y personas vinculadas con Venezuela. Reúne información dispersa en una estructura consultable, con fuentes, fechas, víctimas, actores, impactos y niveles de confianza.',
					'El proyecto prioriza trazabilidad y corrección. Cada registro debe poder revisarse, citarse y corregirse cuando aparezca mejor evidencia.'
				]
			},
			{
				id: 'unidad',
				title: 'Unidad de registro',
				paragraphs: [
					'La unidad principal es el incidente. Un ciberataque se registra cuando la evidencia permite sostener una acción hostil. También se registran filtraciones, exposiciones, compromisos de cuenta, interrupciones de servicio y publicaciones de datos cuando afectan sistemas, datos, personas u organizaciones vinculadas con Venezuela.',
					'Usar incidente evita afirmar intención, éxito técnico o autoría cuando la evidencia pública no lo permite. La atribución se registra por separado en la relación entre incidente y actor. Esa relación guarda el rol del actor, el nivel de confianza, la base de atribución y la fuente del reclamo, cuando existe.'
				]
			},
			{
				id: 'inclusion',
				title: 'Inclusión en el registro principal',
				paragraphs: [
					'El listado principal y sus estadísticas incluyen únicamente registros con una decisión editorial de inclusión. Esa decisión no confirma todas las afirmaciones, el método o la identidad del actor: la confianza de cada dato se conserva por separado.',
					'Los reclamos pendientes de verificación y los registros excluidos o contextuales se consultan en una sección separada, sin sumar a los totales principales. Conservan sus fuentes y el motivo de la decisión. Una referencia de dominio, un aviso de mantenimiento o un error web aislado no bastan para establecer un incidente de seguridad. Un reclamo desmentido no se etiqueta simplemente como pendiente.',
					'Los nuevos registros quedan pendientes de revisión. Si aparece evidencia suficiente, pueden incorporarse al listado principal sin perder su identidad ni sus fuentes.'
				]
			},
			{
				id: 'taxonomia',
				title: 'Tipo de incidente y nivel de evidencia',
				paragraphs: [
					'Cada incidente tiene uno de ocho tipos públicos: filtración o venta de datos, interrupción de servicio, ransomware o extorsión, desfiguración o alteración, toma de cuentas, intrusión o acceso no autorizado, fraude o suplantación, y sin determinar. El tipo describe lo que el actor afirmó o las fuentes reportaron como objetivo o efecto, aunque no esté verificado. La lista es propia del registro. Como la del European Repository of Cyber Incidents (EuRepoC), es corta y fija, y la incertidumbre se registra aparte (European Repository of Cyber Incidents, 2023).',
					'Detrás del tipo público se conserva una clasificación detallada con los pares oficiales de clase y tipo de la Reference Security Incident Taxonomy (RSIT) de la European Union Agency for Cybersecurity (ENISA) y la comunidad Task Force Computer Security Incident Response Teams (TF-CSIRT), con la terminología en español de la Guía Nacional de Notificación y Gestión de Ciberincidentes. La base de datos rechaza subcategorías fuera de esa lista (European Union Agency for Cybersecurity, n.d.; Consejo Nacional de Ciberseguridad, 2020).',
					'El nivel de evidencia es una dimensión separada del tipo y de la atribución. A · Confirmado: la víctima o una autoridad reconoció el incidente. B · Corroborado: una fuente independiente del actor observó o verificó el efecto. C · No verificado: sólo consta la afirmación del actor o reportes que la repiten. D · Disputado: la víctima, una autoridad o un análisis independiente contradice la afirmación. Cada nivel se justifica con una razón breve.',
					'Esta escala es propia. Adapta los niveles de certeza del CyberPeace Institute (confirmado, probable y posible) con tres diferencias. Aquí una cita textual de la víctima en un medio basta para confirmar; allí el caso sería probable. Aquí se publican como no verificados los reclamos sin pruebas, que esa base deja fuera. Y el nivel disputado no existe allí. Por eso un caso de nivel C es un reclamo documentado, no un ataque comprobado (CyberPeace Institute, n.d.).',
					'Cada fuente se marca según su origen: víctima o autoridad, verificación independiente, repetición del reclamo, publicación del actor o contexto. Un medio o un rastreador que sólo repite un reclamo no lo corrobora. El registro ya no publica el vector de entrada de cada incidente: seguía la lista de la revisión 2 de NIST SP 800-61, retirada en 2025, y la revisión 3 no incluye esa lista (Nelson et al., 2025).'
				]
			},
			{
				id: 'tecnicas',
				title: 'Activos, técnicas y campañas',
				paragraphs: [
					'Cada incidente registra el activo afectado según las fuentes o el resumen del registro, e indica en cuál se basa: sitio web, base de datos, sistema interno, correo, cuenta en redes sociales, dispositivo de usuario, infraestructura de red, sistema industrial, servicio en la nube, documentos o personas. Uno es el principal. Si no consta, el activo queda como desconocido. Las categorías siguen el criterio de activos de VERIS (VERIS Community, 2025).',
					'El método se describe con técnicas de MITRE ATT&CK Enterprise, versión 20.1, sólo cuando una fuente lo menciona con palabras que corresponden a la técnica. Nunca se deduce del tipo de incidente ni de la reputación del actor. Cada técnica cita su fuente y el fragmento textual que la respalda, y su confianza depende del origen de esa fuente. La mayoría de los casos públicos no documenta el método, así que la ausencia de una técnica no significa que no se haya usado (MITRE Corporation, 2026).',
					'Una campaña agrupa incidentes de una operación coordinada con nombre, como una operación con etiqueta o una campaña que una fuente nombra. Un incidente se vincula sólo cuando una de sus fuentes lo ubica dentro de esa campaña. Si una fuente reporta un segundo efecto del mismo incidente, se agrega como efecto secundario con otro par oficial RSIT.'
				]
			},
			{
				id: 'impacto',
				title: 'Impacto',
				paragraphs: [
					'El impacto se registra por dimensión. El esquema distingue confidencialidad, integridad, disponibilidad, datos, personas, sistemas, dinero y disponibilidad del servicio. También conserva conteos, tipos de datos expuestos, tipos de archivos, sistemas afectados, identificadores Common Vulnerabilities and Exposures (CVE) y una descripción de impacto cuando la fuente lo permite. El daño puede ser físico o digital, económico, psicológico, reputacional o social (Agrafiotis et al., 2018). El registro no mide todos esos daños: recoge los efectos que constan en fuentes públicas.',
					'La cantidad de datos expuestos se guarda con quién la da: el afectado o una autoridad la confirma, un tercero que tuvo los datos la cuenta, o alguien la reclama. Las tres nunca se suman entre sí. Esta división es propia del registro: no se encontró un estándar para sumar datos que sólo se reclaman. Cada cifra lleva la cita que la sostiene, tomada de una fuente o, en unos pocos casos, del resumen del propio registro. Un reclamo que el afectado niega sigue contando como reclamado; los incidentes disputados quedan fuera de los totales.',
					'De cada incidente cuenta su cifra más alta, y el total es de registros, no de personas únicas, como en los informes de Privacy Rights Clearinghouse. Algunos reclamos cuentan personas o cuentas, y se suman como registros; los archivos y los gigabytes no se suman. Varios reclamos pueden repetir los mismos datos: por eso el total se da también contando una sola vez los que describen la misma base o población, y sin el reclamo más grande. El valor típico es la mediana, porque unos pocos reclamos enormes mueven cualquier promedio (Edwards et al., 2016; Privacy Rights Clearinghouse, 2026).',
					'La exposición se da por confirmada sólo cuando el afectado o una autoridad reconoce que alguien ajeno obtuvo o vio los datos. Es más estricto que VERIS, donde basta un indicio de ese acceso, venga de quien venga (VERIS Community, 2025).',
					'El registro no publica un nivel compuesto de severidad. El National Cyber Incident Scoring System (NCISS) de la Cybersecurity and Infrastructure Security Agency (CISA) requiere información interna de la víctima, como el impacto funcional, el impacto sobre la información o la recuperabilidad, que las fuentes públicas rara vez aportan. Por eso sólo se muestra el impacto observable: el alcance afectado y si se afectó un servicio crítico (Cybersecurity and Infrastructure Security Agency, n.d.).'
				]
			},
			{
				id: 'sujetos',
				title: 'Víctimas y actores',
				paragraphs: [
					'La víctima se clasifica por sector, tipo de víctima, criticidad, servicio público y rol dentro del incidente. El sector usa una lista propia pensada para un registro con fuerte presencia de instituciones públicas: gobierno, defensa y seguridad, banca, telecomunicaciones, medios, energía, salud, educación, comercio e industria, transporte, tecnología, sociedad civil y personas. Esto permite distinguir una organización afectada directamente, un grupo de personas cuyos datos fueron expuestos, una plataforma usada como infraestructura o usuarios impactados de forma indirecta.',
					'El actor se trata como una hipótesis documentada. Su rol distingue al autor señalado del facilitador, como un intermediario o quien republica una filtración. La base de atribución indica quién lo señala: el propio actor, la víctima, una autoridad, investigadores, la prensa o fuentes en disputa, categorías cercanas a las de EuRepoC (European Repository of Cyber Incidents, 2023). La confianza es baja, media o alta, y una reivindicación del propio actor siempre tiene confianza baja. Si ninguna fuente identifica al actor, el incidente queda como no atribuido, sin un actor genérico.'
				]
			},
			{
				id: 'evidencia',
				title: 'Evidencia y trazabilidad',
				paragraphs: [
					'Cada fuente conserva categoría, propósito, nivel de confianza y afirmaciones respaldadas. Una fuente puede ser primaria, corroborante, contextual, de atribución, de impacto, de cronología o de contradicción. Esta distinción evita usar una fuente contextual como prueba principal y permite registrar incertidumbre, relevancia y conflictos de evidencia.',
					'Los reportes se reciben, revisan y clasifican siguiendo la idea de triaje del Forum of Incident Response and Security Teams (FIRST). El registro no presta los demás servicios de un equipo de respuesta (Forum of Incident Response and Security Teams, n.d.).'
				]
			},
			{
				id: 'correcciones',
				title: 'Correcciones y reportes',
				paragraphs: [
					'Si una persona encuentra un error sobre un incidente, una víctima o un atacante, puede usar el formulario Reportar error en la página del registro correspondiente. El formulario permite explicar qué debe revisarse y agregar una fuente que respalde la corrección.',
					'Los reportes se revisan antes de modificar la base de datos. Este flujo conserva la trazabilidad del cambio y evita reemplazar un dato por una afirmación sin evidencia.'
				]
			}
		],
		methodologyTitle: 'Aplicación al modelo de datos',
		methodologyLede:
			'El esquema complementa el incidente con tablas separadas para clasificaciones, activos, técnicas, campañas, impactos, fuentes, verificación, víctimas y actores. Esta separación permite corregir una dimensión sin alterar las demás.',
		methodologyColumns: {
			dimension: 'Dimensión',
			criterion: 'Criterio aplicado',
			references: 'Referencias'
		},
		methodologyRows: [
			{
				dimension: 'Identificación',
				criterion:
					'El título y la descripción identifican qué ocurrió. El tipo, la clasificación RSIT, el nivel de evidencia, el impacto y la atribución se documentan en dimensiones separadas para no mezclar hechos observables con evaluación analítica.',
				references: 'NIST, glosario'
			},
			{
				dimension: 'Fechas y cronología',
				criterion:
					'La fecha pública, la fecha reclamada por el actor, la fecha primaria de cronología y los eventos ordenados separan descubrimiento, compromiso, exfiltración, publicación, reclamo, divulgación, remediación y actualizaciones.',
				references: 'VERIS 1.4'
			},
			{
				dimension: 'Clasificación',
				criterion:
					'Un tipo público entre ocho y un par oficial de clase y tipo RSIT, con taxonomía, versión, fuente y justificación. La base de datos sólo admite pares oficiales y una clasificación primaria por incidente; los efectos secundarios se registran como pares adicionales.',
				references: 'ENISA/TF-CSIRT RSIT; Guía Nacional de Notificación; EuRepoC'
			},
			{
				dimension: 'Activo y técnica',
				criterion:
					'Activo afectado, con uno principal, y técnicas de MITRE ATT&CK con táctica, fuente, cita textual y confianza según el origen de la fuente.',
				references: 'MITRE ATT&CK v20.1; VERIS 1.4'
			},
			{
				dimension: 'Campaña',
				criterion:
					'Operaciones coordinadas con nombre. Cada vínculo con un incidente cita la fuente que lo respalda.',
				references: 'STIX 2.1'
			},
			{
				dimension: 'Nivel de evidencia',
				criterion:
					'Confirmado, corroborado, no verificado o disputado, con una razón breve. Cada fuente registra su origen: víctima o autoridad, verificación independiente, repetición del reclamo, publicación del actor o contexto.',
				references: 'Escala propia, adaptada de CyberPeace Institute'
			},
			{
				dimension: 'Impacto',
				criterion:
					'Impactos por dimensión, datos expuestos, sistemas afectados, identificadores CVE, alcance afectado e impacto en servicios críticos se registran como campos separados. No se publica un nivel compuesto de severidad.',
				references: 'VERIS 1.4; Agrafiotis et al.; Privacy Rights Clearinghouse'
			},
			{
				dimension: 'Víctima',
				criterion:
					'Sector, tipo de víctima, criticidad, servicio público y rol se registran por separado para distinguir sujeto afectado, infraestructura y grupo de titulares de datos. El sector tiene equivalencias con STIX 2.1 y la Directiva NIS2.',
				references: 'STIX 2.1; Directiva NIS2'
			},
			{
				dimension: 'Actor',
				criterion:
					'Tipo de actor, forma (grupo, individuo, marca o movimiento), motivación, rol, base de atribución, confianza y fuente del reclamo se registran como campos distintos. El tipo y la motivación tienen equivalencias con STIX 2.1.',
				references: 'STIX 2.1; EuRepoC'
			},
			{
				dimension: 'Evidencia',
				criterion:
					'Cada fuente conserva propósito, categoría, nivel de confianza y afirmaciones que respalda.',
				references: 'FIRST CSIRT Services Framework'
			},
			{
				dimension: 'Verificación',
				criterion:
					'Las notas de verificación registran si existe declaración oficial, la fuente más fuerte, evidencia faltante, evidencia contradictoria y notas del analista.',
				references: 'FIRST CSIRT Services Framework'
			}
		],
		categoryGuideTitle: 'Tipos de incidente',
		categoryGuideLede:
			'Estos tipos corresponden al filtro público. Clasifican lo que se afirmó o reportó como objetivo o efecto, aunque no esté verificado; la certeza se expresa con el nivel de evidencia.',
		categoryGuideRows: [
			{
				category: 'Filtración o venta de datos',
				meaning:
					'Datos robados, publicados, ofrecidos en venta o expuestos, incluidas credenciales y bases de datos ofrecidas en foros.'
			},
			{
				category: 'Interrupción de servicio',
				meaning:
					'Un servicio, sitio, red o plataforma quedó o se afirma que quedó indisponible o degradado: denegación de servicio, caídas, derribos o sabotaje.'
			},
			{
				category: 'Ransomware o extorsión',
				meaning:
					'Cifrado por ransomware o extorsión de una marca de ransomware, incluido el listado de una víctima en un sitio de filtración.'
			},
			{
				category: 'Desfiguración o alteración',
				meaning: 'Contenido público alterado sin autorización, como la desfiguración de un sitio web o mensajes insertados.'
			},
			{
				category: 'Toma de cuentas',
				meaning: 'Cuentas de redes sociales, correo, mensajería u otros servicios tomadas por terceros.'
			},
			{
				category: 'Intrusión o acceso no autorizado',
				meaning:
					'Acceso no autorizado a sistemas, paneles, repositorios o redes, infección con malware o venta de accesos, sin que la publicación de datos sea el efecto principal.'
			},
			{
				category: 'Fraude o suplantación',
				meaning: 'Phishing, suplantación de marcas o dominios, transacciones fraudulentas o uso indebido de recursos.'
			},
			{
				category: 'Sin determinar',
				meaning:
					'Las fuentes no dicen qué ocurrió, por ejemplo un «ciberataque» genérico sin efecto descrito o una lista de objetivos sin efecto reclamado.'
			}
		],
		evidenceGuideTitle: 'Niveles de evidencia',
		evidenceGuideLede:
			'El nivel de evidencia indica qué tan sólida es la prueba pública de que el incidente ocurrió. No indica quién lo hizo: la atribución se registra aparte. Las letras A–D son propias del registro y no equivalen a las letras de fiabilidad de la fuente del código del Almirantazgo (Admiralty code); se aproximan, en cambio, a su escala de credibilidad de la información, del 1 al 6.',
		evidenceGuideRows: [
			{
				level: 'A · Confirmado',
				meaning:
					'La víctima, su vocero o una autoridad competente reconoció el incidente o sus efectos, directamente o en una cita textual.'
			},
			{
				level: 'B · Corroborado',
				meaning:
					'Sin reconocimiento oficial, pero una fuente independiente del actor observó o verificó el efecto: capturas archivadas, mediciones, periodistas o investigadores que revisaron los datos.'
			},
			{
				level: 'C · No verificado',
				meaning:
					'Sólo consta la afirmación del actor o reportes que la repiten sin verificarla, como rastreadores de sitios de filtración o notas que citan el reclamo.'
			},
			{
				level: 'D · Disputado',
				meaning:
					'La víctima o una autoridad lo desmintió, o un análisis independiente encontró datos reciclados, fabricados o un reclamo falso.'
			}
		],
		limitationsTitle: 'Alcance y límites',
		limitations: [
			'El registro usa fuentes públicas. Cuando la evidencia es insuficiente, el campo queda como desconocido o con baja confianza.',
			'El nivel de evidencia describe las fuentes públicas disponibles, no la verdad técnica del incidente. Un reconocimiento oficial confirma que la víctima o la autoridad admite el hecho, no su causa ni su autoría.',
			'Las técnicas ATT&CK sólo se registran cuando una fuente describe el método. Su ausencia no significa que no se haya usado.',
			'El tipo, el nivel de evidencia, el origen de las fuentes, la atribución, los activos, las técnicas, las campañas, los efectos secundarios y las cantidades de datos se asignaron o revisaron con modelos de inteligencia artificial, que también decidieron los casos dudosos. Las citas de los activos, las técnicas, los efectos secundarios y las cantidades se comprueban de forma automática contra el texto guardado. No se ha medido la fiabilidad entre codificadores humanos.',
			'La atribución se mantiene separada del incidente. Un reclamo del actor, una declaración de la víctima y una evaluación técnica conservan pesos probatorios distintos.'
		],
		exportsTitle: 'Datos abiertos y exportación',
		exportsLede:
			'El registro público puede descargarse completo en formatos legibles por máquina, con correspondencias explícitas a ENISA RSIT, MITRE ATT&CK v20.1, STIX 2.1, VERIS 1.4, NIS2 y credibilidad del Almirantazgo.',
		exportsItems: [
			{
				label: 'Bundle STIX 2.1',
				format: 'application/stix+json',
				href: '/api/stix?download=1',
				description:
					'Objetos incident, identity, threat-actor, attack-pattern, campaign y relaciones trazables (también disponible por incidente en /api/stix?incident=<id>).'
			},
			{
				label: 'Dataset completo (JSON)',
				format: 'application/json',
				href: '/api/dataset?format=json&download=1',
				description:
					'Incidentes públicos con fuentes, activos afectados, técnicas ATT&CK, campañas y correspondencias a estándares externos.'
			},
			{
				label: 'Tabla plana de incidentes (CSV)',
				format: 'text/csv',
				href: '/api/dataset?format=csv&download=1',
				description:
					'Una fila por incidente público (RFC 4180, UTF-8) con columnas multivalor codificadas como arreglos JSON; pensado para R, Python y análisis programático. Si se abre en una hoja de cálculo, importe todas las columnas como texto sin formato (algunos identificadores comienzan por «-»).'
			}
		],
		exportsNote:
			'Las exportaciones incluyen únicamente incidentes incluidos en el registro público y conservan los textos en su idioma fuente (español).',
		exportsLicense: 'Puedes reutilizar los datos, también con fines comerciales, si citas RegistroCiberVE. Licencia:',
		exportsLicenseLink: 'Creative Commons Atribución 4.0 (CC BY 4.0)',
		exportsLicenseScope:
			'La licencia no cubre los fragmentos citados ni los documentos enlazados, que pertenecen a sus titulares, ni el contenido de MITRE ATT&CK:',
		referencesTitle: 'Referencias',
		retrievedPrefix: 'Recuperado el 23 de diciembre de 2026',
		retrievedFrom: 'de',
		authorTitle: 'Autoría',
		authorCredit: 'Elaborado por',
		authorName: 'Kevin Bravo',
		authorBio:
			'Ingeniero líder en Standard, con más de 5 años de experiencia, y estudiante de la Maestría en Gerencia Pública del Instituto de Estudios Superiores de Administración (IESA).',
		authorImageAlt: 'Foto de Kevin Bravo',
		authorWebsiteUrl: 'https://kevinbravo.com'
	},
	footer: {
		tagline: 'Incidentes de ciberseguridad en Venezuela',
		disclaimer:
			'Información recopilada de fuentes públicas. Cada registro cita su evidencia.',
		rights: 'Todos los registros citan sus fuentes.',
		appearance: 'Apariencia',
		language: 'Idioma',
		light: 'Claro',
		dark: 'Oscuro',
		madeBy: 'Hecho por'
	},
	error: {
		notFoundLabel: 'No encontrada',
		notFoundTitle: 'Esta página no está en el registro',
		notFoundBody:
			'La dirección que buscas no existe o cambió de lugar.',
		genericTitle: 'Algo falló de nuestro lado',
		genericBody:
			'Intenta de nuevo en un momento.',
		requestedPath: 'Ruta solicitada',
		home: 'Volver al inicio',
		search: 'Buscar en el registro',
		directory: 'Ver el directorio',
		retry: 'Reintentar',
		detailLabel: 'Detalle técnico'
	}
};

const en: Dict = {
	common: {
		close: 'Close', pagination: 'Pagination',
		shareFootnote: 'Public registry of cybersecurity incidents in Venezuela.',
		invalidShareImage: 'Unable to generate the image from the supplied data.'
	},
	nav: {
		directory: 'Incidents',
		statistics: 'Statistics',
		actors: 'Threat actors',
		campaigns: 'Campaigns',
		targets: 'Targets',
		claims: 'Claims',
		about: 'About',
		menu: 'Menu',
		closeMenu: 'Close menu',
		langName: 'EN',
		otherLangName: 'Español',
		searchPlaceholder: 'Search incidents...',
		noResults: 'No incidents found',
		searching: 'Searching...'
	},
	search: {
		trigger: 'Search the registry',
		open: 'Open search',
		placeholder: 'Search…',
		groupIncidents: 'Incidents',
		groupActors: 'Threat actors',
		groupObjectives: 'Objectives',
		searching: 'Searching…',
		prompt: 'Search the whole record',
		promptHint: 'Incidents, threat actors, and affected organizations.',
		noResults: (q) => `No results for “${q}”`,
		loadError: 'Unable to search. Please try again.',
		linkedCount: (n) => `${formatNumber(n, 'en')} ${n === 1 ? 'incident' : 'incidents'}`,
		viewAll: 'View all incidents',
		hintNavigate: 'navigate',
		hintOpen: 'open',
		hintClose: 'close'
	},
	hero: {
		registry: 'Cyber-incident registry · Venezuela',
		updated: 'Updated',
		statement: 'Venezuela’s cyberattacks, by the numbers.',
		headline: 'A public record of cybersecurity incidents in Venezuela',
		lede: 'Who attacks, whom, and when: an open record of actors, targets, and dates.',
		ctaPrimary: 'Explore the registry',
		ctaSecondary: 'Find an organization',
		descend: 'Descend through the record',
		coverage: 'Coverage',
		mostActive: 'Most active actor',
		mostTargeted: 'Most-targeted'
	},
	stats: {
		incidents: 'Incidents',
		organizations: 'Organizations',
		actors: 'Threat actors',
		sources: 'Sources'
	},
	record: {
		heading: 'Monthly activity',
		lede: 'Incidents documented month by month.',
		peak: (year, count) => `The peak came in ${year}: ${count} incidents in a single year.`,
		peakMonth: (month, count) => `Busiest month: ${month}, ${count} incidents.`,
		seriesAria: (span, count, year) => `Incidents per month, ${span}. Peak of ${count} in ${year}.`
	},
	archive: {
		edition: 'Living record',
		stateOfRecord: 'The state of the record',
		documented: 'documented from public sources',
		methodTitle: 'How it is compiled',
		methodBody:
			'Every entry is compiled from public sources and keeps its sources, dates, and evidence notes. Nothing is recorded without support.',
		cite: 'An open record: every entry cites its sources, and can be consulted and cited.'
	},
	overview: {
		eyebrow: 'The registry, in data',
		heading: 'Incident breakdown',
		lede: 'By attack type, sector, and affected organization.',
		byIncidents: 'by incident count',
		share: (pct) => `${pct} of the record`
	},
	targets: {
		heading: 'Who bears it',
		sectorsTitle: 'Affected sectors',
		typesTitle: 'Incident types',
		orgsTitle: 'Most-targeted organizations'
	},
	actors: {
		heading: 'Leading actors',
		lede: 'Who accounts for the most documented incidents.',
		typesTitle: 'Actor types',
		viewAll: 'View all actors'
	},
	cards: {
		actors: 'Most active threat actors',
		orgTypes: 'Targeted organization types'
	},
	evidence: {
		heading: 'Evidence and sources',
		statement: (total, sources) =>
			`${total} documented incidents cite ${sources} public sources.`
	},
	recent: {
		heading: 'Recent incidents',
		lede: 'The latest cases documented on the record.',
		lead: 'Most recent',
		latestEntry: 'Latest entry',
		viewEntry: 'View entry',
		viewAll: 'View the full registry',
		target: 'Target',
		actor: 'Actor',
		date: 'Date',
		entry: 'Entry',
		sources: 'Sources',
		unknownTarget: 'Unknown target',
		unknownActor: 'Unattributed',
		undated: 'Undated',
		empty: 'No entries on the record yet.',
		sourceCount: (count) => (count === 1 ? '1 source' : `${formatNumber(count, 'en')} sources`)
	},
	incident: {
		back: 'All incidents',
		target: 'Target',
		threatActor: 'Threat actor',
		knownImpact: 'Known impact',
		overview: 'Overview',
		impactDetails: 'Impact details',
		timeline: 'Timeline',
		evidence: 'Evidence & sources',
		verificationNote: 'Verification note',
		missingEvidence: 'Missing evidence',
		targetProfile: 'Target profile',
		attackerProfile: 'Attacker profile',
		aliases: 'Known aliases',
		location: 'Location',
		sector: 'Sector',
		orgType: 'Organization type',
		domain: 'Domain',
		industry: 'Industry',
		website: 'Website',
		malwareFamily: 'Malware family',
		secondaryEffects: 'Secondary effects',
		affectedAssets: 'Affected assets',
		primaryAsset: 'Primary',
		attackTechniques: 'Observed techniques',
		attackVersionNote: (version) => `MITRE ATT&CK v${version}`,
		attackTechniquesNote: 'Only techniques described by a source are recorded; confidence follows that source’s origin.',
		tactic: 'Tactic',
		sourceQuote: 'Source quote',
		recordedExcerpt: 'Recorded source excerpt',
		evidenceSourceLabel: 'Source',
		evidenceFromDescription: 'Registry description',
		evidenceFromImpact: 'Registry impact',
		assetEvidenceToggle: 'View asset evidence',
		campaigns: (n) => (n === 1 ? 'Campaign' : 'Campaigns'),
		exposedRecords: 'Exposed records',
		affectedPeople: 'Affected people',
		backActors: 'All threat actors',
		backTargets: 'All targets',
		linkedIncidents: 'Linked incidents',
		statIncidents: 'Incidents',
		confirmedCount: 'A · Confirmed',
		firstSeen: 'First seen',
		latestSeen: 'Latest seen',
		actorProfile: 'Actor profile',
		actorType: 'Actor type',
		variant: 'Variant',
		employees: 'Employees',
		noIncidents: 'No linked incidents recorded.',
		filterSearchTargets: 'Search by title, target, or description',
		filterSearchActors: 'Search by title, actor, or description',
		filterEvidence: 'Evidence',
		filterNoMatches: 'No incidents match',
		sortTargetAsc: 'Target A–Z',
		sortActorAsc: 'Actor A–Z',
		noAliases: 'No aliases recorded.',
		viewEvidence: 'View primary evidence',
		inspectSite: 'Inspect target website',
		noDescription: 'No detailed description is available for this incident.',
		noShortDescription: 'No short description is available for this incident.',
		showMore: 'Show more',
		showLess: 'Show less',
		noTimeline: 'No structured timeline events are available for this incident.',
		noSources: 'No evidence sources are currently attached to this incident.',
		unknown: 'Unknown'
	},
	cta: {
		heading: 'Consult the full registry',
		body: 'Search by organization, sector, or actor. Every incident cites its sources.',
		browse: 'Browse incidents',
		statistics: 'View statistics'
	},
	directory: {
		metaTitle: 'Cybersecurity incidents',
		metaDescription:
			'Search by type, sector, organization, actor, or year. Each record keeps dates and sources for review.',
		eyebrow: 'The full record',
		title: 'Incident registry',
		lede: 'Every documented incident, with its targets, actors, and sources. Filter and sort to reach exactly what you need.',
		searchPlaceholder: 'Search by title, organization, sector, or actor',
		addFilter: 'Filter',
		filterValueSearch: 'Search…',
		anyOption: 'Any',
		selectedCount: (n) => `${formatNumber(n, 'en')} selected`,
		statIncidents: 'Incidents',
		statActors: 'Actors',
		statTypes: 'Types',
		statSectors: 'Sectors',
		statYears: 'Years',
		cols: {
			incident: 'Incident',
			targetActor: 'Target / Actor',
			date: 'Date',
			sources: 'Sources',
			actions: 'Actions'
		},
		open: 'Open',
		sort: 'Sort',
		show: 'Show',
		showAll: 'All',
		pageInfo: (current, total) => `Page ${formatNumber(current, 'en')} of ${formatNumber(total, 'en')}`,
		prevPage: 'Previous page',
		nextPage: 'Next page',
		clearAll: 'Clear all',
		resultCount: (shown, total) =>
			shown === total
				? `${formatNumber(total, 'en')} ${total === 1 ? 'incident' : 'incidents'}`
				: `${formatNumber(shown, 'en')} of ${formatNumber(total, 'en')}`,
		facets: {
			type: 'Type',
			sector: 'Sector',
			evidence: 'Evidence level',
			actor: 'Actor',
			year: 'Year',
			sources: 'With sources'
		},
		withSources: 'With sources only',
		sortOptions: {
			date_desc: 'Newest',
			date_asc: 'Oldest',
			title_asc: 'Title A–Z',
			victim_asc: 'Target A–Z',
			evidence_desc: 'Most sources'
		},
		emptyTitle: 'No incidents match',
		clearFilters: 'Clear filters',
		loadMore: 'Load more incidents',
		loadingMore: 'Loading…',
		endOfResults: 'End of the record',
		loadError: 'Unable to load more incidents.',
		retry: 'Try again'
	},
	campaigns: {
		metaTitle: 'Campaigns',
		metaDescription: 'Coordinated operations that group documented cyber incidents in Venezuela, with aliases, dates and the incidents public sources link to them.',
		title: 'Campaigns',
		lede: 'Named operations that group several incidents. An incident is linked only when a source ties it to the campaign.',
		count: (n) => (n === 1 ? '1 campaign' : `${n} campaigns`),
		kicker: 'Campaign',
		back: 'All campaigns',
		dateRange: 'Period',
		statCampaigns: 'campaigns',
		statIncidents: 'linked incidents',
		empty: 'No campaigns are recorded.',
		detailDescription: (name, incidents) =>
			`${name} groups ${incidents === 1 ? '1 documented incident' : `${incidents} documented incidents`} in RegistroCiberVE.`
	},
	entity: {
		actorsMetaTitle: 'Threat actors',
		actorsMetaDescription:
			'Browse actors linked to cybersecurity incidents in Venezuela and the records where they appear.',
		victimsMetaTitle: 'Affected targets',
		victimsMetaDescription:
			'Browse affected organizations and services and their linked incident records.',
		actorsCount: (n) => `${formatNumber(n, 'en')} ${n === 1 ? 'actor' : 'actors'}`,
		victimsCount: (n) => `${formatNumber(n, 'en')} ${n === 1 ? 'target' : 'targets'}`,
		searchActors: 'Search by name, alias, family, or vector',
		searchVictims: 'Search by name, domain, or sector',
		actorTypeFacet: 'Actor type',
		sectorFacet: 'Sector',
		sortMost: 'Most incidents',
		sortLatest: 'Latest activity',
		sortName: 'Name A–Z',
		statsRecords: 'Records',
		statsActorTypes: 'Actor types',
		statsSectors: 'Sectors',
		statsIncidentRelationships: 'Incident relationships',
		chartActorTypes: 'Actor type distribution',
		chartTopActors: 'Most active actors',
		chartSectors: 'Sector distribution',
		chartTopTargets: 'Most affected targets',
		incidents: (n) => `${formatNumber(n, 'en')} ${n === 1 ? 'incident' : 'incidents'}`,
		untyped: 'Untyped',
		noSector: 'No sector',
		emptyActors: 'No actors match',
		emptyVictims: 'No targets match'
	},
	about: {
		metaTitle: 'Registry methodology',
		metaDescription:
			'Read the criteria used to define, classify, and document incidents, actors, targets, impacts, and sources.',
		heading: 'Classification criteria for the registry',
		lede:
			'The central criterion is to keep verifiable facts, inferences, and third-party claims separate.',
		updatedLabel: 'Updated',
		updatedDate: 'December 23, 2026',
		tocTitle: 'Contents',
		summaryTitle: 'Summary',
		summaryParagraphs: [
			'RegistroCiberVE uses the term cybersecurity incident for occurrences that compromise or threaten the confidentiality, integrity, or availability of systems or data, or that violate security policies. This definition follows National Institute of Standards and Technology (NIST) terminology and lets the registry document facts without presuming intent or authorship (National Institute of Standards and Technology, n.d.-a, n.d.-b).',
			'RegistroCiberVE has a documentary function. It is outside the role of a Computer Security Incident Response Team (CSIRT), national authority, or official reporting channel. It collects public sources, separates facts from inferences, and preserves the confidence level attached to each data point.'
		],
		sections: [
			{
				id: 'registry',
				title: 'What RegistroCiberVE is',
				paragraphs: [
					'RegistroCiberVE is a public, bilingual registry of cybersecurity incidents affecting organizations, services, platforms, systems, data, and people linked to Venezuela. It brings dispersed information into a searchable structure with sources, dates, victims, actors, impacts, and confidence levels.',
					'The project prioritizes traceability and correction. Each record should be reviewable, citable, and correctable when stronger evidence appears.'
				]
			},
			{
				id: 'unit',
				title: 'Record unit',
				paragraphs: [
					'The primary unit is the incident. A cyberattack is recorded when the evidence supports a hostile action. Leaks, exposures, account compromises, service interruptions, and data publications are also recorded when they affect systems, data, people, or organizations linked to Venezuela.',
					'Using incident avoids asserting intent, technical success, or authorship when public evidence does not support it. Attribution is stored separately in the incident-actor relationship. That relationship keeps the actor role, confidence level, attribution basis, and claim source when one exists.'
				]
			},
			{
				id: 'inclusion',
				title: 'Inclusion in the main registry',
				paragraphs: [
					'The main list and its statistics include only records with an editorial inclusion decision. This decision does not confirm every claim, method, or actor identity: confidence in each fact remains separate.',
					'Claims pending verification and excluded or contextual records are available in a separate section, without contributing to main-registry totals. They preserve their sources and the reason for the decision. A domain reference, maintenance notice, or isolated web error is not sufficient to establish a security incident. A debunked claim is not simply labeled pending.',
					'New records await review. If sufficient evidence emerges, they can enter the main list without losing their identity or sources.'
				]
			},
			{
				id: 'taxonomy',
				title: 'Incident type and evidence level',
				paragraphs: [
					'Each incident has one of eight public types: data leak or sale, service disruption, ransomware or extortion, defacement or tampering, account takeover, intrusion or unauthorised access, fraud or impersonation, and undetermined. The type describes what the actor claimed or the sources reported as the objective or effect, even when it is unverified. The list is the registry\'s own. Like that of the European Repository of Cyber Incidents (EuRepoC), it is short and fixed, and uncertainty is recorded separately (European Repository of Cyber Incidents, 2023).',
					'Behind the public type, the registry keeps a detailed classification using the official class/type pairs of the Reference Security Incident Taxonomy (RSIT) from the European Union Agency for Cybersecurity (ENISA) and the Task Force Computer Security Incident Response Teams (TF-CSIRT) community, with Spanish terminology from Spain\'s national incident notification guide. The database rejects subcategories outside that list (European Union Agency for Cybersecurity, n.d.; Consejo Nacional de Ciberseguridad, 2020).',
					'The evidence level is separate from type and attribution. A · Confirmed: the victim or an authority acknowledged the incident. B · Corroborated: a source independent of the actor observed or verified the effect. C · Unverified: only the actor\'s claim or reports repeating it exist. D · Disputed: the victim, an authority, or an independent analysis contradicts the claim. Each level is justified with a short reason.',
					'This scale is the registry\'s own. It adapts the certainty levels of the CyberPeace Institute (confirmed, probable, and possible) with three differences. Here, a verbatim quote from the victim in a media outlet is enough to confirm; there, the case would be probable. Here, claims without proof are published as unverified; that database leaves them out. And the disputed level does not exist there. A level C case is therefore a documented claim, not a proven attack (CyberPeace Institute, n.d.).',
					'Each source is marked by origin: victim or authority, independent verification, relay of the claim, the actor\'s own post, or context. A media outlet or tracker that only repeats a claim does not corroborate it. The registry no longer publishes the entry vector of each incident: it followed the list in NIST SP 800-61 Revision 2, withdrawn in 2025, and Revision 3 has no such list (Nelson et al., 2025).'
				]
			},
			{
				id: 'techniques',
				title: 'Assets, techniques, and campaigns',
				paragraphs: [
					'Each incident records the affected asset as described by the sources or by the registry’s own summary, and states which one it rests on: website, database, internal system, email, social media account, user device, network infrastructure, industrial control system, cloud service, documents, or people. One is primary. When it is not stated, the asset is unknown. The categories follow the VERIS asset criteria (VERIS Community, 2025).',
					'The method is described with MITRE ATT&CK Enterprise techniques, version 20.1, only when a source states it in words that match the technique. It is never inferred from the incident type or the actor\'s reputation. Each technique cites its source and the verbatim passage that supports it, and its confidence depends on that source\'s origin. Most public cases do not document the method, so the absence of a technique does not mean none was used (MITRE Corporation, 2026).',
					'A campaign groups incidents from a named, coordinated operation, such as a hashtag operation or a campaign named by a source. An incident is linked only when one of its own sources places it within that campaign. When a source reports a second effect of the same incident, it is added as a secondary effect with another official RSIT pair.'
				]
			},
			{
				id: 'impact',
				title: 'Impact',
				paragraphs: [
					'Impact is recorded by dimension. The schema distinguishes confidentiality, integrity, availability, data, people, systems, money, and service availability. It also keeps counts, exposed data types, file types, affected systems, Common Vulnerabilities and Exposures (CVE) identifiers, and an impact description when the source supports one. Harm can be physical or digital, economic, psychological, reputational, or social (Agrafiotis et al., 2018). The registry does not measure all of it: it records the effects found in public sources.',
					'The amount of exposed data is stored with who gives it: the affected party or an authority confirms it, a third party that had the data counts it, or someone claims it. The three are never added together. This division is the registry\'s own: no standard was found for adding up data that are only claimed. Each figure carries the quote that supports it, taken from a source or, in a few cases, from the registry\'s own summary. A claim that the affected party denies still counts as claimed; disputed incidents stay out of the totals.',
					'Each incident counts with its largest amount, and the total is of records, not unique people, as in the reports of Privacy Rights Clearinghouse. Some claims count people or accounts, and are added as records; files and gigabytes are not added. Several claims may repeat the same data: the total is therefore also given counting only once those that describe the same database or population, and without the largest claim. The typical value is the median, because a few huge claims move any average (Edwards et al., 2016; Privacy Rights Clearinghouse, 2026).',
					'An exposure is confirmed only when the affected party or an authority acknowledges that an outsider obtained or saw the data. This is stricter than VERIS, where some indication of that access is enough, whoever it comes from (VERIS Community, 2025).',
					'The registry does not publish a composite severity level. The Cybersecurity and Infrastructure Security Agency (CISA) National Cyber Incident Scoring System (NCISS) requires information internal to the victim, such as functional impact, information impact, or recoverability, that public sources rarely provide. Only observable impact is shown: the affected scope and whether a critical service was affected (Cybersecurity and Infrastructure Security Agency, n.d.).'
				]
			},
			{
				id: 'subjects',
				title: 'Victims and actors',
				paragraphs: [
					'The victim is classified by sector, kind, criticality, public service status, and role in the incident. Sectors use the registry\'s own list, designed for a registry with many public institutions: government, defense and security, finance, telecommunications, media, energy, health, education, commerce and industry, transport, technology, civil society, and individuals. This makes it possible to distinguish a directly affected organization, a data subject group, a platform used as infrastructure, or users affected indirectly.',
					'The actor is treated as a documented hypothesis. Its role distinguishes the alleged perpetrator from a facilitator, such as a broker or someone republishing a leak. The attribution basis records who names the actor: the actor itself, the victim, an authority, researchers, the media, or disputed sources, categories close to those of EuRepoC (European Repository of Cyber Incidents, 2023). Confidence is low, medium, or high, and an actor\'s own claim is always low confidence. When no source identifies an actor, the incident is shown as unattributed, without a generic actor.'
				]
			},
			{
				id: 'evidence',
				title: 'Evidence and traceability',
				paragraphs: [
					'Each source keeps its category, purpose, confidence level, and supported claims. A source may be primary, corroborating, contextual, attribution-related, impact-related, timeline-related, or contradictory. This prevents contextual material from being treated as primary proof and allows uncertainty, relevance, and conflicting evidence to be recorded.',
					'Reports are received, reviewed, and classified following the idea of triage of the Forum of Incident Response and Security Teams (FIRST). The registry does not provide the other services of a response team (Forum of Incident Response and Security Teams, n.d.).'
				]
			},
			{
				id: 'corrections',
				title: 'Corrections and reports',
				paragraphs: [
					'If someone finds an error about an incident, a victim, or an attacker, they can use the Report issue form on the corresponding record page. The form lets them explain what should be reviewed and add a source supporting the correction.',
					'Reports are reviewed before the database is changed. This keeps the change traceable and avoids replacing one data point with an unsupported claim.'
				]
			}
		],
		methodologyTitle: 'Application to the data model',
		methodologyLede:
			'The schema complements the incident with separate tables for classifications, assets, techniques, campaigns, impacts, sources, verification, victims, and actors. This separation lets one dimension be corrected without changing the others.',
		methodologyColumns: {
			dimension: 'Dimension',
			criterion: 'Applied criterion',
			references: 'References'
		},
		methodologyRows: [
			{
				dimension: 'Identification',
				criterion:
					'Title and description identify what happened. Type, RSIT classification, evidence level, impact, and attribution are documented as separate dimensions so observable facts are not mixed with analytical assessment.',
				references: 'NIST glossary'
			},
			{
				dimension: 'Dates and chronology',
				criterion:
					'Public report date, actor claim date, primary chronology date, and ordered events separate discovery, compromise, exfiltration, publication, claim, disclosure, remediation, and updates.',
				references: 'VERIS 1.4'
			},
			{
				dimension: 'Classification',
				criterion:
					'One of eight public types plus an official RSIT class/type pair, with taxonomy, version, source, and rationale. The database only accepts official pairs and one primary classification per incident; secondary effects are stored as additional pairs.',
				references: 'ENISA/TF-CSIRT RSIT; Spanish national notification guide; EuRepoC'
			},
			{
				dimension: 'Asset and technique',
				criterion:
					'Affected assets, one primary, and MITRE ATT&CK techniques with tactic, source, verbatim quote, and confidence based on the source\'s origin.',
				references: 'MITRE ATT&CK v20.1; VERIS 1.4'
			},
			{
				dimension: 'Campaign',
				criterion:
					'Named, coordinated operations. Each link to an incident cites the source that supports it.',
				references: 'STIX 2.1'
			},
			{
				dimension: 'Evidence level',
				criterion:
					'Confirmed, corroborated, unverified, or disputed, with a short reason. Each source records its origin: victim or authority, independent verification, relay of the claim, the actor\'s own post, or context.',
				references: 'Own scale, adapted from CyberPeace Institute'
			},
			{
				dimension: 'Impact',
				criterion:
					'Impact dimensions, exposed data, affected systems, CVE identifiers, affected scope, and critical service impact are recorded as separate fields. No composite severity level is published.',
				references: 'VERIS 1.4; Agrafiotis et al.; Privacy Rights Clearinghouse'
			},
			{
				dimension: 'Victim',
				criterion:
					'Sector, victim kind, criticality, public service status, and role are stored separately to distinguish the affected subject, infrastructure, and data subject group. Sectors have equivalents in STIX 2.1 and the NIS2 Directive.',
				references: 'STIX 2.1; NIS2 Directive'
			},
			{
				dimension: 'Actor',
				criterion:
					'Actor type, form (group, individual, brand or umbrella), motivation, role, attribution basis, confidence, and claim source are stored as distinct fields. Type and motivation have equivalents in STIX 2.1.',
				references: 'STIX 2.1; EuRepoC'
			},
			{
				dimension: 'Evidence',
				criterion:
					'Each source keeps purpose, category, confidence level, and the claims it supports.',
				references: 'FIRST CSIRT Services Framework'
			},
			{
				dimension: 'Verification',
				criterion:
					'Verification notes record whether an official statement exists, the strongest source, missing evidence, conflicting evidence, and analyst notes.',
				references: 'FIRST CSIRT Services Framework'
			}
		],
		categoryGuideTitle: 'Incident types',
		categoryGuideLede:
			'These types are the public filter. They classify what was claimed or reported as the objective or effect, even when unverified; certainty is expressed by the evidence level.',
		categoryGuideRows: [
			{
				category: 'Data leak or sale',
				meaning:
					'Data stolen, published, offered for sale, or exposed, including credentials and databases offered on forums.'
			},
			{
				category: 'Service disruption',
				meaning:
					'A service, website, network, or platform was, or is claimed to have been, made unavailable or degraded: denial of service, outages, takedowns, or sabotage.'
			},
			{
				category: 'Ransomware or extortion',
				meaning:
					'Ransomware encryption or extortion by a ransomware brand, including a victim listing on a leak site.'
			},
			{
				category: 'Defacement or tampering',
				meaning: 'Public content altered without authorization, such as a website defacement or injected messages.'
			},
			{
				category: 'Account takeover',
				meaning: 'Social media, email, messaging, or other service accounts taken over by third parties.'
			},
			{
				category: 'Intrusion or unauthorised access',
				meaning:
					'Unauthorized access to systems, panels, repositories, or networks, malware infection, or sale of access, where publishing data is not the main effect.'
			},
			{
				category: 'Fraud or impersonation',
				meaning: 'Phishing, brand or domain impersonation, fraudulent transactions, or misuse of resources.'
			},
			{
				category: 'Undetermined',
				meaning:
					'The sources do not say what happened, for example a generic "cyberattack" with no effect described or a target list with no claimed effect.'
			}
		],
		evidenceGuideTitle: 'Evidence levels',
		evidenceGuideLede:
			'The evidence level shows how strong the public evidence is that the incident happened. It does not say who did it: attribution is recorded separately. The letters A–D are the registry\'s own and are not the Admiralty code\'s source-reliability letters; they approximate its information-credibility scale, 1 to 6, instead.',
		evidenceGuideRows: [
			{
				level: 'A · Confirmed',
				meaning:
					'The victim, its spokesperson, or a competent authority acknowledged the incident or its effects, directly or in a verbatim quote.'
			},
			{
				level: 'B · Corroborated',
				meaning:
					'No official acknowledgement, but a source independent of the actor observed or verified the effect: archived captures, measurements, journalists, or researchers who checked the data.'
			},
			{
				level: 'C · Unverified',
				meaning:
					'Only the actor\'s claim exists, or reports that repeat it without verifying it, such as leak-site trackers or articles citing the claim.'
			},
			{
				level: 'D · Disputed',
				meaning:
					'The victim or an authority denied it, or an independent analysis found recycled or fabricated data or a false claim.'
			}
		],
		limitationsTitle: 'Scope and limits',
		limitations: [
			'The registry uses public sources. When evidence is insufficient, the field remains unknown or low confidence.',
			'The evidence level describes the public sources available, not the technical truth of the incident. An official acknowledgement confirms that the victim or authority admits the event, not its cause or attribution.',
			'ATT&CK techniques are recorded only when a source describes the method. Their absence does not mean none was used.',
			'Type, evidence level, source origin, attribution, assets, techniques, campaigns, secondary effects, and amounts of data were assigned or reviewed with artificial intelligence models, which also decided the doubtful cases. The quotes behind assets, techniques, secondary effects, and amounts are checked automatically against the stored text. Reliability between human coders has not been measured.',
			'Attribution remains separate from the incident. An actor claim, a victim statement, and a technical assessment carry different evidentiary weight.'
		],
		exportsTitle: 'Open data and exports',
		exportsLede:
			'The public registry is available in machine-readable formats with explicit crosswalks to ENISA RSIT, MITRE ATT&CK v20.1, STIX 2.1, VERIS 1.4, NIS2, and Admiralty credibility.',
		exportsItems: [
			{
				label: 'STIX 2.1 bundle',
				format: 'application/stix+json',
				href: '/api/stix?download=1',
				description:
					'Incident, identity, threat-actor, attack-pattern, campaign SDOs and traceable relationships (also available per incident via /api/stix?incident=<id>).'
			},
			{
				label: 'Full dataset (JSON)',
				format: 'application/json',
				href: '/api/dataset?format=json&download=1',
				description:
					'Public incidents with sources, affected assets, ATT&CK techniques, campaigns, and external-standard crosswalks.'
			},
			{
				label: 'Flat incident table (CSV)',
				format: 'text/csv',
				href: '/api/dataset?format=csv&download=1',
				description:
					'One row per public incident (RFC 4180, UTF-8) with multi-value columns encoded as JSON arrays, designed for R, Python, and programmatic analysis. When importing into a spreadsheet application, import all columns as plain text (some canonical IDs start with "-").'
			}
		],
		exportsNote:
			'Exports include only incidents included in the public registry and preserve text in its source language (Spanish).',
		exportsLicense: 'You may reuse the data, including commercially, if you credit RegistroCiberVE. Licence:',
		exportsLicenseLink: 'Creative Commons Attribution 4.0 (CC BY 4.0)',
		exportsLicenseScope:
			'The licence does not cover quoted passages or linked documents, which belong to their owners, or MITRE ATT&CK content:',
		referencesTitle: 'References',
		retrievedPrefix: 'Retrieved December 23, 2026',
		retrievedFrom: 'from',
		authorTitle: 'Authorship',
		authorCredit: 'Prepared by',
		authorName: 'Kevin Bravo',
		authorBio:
			'Lead engineer at Standard, with more than 5 years of experience, and student in the Master in Public Management at Instituto de Estudios Superiores de Administración (IESA).',
		authorImageAlt: 'Photo of Kevin Bravo',
		authorWebsiteUrl: 'https://kevinbravo.com'
	},
	footer: {
		tagline: 'Cybersecurity incidents in Venezuela',
		disclaimer: 'Compiled from public sources. Every record cites its evidence.',
		rights: 'Every record cites its sources.',
		appearance: 'Appearance',
		language: 'Language',
		light: 'Light',
		dark: 'Dark',
		madeBy: 'Made by'
	},
	error: {
		notFoundLabel: 'Not found',
		notFoundTitle: 'This page isn’t in the registry',
		notFoundBody:
			'The address you’re looking for doesn’t exist or has moved.',
		genericTitle: 'Something broke on our side',
		genericBody:
			'Please try again in a moment.',
		requestedPath: 'Requested path',
		home: 'Back to home',
		search: 'Search the registry',
		directory: 'Browse the directory',
		retry: 'Try again',
		detailLabel: 'Technical detail'
	}
};

const DICTS: Record<Lang, Dict> = { es, en };

export function copy(lang: Lang): Dict {
	return DICTS[lang];
}

const NUMBER_FORMATTERS: Record<Lang, Intl.NumberFormat> = {
	es: new Intl.NumberFormat('es-VE'),
	en: new Intl.NumberFormat('en-US')
};

export function formatNumber(value: number, lang: Lang) {
	return NUMBER_FORMATTERS[lang].format(value);
}

// --- Enum label maps -------------------------------------------------------

const SECTOR_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		government: 'Gobierno y administración pública',
		defense_security: 'Defensa y seguridad',
		finance: 'Banca y finanzas',
		telecommunications: 'Telecomunicaciones',
		media: 'Medios de comunicación',
		energy_utilities: 'Energía y servicios básicos',
		health: 'Salud',
		education: 'Educación e investigación',
		commerce_industry: 'Comercio e industria',
		transport: 'Transporte y logística',
		technology: 'Tecnología',
		civil_society: 'Sociedad civil y política',
		individuals: 'Personas',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		government: 'Government and public administration',
		defense_security: 'Defense and security',
		finance: 'Banking and finance',
		telecommunications: 'Telecommunications',
		media: 'Media',
		energy_utilities: 'Energy and utilities',
		health: 'Health',
		education: 'Education and research',
		commerce_industry: 'Commerce and industry',
		transport: 'Transport and logistics',
		technology: 'Technology',
		civil_society: 'Civil society and politics',
		individuals: 'Individuals',
		other: 'Other',
		unknown: 'Unknown'
	}
};

/** Public incident types (incidents.incident_type). */
const TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		data_leak: 'Filtración o venta de datos',
		service_disruption: 'Interrupción de servicio',
		ransomware: 'Ransomware o extorsión',
		defacement: 'Desfiguración o alteración',
		account_takeover: 'Toma de cuentas',
		intrusion: 'Intrusión o acceso no autorizado',
		fraud: 'Fraude o suplantación',
		undetermined: 'Sin determinar',
		unknown: 'Desconocido'
	},
	en: {
		data_leak: 'Data leak or sale',
		service_disruption: 'Service disruption',
		ransomware: 'Ransomware or extortion',
		defacement: 'Defacement or tampering',
		account_takeover: 'Account takeover',
		intrusion: 'Intrusion or unauthorised access',
		fraud: 'Fraud or impersonation',
		undetermined: 'Undetermined',
		unknown: 'Unknown'
	}
};

/** Official ENISA RSIT types, with the Spanish national guide's wording. */
const RSIT_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		spam: 'Spam',
		harmful_speech: 'Discurso de odio',
		violence: 'Contenido violento o sexual inadecuado',
		infected_system: 'Sistema infectado',
		c2_server: 'Servidor de mando y control',
		malware_distribution: 'Distribución de malware',
		malware_configuration: 'Configuración de malware',
		scanner: 'Escaneo de redes',
		sniffing: 'Análisis de paquetes',
		social_engineering: 'Ingeniería social',
		exploit: 'Explotación de vulnerabilidades conocidas',
		brute_force: 'Intento de acceso con vulneración de credenciales',
		ids_alert: 'Ataque desconocido',
		privileged_account_compromise: 'Compromiso de cuenta con privilegios',
		unprivileged_account_compromise: 'Compromiso de cuenta sin privilegios',
		application_compromise: 'Compromiso de aplicaciones',
		system_compromise: 'Compromiso de sistema',
		burglary: 'Robo',
		dos: 'Denegación de servicio (DoS)',
		ddos: 'Denegación de servicio distribuida (DDoS)',
		misconfiguration: 'Mala configuración',
		sabotage: 'Sabotaje',
		outage: 'Interrupción',
		unauthorised_information_access: 'Acceso no autorizado a información',
		unauthorised_information_modification: 'Modificación no autorizada de información',
		data_loss: 'Pérdida de datos',
		data_leak: 'Fuga de información',
		unauthorised_use_of_resources: 'Uso no autorizado de recursos',
		copyright: 'Derechos de autor',
		masquerade: 'Suplantación',
		phishing: 'Phishing',
		weak_crypto: 'Criptografía débil',
		ddos_amplifier: 'Amplificador DDoS',
		potentially_unwanted_accessible: 'Servicio con acceso potencial no deseado',
		information_disclosure: 'Revelación de información',
		vulnerable_system: 'Sistema vulnerable',
		other: 'Otros',
		undetermined: 'Sin determinar',
		unknown: 'Desconocido'
	},
	en: {
		spam: 'Spam',
		harmful_speech: 'Harmful speech',
		violence: 'Violence',
		infected_system: 'Infected system',
		c2_server: 'Command and control server',
		malware_distribution: 'Malware distribution',
		malware_configuration: 'Malware configuration',
		scanner: 'Scanning',
		sniffing: 'Sniffing',
		social_engineering: 'Social engineering',
		exploit: 'Exploitation of known vulnerabilities',
		brute_force: 'Login attempts',
		ids_alert: 'New attack signature',
		privileged_account_compromise: 'Privileged account compromise',
		unprivileged_account_compromise: 'Unprivileged account compromise',
		application_compromise: 'Application compromise',
		system_compromise: 'System compromise',
		burglary: 'Burglary',
		dos: 'Denial of service (DoS)',
		ddos: 'Distributed denial of service (DDoS)',
		misconfiguration: 'Misconfiguration',
		sabotage: 'Sabotage',
		outage: 'Outage',
		unauthorised_information_access: 'Unauthorised access to information',
		unauthorised_information_modification: 'Unauthorised modification of information',
		data_loss: 'Data loss',
		data_leak: 'Leak of confidential information',
		unauthorised_use_of_resources: 'Unauthorised use of resources',
		copyright: 'Copyright',
		masquerade: 'Masquerade',
		phishing: 'Phishing',
		weak_crypto: 'Weak cryptography',
		ddos_amplifier: 'DDoS amplifier',
		potentially_unwanted_accessible: 'Potentially unwanted accessible service',
		information_disclosure: 'Information disclosure',
		vulnerable_system: 'Vulnerable system',
		other: 'Uncategorised',
		undetermined: 'Undetermined',
		unknown: 'Unknown'
	}
};

const EVIDENCE_LEVEL_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		confirmed: 'Confirmado',
		corroborated: 'Corroborado',
		claimed: 'No verificado',
		disputed: 'Disputado',
		unknown: 'Desconocido'
	},
	en: {
		confirmed: 'Confirmed',
		corroborated: 'Corroborated',
		claimed: 'Unverified',
		disputed: 'Disputed',
		unknown: 'Unknown'
	}
};

const EVIDENCE_LEVEL_DESCRIPTIONS: Record<Lang, Record<string, string>> = {
	es: {
		confirmed: 'La víctima o una autoridad reconoció el incidente.',
		corroborated: 'Una fuente independiente del actor observó o verificó el efecto.',
		claimed: 'Sólo consta la afirmación del actor o reportes que la repiten.',
		disputed: 'La víctima, una autoridad o un análisis independiente contradice la afirmación.'
	},
	en: {
		confirmed: 'The victim or an authority acknowledged the incident.',
		corroborated: 'A source independent of the actor observed or verified the effect.',
		claimed: "Only the actor's claim or reports repeating it exist.",
		disputed: 'The victim, an authority, or an independent analysis contradicts the claim.'
	}
};

const EVIDENCE_ORIGIN_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		victim_or_authority: 'Víctima o autoridad',
		independent: 'Verificación independiente',
		relay: 'Repite el reclamo',
		actor: 'Publicación del actor',
		context: 'Contexto',
		unknown: 'Sin clasificar'
	},
	en: {
		victim_or_authority: 'Victim or authority',
		independent: 'Independent verification',
		relay: 'Relays the claim',
		actor: "Actor's own post",
		context: 'Context',
		unknown: 'Unclassified'
	}
};

const ACTOR_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		criminal: 'Criminal',
		hacktivist: 'Hacktivista',
		state_linked: 'Vinculado al Estado',
		cybercriminal: 'Cibercriminal',
		ransomware_group: 'Grupo de secuestro de datos',
		state_actor: 'Actor estatal',
		insider: 'Interno',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		criminal: 'Criminal',
		hacktivist: 'Hacktivist',
		state_linked: 'State-linked',
		cybercriminal: 'Cybercriminal',
		ransomware_group: 'Ransomware group',
		state_actor: 'State actor',
		insider: 'Insider',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const ACTOR_FORM_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		group: 'Grupo',
		individual: 'Individuo o alias',
		brand: 'Marca o movimiento',
		unknown: 'Desconocida'
	},
	en: {
		group: 'Group',
		individual: 'Individual or alias',
		brand: 'Brand or umbrella',
		unknown: 'Unknown'
	}
};

const MOTIVATION_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		financial: 'Financiera',
		political: 'Política o ideológica',
		espionage: 'Espionaje',
		notoriety: 'Notoriedad',
		unknown: 'Desconocida'
	},
	en: {
		financial: 'Financial',
		political: 'Political or ideological',
		espionage: 'Espionage',
		notoriety: 'Notoriety',
		unknown: 'Unknown'
	}
};

const INCIDENT_VECTOR_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		attrition: 'Atrición',
		web: 'Web',
		email_phishing: 'Correo / phishing',
		external_removable_media: 'Medio removible',
		impersonation_spoofing: 'Suplantación',
		improper_usage: 'Uso indebido',
		loss_theft_equipment: 'Pérdida o robo de equipo',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		attrition: 'Attrition',
		web: 'Web',
		email_phishing: 'Email / phishing',
		external_removable_media: 'Removable media',
		impersonation_spoofing: 'Impersonation / spoofing',
		improper_usage: 'Improper usage',
		loss_theft_equipment: 'Loss or theft of equipment',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const ATTRIBUTION_BASIS_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		actor_claim: 'Reivindicación del actor',
		victim_statement: 'Declaración de la víctima',
		authority_statement: 'Declaración de una autoridad',
		researcher_assessment: 'Evaluación de investigadores',
		media_report: 'Reporte de prensa',
		contested: 'Atribución disputada',
		unknown: 'Desconocida'
	},
	en: {
		actor_claim: 'Actor claim',
		victim_statement: 'Victim statement',
		authority_statement: 'Authority statement',
		researcher_assessment: 'Researcher assessment',
		media_report: 'Media report',
		contested: 'Contested attribution',
		unknown: 'Unknown'
	}
};

const SEVERITY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		baseline_negligible: 'Base insignificante',
		baseline_minor: 'Base menor',
		low: 'Baja',
		medium: 'Media',
		high: 'Alta',
		severe: 'Severa',
		emergency: 'Emergencia',
		unknown: 'Desconocida'
	},
	en: {
		baseline_negligible: 'Baseline negligible',
		baseline_minor: 'Baseline minor',
		low: 'Low',
		medium: 'Medium',
		high: 'High',
		severe: 'Severe',
		emergency: 'Emergency',
		unknown: 'Unknown'
	}
};

const VICTIM_KIND_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		organization: 'Organización',
		person: 'Persona',
		system: 'Sistema',
		service: 'Servicio',
		dataset: 'Conjunto de datos',
		platform: 'Plataforma',
		unknown: 'Desconocido'
	},
	en: {
		organization: 'Organization',
		person: 'Person',
		system: 'System',
		service: 'Service',
		dataset: 'Dataset',
		platform: 'Platform',
		unknown: 'Unknown'
	}
};

const CRITICALITY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		ordinary: 'Ordinaria',
		important: 'Importante',
		essential: 'Esencial',
		critical: 'Crítica',
		unknown: 'Desconocida'
	},
	en: {
		ordinary: 'Ordinary',
		important: 'Important',
		essential: 'Essential',
		critical: 'Critical',
		unknown: 'Unknown'
	}
};

const ORG_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		government: 'Gobierno',
		non_profit: 'Sin fines de lucro',
		private: 'Privada',
		public: 'Pública',
		state_owned: 'Estatal',
		unknown: 'Desconocido'
	},
	en: {
		government: 'Government',
		non_profit: 'Non-profit',
		private: 'Private',
		public: 'Public',
		state_owned: 'State-owned',
		unknown: 'Unknown'
	}
};

const TECHNICAL_DESCRIPTOR_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		'names': 'Nombres',
		'venezuelan identity numbers': 'Números de cédula venezolana',
		'orders and transaction data': 'Datos de órdenes y transacciones',
		'merchant operational data': 'Datos operativos de comercios',
		'biometric data': 'Datos biométricos',
		'user accounts': 'Cuentas de usuario',
		'user-information table': 'Tabla con información de usuarios',
		'authentication-provider user ids': 'Identificadores de usuario del proveedor de autenticación',
		'personal data claimed': 'Datos personales, según el reclamo',
		'financial information claimed': 'Información financiera, según el reclamo',
		'financial statements claimed': 'Estados financieros, según el reclamo',
		'source code claimed but not publicly recovered': 'Código fuente reclamado, no recuperado públicamente',
		'apparent compensation, payroll and account-related data': 'Datos aparentes de remuneración, nómina y cuentas',
		'apparent military personnel and assignment data': 'Datos aparentes de personal militar y sus asignaciones',
		'apparent personal identifiers': 'Identificadores personales aparentes',
		'web application': 'Aplicación web',
		'web api': 'API web',
		'web platform': 'Plataforma web',
		'editorial cms': 'Gestor de contenido editorial',
		'reader groups': 'Grupos de lectores',
		'embedded wallets': 'Monederos integrados',
		'electricity distribution service': 'Servicio de distribución eléctrica',
		'power substations': 'Subestaciones eléctricas',
		'69 kv transmission lines': 'Líneas de transmisión de 69 kV',
		'authentication service': 'Servicio de autenticación',
		'bgp routing for eight prefixes': 'Enrutamiento BGP de ocho prefijos',
		'internet, television and telephone services claimed': 'Servicios de internet, televisión y telefonía, según el reclamo',
		'uisp network-management panel claimed': 'Panel de gestión de red UISP, según el reclamo',
		'directv.com.ve, reported target with target-specific effect unknown': 'directv.com.ve, objetivo reportado sin efecto específico conocido',
		'apparent gitlab instance controlador.mincyt.gob.ve': 'Instancia aparente de GitLab en controlador.mincyt.gob.ve',
		'apparent venezuelan military personnel portal associated with aviacion.mil.ve': 'Portal aparente de personal militar venezolano asociado a aviacion.mil.ve',
		unknown: 'Desconocido',
		credentials: 'Credenciales',
		'personal data': 'Datos personales',
		'sensitive personal data': 'Datos personales sensibles',
		'financial data': 'Datos financieros',
		'payment card data': 'Datos de tarjetas de pago',
		'email addresses': 'Direcciones de correo electrónico',
		'phone numbers': 'Números de teléfono',
		usernames: 'Nombres de usuario',
		passwords: 'Contraseñas',
		'account takeover': 'Secuestro de cuenta',
		'bank fraud': 'Fraude bancario',
		'cloud-hosted payload': 'Carga maliciosa alojada en la nube',
		'credential sale': 'Venta de credenciales',
		'credential theft': 'Robo de credenciales',
		'data extortion': 'Extorsión de datos',
		'database backup sale': 'Venta de respaldo de base de datos',
		'data leak': 'Filtración de datos',
		'data leak claim': 'Reclamo de filtración de datos',
		'data theft': 'Robo de datos',
		'database sale': 'Venta de base de datos',
		'dns blocking': 'Bloqueo de DNS',
		'dns manipulation': 'Manipulación de DNS',
		'dns spoofing': 'Suplantación de DNS',
		'double extortion': 'Doble extorsión',
		'email compromise': 'Compromiso de correo',
		'email exfiltration': 'Exfiltración de correos',
		'encryption': 'Cifrado',
		'exposed applications': 'Aplicaciones expuestas',
		'exposed services': 'Servicios expuestos',
		'firewall access sale': 'Venta de acceso a cortafuegos',
		'fortigate/admin panels': 'Paneles administrativos o FortiGate',
		'hosting access sale': 'Venta de acceso a alojamiento web',
		'hacktivist messaging': 'Mensajería hacktivista',
		'hacktivist propaganda': 'Propaganda hacktivista',
		'hack-and-leak': 'Intrusión seguida de filtración',
		'http blocking': 'Bloqueo HTTP',
		'initial access broker': 'Intermediario de acceso inicial',
		'initial access brokerage': 'Intermediación de acceso inicial',
		'isp blocking': 'Bloqueo por proveedor de Internet',
		'leak site publication': 'Publicación en sitio de filtración',
		'local file inclusion': 'Inclusión de archivo local',
		'lockbit 3.0-derived': 'Derivado de LockBit 3.0',
		'document leak': 'Filtración documental',
		'malicious email': 'Correo malicioso',
		'malicious link': 'Enlace malicioso',
		'malware delivery': 'Entrega de programa malicioso',
		'payment card data sale': 'Venta de datos de tarjetas de pago',
		'pdf attachment': 'Adjunto PDF',
		'pii data sale': 'Venta de datos personales',
		'ransomware deployment': 'Despliegue de secuestro de datos',
		'service disruption': 'Interrupción de servicio',
		'social media takeover': 'Secuestro de redes sociales',
		'spear phishing': 'Suplantación dirigida',
		'sql injection': 'Inyección SQL',
		'stolen credentials': 'Credenciales robadas',
		'underground forum data sale': 'Venta de datos en foro clandestino',
		'underground forum sale': 'Venta en foro clandestino',
		'underground marketplace': 'Mercado clandestino',
		'valid credentials': 'Credenciales válidas',
		'vpn without mfa': 'Red privada virtual sin autenticación multifactor',
		'webmail access sale': 'Venta de acceso a correo web',
		ransomware: 'Secuestro de datos',
		malware: 'Programa malicioso',
		spyware: 'Programa espía',
		phishing: 'Suplantación',
		defacement: 'Desfiguración web',
		ddos: 'Denegación de servicio distribuida',
		rat: 'Troyano de acceso remoto'
	},
	en: {
		'names': 'Names',
		'venezuelan identity numbers': 'Venezuelan identity numbers',
		'orders and transaction data': 'Orders and transaction data',
		'merchant operational data': 'Merchant operational data',
		'biometric data': 'Biometric data',
		'user accounts': 'User accounts',
		'user-information table': 'User-information table',
		'authentication-provider user ids': 'Authentication-provider user IDs',
		'personal data claimed': 'Personal data claimed',
		'financial information claimed': 'Financial information claimed',
		'financial statements claimed': 'Financial statements claimed',
		'source code claimed but not publicly recovered': 'Source code claimed but not publicly recovered',
		'apparent compensation, payroll and account-related data': 'Apparent compensation, payroll and account-related data',
		'apparent military personnel and assignment data': 'Apparent military personnel and assignment data',
		'apparent personal identifiers': 'Apparent personal identifiers',
		'web application': 'Web application',
		'web api': 'Web API',
		'web platform': 'Web platform',
		'editorial cms': 'Editorial CMS',
		'reader groups': 'Reader groups',
		'embedded wallets': 'Embedded wallets',
		'electricity distribution service': 'Electricity distribution service',
		'power substations': 'Power substations',
		'69 kv transmission lines': '69 kV transmission lines',
		'authentication service': 'Authentication service',
		'bgp routing for eight prefixes': 'BGP routing for eight prefixes',
		'internet, television and telephone services claimed': 'Internet, television and telephone services claimed',
		'uisp network-management panel claimed': 'UISP network-management panel claimed',
		'directv.com.ve, reported target with target-specific effect unknown': 'directv.com.ve, reported target with target-specific effect unknown',
		'apparent gitlab instance controlador.mincyt.gob.ve': 'Apparent GitLab instance controlador.mincyt.gob.ve',
		'apparent venezuelan military personnel portal associated with aviacion.mil.ve': 'Apparent Venezuelan military personnel portal associated with aviacion.mil.ve',
		unknown: 'Unknown',
		credentials: 'Credentials',
		'personal data': 'Personal data',
		'sensitive personal data': 'Sensitive personal data',
		'financial data': 'Financial data',
		'payment card data': 'Payment card data',
		'email addresses': 'Email addresses',
		'phone numbers': 'Phone numbers',
		usernames: 'Usernames',
		passwords: 'Passwords',
		'data extortion': 'Data extortion',
		'database backup sale': 'Database backup sale',
		'underground forum sale': 'Underground forum sale',
		ransomware: 'Ransomware',
		malware: 'Malware',
		phishing: 'Phishing',
		defacement: 'Defacement',
		ddos: 'DDoS',
		rat: 'RAT'
	}
};

const INCIDENT_CATEGORY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		abusive_content: 'Contenido abusivo',
		malicious_code: 'Código malicioso',
		information_gathering: 'Obtención de información',
		intrusion_attempts: 'Intento de intrusión',
		intrusions: 'Intrusión',
		availability: 'Disponibilidad',
		information_content_security: 'Compromiso de la información',
		fraud: 'Fraude',
		vulnerable: 'Vulnerabilidad',
		other: 'Otro',
		undetermined: 'Indeterminado',
		unknown: 'Desconocido'
	},
	en: {
		abusive_content: 'Abusive content',
		malicious_code: 'Malicious code',
		information_gathering: 'Information gathering',
		intrusion_attempts: 'Intrusion attempts',
		intrusions: 'Intrusions',
		availability: 'Availability',
		information_content_security: 'Information content security',
		fraud: 'Fraud',
		vulnerable: 'Vulnerable',
		other: 'Other',
		undetermined: 'Undetermined',
		unknown: 'Unknown'
	}
};

const CONFIDENCE_LABELS: Record<Lang, Record<string, string>> = {
	es: { low: 'Baja', medium: 'Media', high: 'Alta', unknown: 'Desconocida' },
	en: { low: 'Low', medium: 'Medium', high: 'High', unknown: 'Unknown' }
};

const INCIDENT_ROLE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		perpetrator: 'Autor señalado',
		facilitator: 'Facilitador',
		unknown: 'Desconocido'
	},
	en: {
		perpetrator: 'Alleged perpetrator',
		facilitator: 'Facilitator',
		unknown: 'Unknown'
	}
};

const FUNCTIONAL_IMPACT_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		none: 'Ninguno',
		minimal: 'Mínimo',
		degraded_non_critical: 'Degradación no crítica',
		degraded_critical: 'Degradación crítica',
		denial_non_critical: 'Denegación no crítica',
		denial_critical: 'Denegación crítica',
		unknown: 'Desconocido'
	},
	en: {
		none: 'None',
		minimal: 'Minimal',
		degraded_non_critical: 'Degraded (non-critical)',
		degraded_critical: 'Degraded (critical)',
		denial_non_critical: 'Denial (non-critical)',
		denial_critical: 'Denial (critical)',
		unknown: 'Unknown'
	}
};

const INFORMATION_IMPACT_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		none: 'Ninguno',
		suspected: 'Presunto',
		credentials: 'Credenciales',
		personal_data: 'Datos personales',
		sensitive_personal_data: 'Datos personales sensibles',
		proprietary_data: 'Datos propietarios',
		government_sensitive: 'Información sensible del Estado',
		integrity_loss: 'Pérdida de integridad',
		destructive_loss: 'Pérdida destructiva',
		unknown: 'Desconocido'
	},
	en: {
		none: 'None',
		suspected: 'Suspected',
		credentials: 'Credentials',
		personal_data: 'Personal data',
		sensitive_personal_data: 'Sensitive personal data',
		proprietary_data: 'Proprietary data',
		government_sensitive: 'Government-sensitive',
		integrity_loss: 'Integrity loss',
		destructive_loss: 'Destructive loss',
		unknown: 'Unknown'
	}
};

const RECOVERABILITY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		regular: 'Regular',
		supplemented: 'Con recursos adicionales',
		extended: 'Prolongada',
		not_recoverable: 'No recuperable',
		unknown: 'Desconocida'
	},
	en: {
		regular: 'Regular',
		supplemented: 'Supplemented',
		extended: 'Extended',
		not_recoverable: 'Not recoverable',
		unknown: 'Unknown'
	}
};

const AFFECTED_SCOPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		single_user: 'Un usuario',
		multiple_users: 'Varios usuarios',
		single_system: 'Un sistema',
		multiple_systems: 'Varios sistemas',
		organization: 'Toda la organización',
		sector: 'Sector',
		cross_sector: 'Varios sectores',
		national: 'Nacional',
		unknown: 'Desconocido'
	},
	en: {
		single_user: 'Single user',
		multiple_users: 'Multiple users',
		single_system: 'Single system',
		multiple_systems: 'Multiple systems',
		organization: 'Organization-wide',
		sector: 'Sector',
		cross_sector: 'Cross-sector',
		national: 'National',
		unknown: 'Unknown'
	}
};

const CRITICAL_SERVICE_IMPACT_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		none: 'Ninguno',
		potential: 'Potencial',
		degraded: 'Degradado',
		disrupted: 'Interrumpido',
		loss_of_control: 'Pérdida de control',
		unknown: 'Desconocido'
	},
	en: {
		none: 'None',
		potential: 'Potential',
		degraded: 'Degraded',
		disrupted: 'Disrupted',
		loss_of_control: 'Loss of control',
		unknown: 'Unknown'
	}
};

const PUBLIC_CONFIDENCE_IMPACT_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		none: 'Ninguno',
		limited: 'Limitado',
		moderate: 'Moderado',
		significant: 'Significativo',
		severe: 'Severo',
		unknown: 'Desconocido'
	},
	en: {
		none: 'None',
		limited: 'Limited',
		moderate: 'Moderate',
		significant: 'Significant',
		severe: 'Severe',
		unknown: 'Unknown'
	}
};

const EVENT_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		discovery: 'Descubrimiento',
		compromise: 'Compromiso',
		exfiltration: 'Exfiltración',
		publication: 'Publicación',
		claim: 'Reivindicación',
		disclosure: 'Divulgación',
		remediation: 'Remediación',
		update: 'Actualización',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		discovery: 'Discovery',
		compromise: 'Compromise',
		exfiltration: 'Exfiltration',
		publication: 'Publication',
		claim: 'Claim',
		disclosure: 'Disclosure',
		remediation: 'Remediation',
		update: 'Update',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const SOURCE_CATEGORY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		official_statement: 'Comunicado oficial',
		media_report: 'Reporte de medios',
		threat_actor_claim: 'Reivindicación del actor',
		security_research: 'Investigación de seguridad',
		public_record: 'Registro público',
		social_media: 'Redes sociales',
		archive: 'Archivo',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		official_statement: 'Official statement',
		media_report: 'Media report',
		threat_actor_claim: 'Threat actor claim',
		security_research: 'Security research',
		public_record: 'Public record',
		social_media: 'Social media',
		archive: 'Archive',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const EVIDENCE_PURPOSE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		primary: 'Primaria',
		corroborating: 'Corroborante',
		context: 'Contexto',
		contradiction: 'Contradicción',
		attribution: 'Atribución',
		impact: 'Impacto',
		timeline: 'Cronología',
		other: 'Otra',
		unknown: 'Desconocida'
	},
	en: {
		primary: 'Primary',
		corroborating: 'Corroborating',
		context: 'Context',
		contradiction: 'Contradiction',
		attribution: 'Attribution',
		impact: 'Impact',
		timeline: 'Timeline',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const MISSING_EVIDENCE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		'official confirmation': 'Confirmación oficial',
		'technical evidence': 'Evidencia técnica',
		'victim statement': 'Declaración de la víctima',
		'independent corroboration': 'Corroboración independiente',
		'original source': 'Fuente original',
		'accessible source': 'Fuente accesible',
		'incident date': 'Fecha del incidente',
		'attribution evidence': 'Evidencia de atribución',
		'impact evidence': 'Evidencia de impacto'
	},
	en: {
		'official confirmation': 'Official confirmation',
		'technical evidence': 'Technical evidence',
		'victim statement': 'Victim statement',
		'independent corroboration': 'Independent corroboration',
		'original source': 'Original source',
		'accessible source': 'Accessible source',
		'incident date': 'Incident date',
		'attribution evidence': 'Attribution evidence',
		'impact evidence': 'Impact evidence'
	}
};

const ASSET_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		website: 'Sitio web',
		database: 'Base de datos',
		internal_system: 'Sistema interno',
		email: 'Correo electrónico',
		social_account: 'Cuenta en redes sociales',
		user_device: 'Dispositivo de usuario',
		network_infrastructure: 'Infraestructura de red',
		ot_ics: 'Sistemas industriales (OT/ICS)',
		cloud_hosting: 'Nube o alojamiento',
		documents: 'Documentos',
		people: 'Personas',
		unknown: 'Sin determinar'
	},
	en: {
		website: 'Website',
		database: 'Database',
		internal_system: 'Internal system',
		email: 'Email',
		social_account: 'Social media account',
		user_device: 'User device',
		network_infrastructure: 'Network infrastructure',
		ot_ics: 'Industrial systems (OT/ICS)',
		cloud_hosting: 'Cloud or hosting',
		documents: 'Documents',
		people: 'People',
		unknown: 'Undetermined'
	}
};

// ATT&CK v20.1 tactic names. English follows MITRE; Spanish is the registry's
// own rendering (MITRE publishes no Spanish names).
const ATTACK_TACTIC_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		reconnaissance: 'Reconocimiento',
		'resource-development': 'Desarrollo de recursos',
		'initial-access': 'Acceso inicial',
		execution: 'Ejecución',
		persistence: 'Persistencia',
		'privilege-escalation': 'Escalada de privilegios',
		stealth: 'Sigilo',
		'defense-impairment': 'Debilitamiento de defensas',
		'credential-access': 'Acceso a credenciales',
		discovery: 'Descubrimiento',
		'lateral-movement': 'Movimiento lateral',
		collection: 'Recolección',
		'command-and-control': 'Comando y control',
		exfiltration: 'Exfiltración',
		impact: 'Impacto'
	},
	en: Object.fromEntries(ATTACK_TACTICS.map((tactic) => [tactic.shortname, tactic.name]))
};

const humanize = (value: string) => value.replaceAll('_', ' ');

function descriptorLookup(maps: Record<Lang, Record<string, string>>, value: string | null | undefined, lang: Lang) {
	if (!value) return '';
	const normalized = humanize(value).trim();
	const lower = normalized.toLowerCase();
	// Accept stored tokens and already translated labels without translating proper names.
	const key = Object.keys(maps.es).find((key) =>
		key === lower || maps.es[key].toLowerCase() === lower || maps.en[key]?.toLowerCase() === lower
	);
	return key ? maps[lang][key] ?? (lang === 'en' ? key : normalized) : normalized;
}

const lookup = (
	maps: Record<Lang, Record<string, string>>,
	lang: Lang,
	value: string | null | undefined
) => {
	if (!value) return maps[lang].unknown ?? humanize('unknown');
	return maps[lang][value] ?? humanize(value);
};

export const sectorLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(SECTOR_LABELS, lang, value);
export const typeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(TYPE_LABELS, lang, value);
export const rsitTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(RSIT_TYPE_LABELS, lang, value);
export const EVIDENCE_LEVELS = ['confirmed', 'corroborated', 'claimed', 'disputed'] as const;
export const evidenceLevelLetter = (value: string | null | undefined) =>
	({ confirmed: 'A', corroborated: 'B', claimed: 'C', disputed: 'D' })[value ?? ''] ?? '?';
export const evidenceLevelLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(EVIDENCE_LEVEL_LABELS, lang, value);
export const evidenceLevelDescription = (value: string | null | undefined, lang: Lang) =>
	EVIDENCE_LEVEL_DESCRIPTIONS[lang][value ?? ''] ?? '';
export const evidenceOriginLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(EVIDENCE_ORIGIN_LABELS, lang, value);
export const actorTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ACTOR_TYPE_LABELS, lang, value);
export const actorFormLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ACTOR_FORM_LABELS, lang, value);
export const motivationLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(MOTIVATION_LABELS, lang, value);
export const incidentVectorLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(INCIDENT_VECTOR_LABELS, lang, value);
export const attributionBasisLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ATTRIBUTION_BASIS_LABELS, lang, value);
export const orgTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ORG_TYPE_LABELS, lang, value);
export const severityLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(SEVERITY_LABELS, lang, value);
export const victimKindLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(VICTIM_KIND_LABELS, lang, value);
export const criticalityLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(CRITICALITY_LABELS, lang, value);
export const incidentCategoryLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(INCIDENT_CATEGORY_LABELS, lang, value);
export const confidenceLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(CONFIDENCE_LABELS, lang, value);
export const incidentRoleLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(INCIDENT_ROLE_LABELS, lang, value);
export const functionalImpactLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(FUNCTIONAL_IMPACT_LABELS, lang, value);
export const informationImpactLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(INFORMATION_IMPACT_LABELS, lang, value);
export const recoverabilityLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(RECOVERABILITY_LABELS, lang, value);
export const affectedScopeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(AFFECTED_SCOPE_LABELS, lang, value);
export const criticalServiceImpactLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(CRITICAL_SERVICE_IMPACT_LABELS, lang, value);
export const publicConfidenceImpactLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(PUBLIC_CONFIDENCE_IMPACT_LABELS, lang, value);
export const eventTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(EVENT_TYPE_LABELS, lang, value);
export const sourceTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(SOURCE_CATEGORY_LABELS, lang, value);
export const evidenceRoleLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(EVIDENCE_PURPOSE_LABELS, lang, value);
export const technicalDescriptorLabel = (value: string | null | undefined, lang: Lang) => {
	return descriptorLookup(TECHNICAL_DESCRIPTOR_LABELS, value, lang);
};
export const missingEvidenceLabel = (value: string | null | undefined, lang: Lang) =>
	descriptorLookup(MISSING_EVIDENCE_LABELS, value, lang);
export const assetTypeLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ASSET_TYPE_LABELS, lang, value);
export const attackTacticLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(ATTACK_TACTIC_LABELS, lang, value);

// --- Date formatting -------------------------------------------------------

const DATE_FORMATTERS: Record<Lang, Intl.DateTimeFormat> = {
	es: new Intl.DateTimeFormat('es-VE', { day: 'numeric', month: 'short', year: 'numeric' }),
	en: new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric', year: 'numeric' })
};

const MONTH_FORMATTERS: Record<Lang, Intl.DateTimeFormat> = {
	es: new Intl.DateTimeFormat('es-VE', { month: 'short', year: 'numeric' }),
	en: new Intl.DateTimeFormat('en-US', { month: 'short', year: 'numeric' })
};

/** Format a 'YYYY-MM-DD' date string without timezone drift. Returns null for empty input. */
export function formatDate(value: string | null | undefined, lang: Lang): string | null {
	if (!value) return null;
	const [y, m, d] = value.slice(0, 10).split('-').map(Number);
	if (!y || !m || !d) return null;
	return DATE_FORMATTERS[lang].format(new Date(y, m - 1, d));
}

/** Short month + year label for the timeline, e.g. "Oct 2025". */
export function monthLabel(year: number, month: number, lang: Lang): string {
	return MONTH_FORMATTERS[lang].format(new Date(year, month - 1, 1));
}
