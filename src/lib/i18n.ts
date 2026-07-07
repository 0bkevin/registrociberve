import type { Lang } from '$lib/ui';

/**
 * Shared UI copy and enum label maps.
 * Database-backed free text is translated server-side through General Translation.
 */

type Dict = {
	nav: {
		directory: string;
		statistics: string;
		actors: string;
		targets: string;
		about: string;
		menu: string;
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
		noResultsHint: string;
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
		status: string;
		knownImpact: string;
		overview: string;
		impactDetails: string;
		timeline: string;
		evidence: string;
		verificationNote: string;
		targetProfile: string;
		attackerProfile: string;
		aliases: string;
		location: string;
		sector: string;
		orgType: string;
		domain: string;
		industry: string;
		website: string;
		attackVector: string;
		malwareFamily: string;
		exposedRecords: string;
		affectedPeople: string;
		backActors: string;
		backTargets: string;
		linkedIncidents: string;
		statIncidents: string;
		highImpact: string;
		firstSeen: string;
		latestSeen: string;
		actorProfile: string;
		actorType: string;
		variant: string;
		employees: string;
		noIncidents: string;
		noAliases: string;
		viewEvidence: string;
		inspectSite: string;
		noDomain: string;
		noDescription: string;
		noShortDescription: string;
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
			org: string;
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
		emptyBody: string;
		clearFilters: string;
		loadMore: string;
		loadingMore: string;
		endOfResults: string;
		loadError: string;
		retry: string;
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
		statsWithAliases: string;
		chartActorTypes: string;
		chartTopActors: string;
		chartSectors: string;
		chartTopTargets: string;
		incidents: (n: number) => string;
		untyped: string;
		noSector: string;
		emptyActors: string;
		emptyVictims: string;
		emptyBody: string;
	};
	about: {
		metaTitle: string;
		metaDescription: string;
		eyebrow: string;
		heading: string;
		lede: string;
		definitionTitle: string;
		definitionBody: string;
		definitionNote: string;
		ladderTitle: string;
		ladderLede: string;
		recordBadge: string;
		event: { term: string; body: string };
		incident: { term: string; body: string };
		attack: { term: string; body: string };
		coversTitle: string;
		coversLede: string;
		coversNote: string;
		standardsTitle: string;
		standardsLede: string;
		standardsUseLabel: string;
		standardsAppliedLabel: string;
		standardsNoteTitle: string;
		standardsNoteBody: string;
		standardsItems: { name: string; use: string; applied: string }[];
		standardsDataTitle: string;
		standardsDataLede: string;
		standardsDataItems: { label: string; body: string }[];
		whyTitle: string;
		whyBody: string;
		referencesTitle: string;
		referencesLede: string;
		retrievedPrefix: string;
		retrievedFrom: string;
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
		stampLabel: string;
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
	nav: {
		directory: 'Incidentes',
		statistics: 'Estadísticas',
		actors: 'Actores',
		targets: 'Objetivos',
		about: 'Acerca de',
		menu: 'Menú',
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
		noResultsHint: 'Revisa la ortografía o prueba con otro término.',
		linkedCount: (n) => `${n} ${n === 1 ? 'incidente' : 'incidentes'}`,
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
		unknownActor: 'Actor desconocido',
		undated: 'Sin fecha',
		empty: 'Aún no hay entradas en el registro.',
		sourceCount: (count) => (count === 1 ? '1 fuente' : `${count} fuentes`)
	},
	incident: {
		back: 'Todos los incidentes',
		target: 'Objetivo',
		threatActor: 'Actor de amenaza',
		status: 'Estado',
		knownImpact: 'Impacto conocido',
		overview: 'Resumen',
		impactDetails: 'Detalles del impacto',
		timeline: 'Cronología',
		evidence: 'Evidencia y fuentes',
		verificationNote: 'Nota de verificación',
		targetProfile: 'Perfil del objetivo',
		attackerProfile: 'Perfil del atacante',
		aliases: 'Alias conocidos',
		location: 'Ubicación',
		sector: 'Sector',
		orgType: 'Tipo de organización',
		domain: 'Dominio',
		industry: 'Industria',
		website: 'Sitio web',
		attackVector: 'Vector de ataque',
		malwareFamily: 'Familia de malware',
		exposedRecords: 'Registros expuestos',
		affectedPeople: 'Personas afectadas',
		backActors: 'Todos los actores',
		backTargets: 'Todos los objetivos',
		linkedIncidents: 'Incidentes vinculados',
		statIncidents: 'Incidentes',
		highImpact: 'Alto impacto',
		firstSeen: 'Primer registro',
		latestSeen: 'Último registro',
		actorProfile: 'Perfil del actor',
		actorType: 'Tipo de actor',
		variant: 'Variante',
		employees: 'Empleados',
		noIncidents: 'No hay incidentes vinculados.',
		noAliases: 'Sin alias registrados.',
		viewEvidence: 'Ver evidencia principal',
		inspectSite: 'Inspeccionar sitio del objetivo',
		noDomain: 'Sin dominio registrado',
		noDescription: 'No hay una descripción detallada de este incidente.',
		noShortDescription: 'No hay una descripción breve de este incidente.',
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
		metaTitle: 'Directorio',
		metaDescription:
			'Directorio estructurado de incidentes de ciberseguridad que afectan a Venezuela. Filtra por tipo, sector, organización, actor y año.',
		eyebrow: 'El registro completo',
		title: 'Registro de incidentes',
		lede: 'Cada incidente documentado, con sus objetivos, actores y fuentes. Filtra y ordena para llegar a lo que buscas.',
		searchPlaceholder: 'Buscar por título, organización, sector o actor',
		addFilter: 'Filtrar',
		filterValueSearch: 'Buscar…',
		anyOption: 'Cualquiera',
		selectedCount: (n) => `${n} seleccionados`,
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
		pageInfo: (current, total) => `Página ${current} de ${total}`,
		prevPage: 'Página anterior',
		nextPage: 'Página siguiente',
		clearAll: 'Limpiar todo',
		resultCount: (shown, total) =>
			shown === total
				? `${total} ${total === 1 ? 'incidente' : 'incidentes'}`
				: `${shown} de ${total}`,
		facets: {
			type: 'Tipo',
			sector: 'Sector',
			org: 'Tipo de organización',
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
		emptyBody: 'Prueba a ampliar la búsqueda o quitar algún filtro.',
		clearFilters: 'Limpiar filtros',
		loadMore: 'Cargar más incidentes',
		loadingMore: 'Cargando…',
		endOfResults: 'Fin del registro',
		loadError: 'No se pudieron cargar más incidentes.',
		retry: 'Reintentar'
	},
	entity: {
		actorsMetaTitle: 'Actores',
		actorsMetaDescription:
			'Directorio de actores de amenaza vinculados a incidentes de ciberseguridad en Venezuela.',
		victimsMetaTitle: 'Objetivos',
		victimsMetaDescription:
			'Directorio de organizaciones afectadas por incidentes de ciberseguridad en Venezuela.',
		actorsCount: (n) => `${n} ${n === 1 ? 'actor' : 'actores'}`,
		victimsCount: (n) => `${n} ${n === 1 ? 'objetivo' : 'objetivos'}`,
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
		statsWithAliases: 'Con alias',
		chartActorTypes: 'Distribución por tipo',
		chartTopActors: 'Actores con más incidentes',
		chartSectors: 'Distribución por sector',
		chartTopTargets: 'Objetivos con más incidentes',
		incidents: (n) => `${n} ${n === 1 ? 'incidente' : 'incidentes'}`,
		untyped: 'Sin tipo',
		noSector: 'Sin sector',
		emptyActors: 'Ningún actor coincide',
		emptyVictims: 'Ninguna organización coincide',
		emptyBody: 'Prueba a ampliar la búsqueda o quitar el filtro.'
	},
	about: {
		metaTitle: 'Acerca de',
		metaDescription:
			'Qué consideramos un incidente de ciberseguridad en RegistroCiberVE, cómo se define y la bibliografía de referencia.',
		eyebrow: 'Acerca del registro',
		heading: 'Qué consideramos un incidente',
		lede: 'RegistroCiberVE documenta incidentes de ciberseguridad que afectan a Venezuela. Aquí explicamos qué entra bajo ese término, por qué lo elegimos y en qué fuentes nos apoyamos.',
		definitionTitle: 'La definición',
		definitionBody:
			'Llamamos incidente de ciberseguridad a todo suceso que compromete —de forma real o potencial— la confidencialidad, la integridad o la disponibilidad de un sistema de información o de los datos que almacena, procesa o transmite, o que vulnera las políticas de seguridad. Es el término técnico de referencia y deja constancia del hecho sin presumir su causa.',
		definitionNote:
			'Clave: «incidente» nombra el suceso, no a la víctima. Por eso abarca por igual a una empresa, a un organismo del Estado o a la cuenta personal de alguien; el registro no se limita a las organizaciones.',
		ladderTitle: 'Un incidente no es lo mismo que un ataque',
		ladderLede:
			'Los marcos de referencia (NIST) ordenan estos términos como conjuntos anidados: evento ⊃ incidente ⊃ ciberataque.',
		recordBadge: 'Lo que registramos',
		event: {
			term: 'Evento',
			body: 'Cualquier suceso observable en un sistema. Es el conjunto más amplio e incluye cambios sin relevancia de seguridad. Demasiado vago para un registro.'
		},
		incident: {
			term: 'Incidente',
			body: 'Un evento que compromete o amenaza la seguridad. Es lo que documentamos: neutral respecto a la intención y al tipo de víctima.'
		},
		attack: {
			term: 'Ciberataque',
			body: 'Una acción intencional y maliciosa. Es un subconjunto del incidente: afirma intención y autoría, algo que muchas filtraciones o exposiciones no permiten sostener.'
		},
		coversTitle: 'Qué entra en el registro',
		coversLede:
			'Bajo «incidente» caben todos estos tipos, sin importar si la víctima es una organización o una persona:',
		coversNote:
			'Una base de datos volcada en un foro, un sitio caído por denegación de servicio, datos secuestrados mediante extorsión digital o el robo de una cuenta personal son, todos, incidentes.',
		standardsTitle: 'Cómo usamos los estándares',
		standardsLede:
			'El registro combina marcos complementarios. Ninguno se usa como plantilla única; cada uno aporta una parte del modelo de datos.',
		standardsUseLabel: 'Para qué lo usamos',
		standardsAppliedLabel: 'Cómo aparece en el registro',
		standardsNoteTitle: 'Alcance',
		standardsNoteBody:
			'Estos marcos guían la clasificación. No convierten el registro en una certificación, un canal oficial de reporte ni una atribución estatal.',
		standardsItems: [
			{
				name: 'FIRST CSIRT Services Framework',
				use: 'Recepción, triage, coordinación y separación entre servicios, funciones y evidencia.',
				applied:
					'Ordena el flujo editorial: qué se recibe, qué se valida, qué se coordina y qué queda pendiente.'
			},
			{
				name: 'NIST SP 800-61 Rev. 3',
				use: 'Manejo de incidentes dentro de la gestión de riesgo: preparación, detección, respuesta, recuperación y aprendizaje.',
				applied:
					'Sostiene el estado, la cronología, las notas de verificación y los criterios de severidad.'
			},
			{
				name: 'ENISA / TF-CSIRT RSIT',
				use: 'Taxonomía común para clasificar incidentes por categoría y subcategoría.',
				applied:
					'Alimenta las clasificaciones con categorías como disponibilidad, intrusiones, fraude o seguridad del contenido.'
			},
			{
				name: 'CISA NCISS y Federal Incident Notification Guidelines',
				use: 'Vectores de ataque e impacto funcional, informacional y de recuperabilidad.',
				applied:
					'Informa vectores y severidad sin convertir el caso en un puntaje nacional.'
			},
			{
				name: 'NIST CSF 2.0',
				use: 'Lenguaje común para conectar incidentes con resultados de identificar, proteger, detectar, responder y recuperar.',
				applied:
					'Ayuda a separar impacto operativo, servicio crítico, alcance afectado y confianza pública.'
			},
			{
				name: 'ISO/IEC 27035',
				use: 'Proceso de gestión de incidentes: preparar, detectar, reportar, evaluar, responder y aprender.',
				applied:
					'Refuerza la trazabilidad de fuentes, fechas, evidencia, incertidumbre y lecciones documentables.'
			}
		],
		standardsDataTitle: 'Qué ordena cada bloque de datos',
		standardsDataLede:
			'La estructura evita mezclar hechos distintos en un solo campo. Así se puede consultar, corregir y auditar cada dimensión por separado.',
		standardsDataItems: [
			{
				label: 'Incidentes',
				body: 'Separamos clasificación, vector, impacto y severidad. Un DDoS, una filtración y un secuestro de cuenta pueden compararse sin perder sus diferencias.'
			},
			{
				label: 'Víctimas',
				body: 'Registramos si la víctima es una organización, persona, sistema, servicio, dataset o plataforma, y si su rol fue directo, indirecto o como grupo afectado.'
			},
			{
				label: 'Actores',
				body: 'Un actor no es solo un nombre. Guardamos tipo, forma, motivación, confianza de atribución, base de atribución y fuente del reclamo cuando existe.'
			},
			{
				label: 'Evidencia',
				body: 'Cada fuente conserva categoría, propósito, nivel de confianza y los claims que respalda. Si una fuente solo da contexto, no se trata como prueba principal.'
			}
		],
		whyTitle: 'Por qué «incidente» y no «ciberataque»',
		whyBody:
			'Buena parte de lo que registramos son filtraciones y exposiciones cuya causa no está confirmada. Llamarlas «ataque» afirmaría una acción hostil y exitosa que la evidencia muchas veces no respalda. «Incidente» es preciso, sobrio y verificable, coherente con un registro que antepone la evidencia y no alarma. Reservamos «ciberataque» para los casos con un actor atribuido y una acción hostil confirmada.',
		referencesTitle: 'Referencias',
		referencesLede: 'Marcos y literatura en los que se apoya esta definición (APA, 7.ª edición).',
		retrievedPrefix: 'Recuperado el 19 de junio de 2026',
		retrievedFrom: 'de'
	},
	footer: {
		tagline: 'Incidentes de ciberseguridad en Venezuela, con evidencia verificable.',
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
		stampLabel: 'Sin registro',
		notFoundTitle: 'Esta página no está en el registro',
		notFoundBody:
			'La dirección que buscas no existe o cambió de lugar. Puedes buscar en el registro o volver al inicio.',
		genericTitle: 'Algo falló de nuestro lado',
		genericBody:
			'Tuvimos un problema al procesar tu solicitud. No es por algo que hayas hecho. Intenta de nuevo en un momento.',
		requestedPath: 'Ruta solicitada',
		home: 'Volver al inicio',
		search: 'Buscar en el registro',
		directory: 'Ver el directorio',
		retry: 'Reintentar',
		detailLabel: 'Detalle técnico'
	}
};

const en: Dict = {
	nav: {
		directory: 'Directory',
		statistics: 'Statistics',
		actors: 'Threat actors',
		targets: 'Targets',
		about: 'About',
		menu: 'Menu',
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
		noResultsHint: 'Check the spelling or try another term.',
		linkedCount: (n) => `${n} ${n === 1 ? 'incident' : 'incidents'}`,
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
		unknownActor: 'Unknown actor',
		undated: 'Undated',
		empty: 'No entries on the record yet.',
		sourceCount: (count) => (count === 1 ? '1 source' : `${count} sources`)
	},
	incident: {
		back: 'All incidents',
		target: 'Target',
		threatActor: 'Threat actor',
		status: 'Status',
		knownImpact: 'Known impact',
		overview: 'Overview',
		impactDetails: 'Impact details',
		timeline: 'Timeline',
		evidence: 'Evidence & sources',
		verificationNote: 'Verification note',
		targetProfile: 'Target profile',
		attackerProfile: 'Attacker profile',
		aliases: 'Known aliases',
		location: 'Location',
		sector: 'Sector',
		orgType: 'Organization type',
		domain: 'Domain',
		industry: 'Industry',
		website: 'Website',
		attackVector: 'Attack vector',
		malwareFamily: 'Malware family',
		exposedRecords: 'Exposed records',
		affectedPeople: 'Affected people',
		backActors: 'All threat actors',
		backTargets: 'All targets',
		linkedIncidents: 'Linked incidents',
		statIncidents: 'Incidents',
		highImpact: 'High impact',
		firstSeen: 'First seen',
		latestSeen: 'Latest seen',
		actorProfile: 'Actor profile',
		actorType: 'Actor type',
		variant: 'Variant',
		employees: 'Employees',
		noIncidents: 'No linked incidents recorded.',
		noAliases: 'No aliases recorded.',
		viewEvidence: 'View primary evidence',
		inspectSite: 'Inspect target website',
		noDomain: 'No domain recorded',
		noDescription: 'No detailed description is available for this incident.',
		noShortDescription: 'No short description is available for this incident.',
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
		metaTitle: 'Directory',
		metaDescription:
			'A structured directory of cybersecurity incidents affecting Venezuela. Filter by type, sector, organization, actor, and year.',
		eyebrow: 'The full record',
		title: 'Directory',
		lede: 'Every documented incident, with its targets, actors, and sources. Filter and sort to reach exactly what you need.',
		searchPlaceholder: 'Search by title, organization, sector, or actor',
		addFilter: 'Filter',
		filterValueSearch: 'Search…',
		anyOption: 'Any',
		selectedCount: (n) => `${n} selected`,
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
		pageInfo: (current, total) => `Page ${current} of ${total}`,
		prevPage: 'Previous page',
		nextPage: 'Next page',
		clearAll: 'Clear all',
		resultCount: (shown, total) =>
			shown === total
				? `${total} ${total === 1 ? 'incident' : 'incidents'}`
				: `${shown} of ${total}`,
		facets: {
			type: 'Type',
			sector: 'Sector',
			org: 'Organization type',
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
		emptyBody: 'Try widening your search or removing a filter.',
		clearFilters: 'Clear filters',
		loadMore: 'Load more incidents',
		loadingMore: 'Loading…',
		endOfResults: 'End of the record',
		loadError: 'Unable to load more incidents.',
		retry: 'Try again'
	},
	entity: {
		actorsMetaTitle: 'Threat actors',
		actorsMetaDescription:
			'Directory of threat actors linked to cybersecurity incidents in Venezuela.',
		victimsMetaTitle: 'Targets',
		victimsMetaDescription:
			'Directory of organizations affected by cybersecurity incidents in Venezuela.',
		actorsCount: (n) => `${n} ${n === 1 ? 'actor' : 'actors'}`,
		victimsCount: (n) => `${n} ${n === 1 ? 'target' : 'targets'}`,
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
		statsWithAliases: 'With aliases',
		chartActorTypes: 'Actor type distribution',
		chartTopActors: 'Most active actors',
		chartSectors: 'Sector distribution',
		chartTopTargets: 'Most affected targets',
		incidents: (n) => `${n} ${n === 1 ? 'incident' : 'incidents'}`,
		untyped: 'Untyped',
		noSector: 'No sector',
		emptyActors: 'No actors match',
		emptyVictims: 'No targets match',
		emptyBody: 'Try widening your search or clearing the filter.'
	},
	about: {
		metaTitle: 'About',
		metaDescription:
			'What we consider a cybersecurity incident at RegistroCiberVE, how it is defined, and the reference bibliography.',
		eyebrow: 'About the registry',
		heading: 'What we consider an incident',
		lede: 'RegistroCiberVE documents cybersecurity incidents affecting Venezuela. Here is what falls under that term, why we chose it, and the sources behind it.',
		definitionTitle: 'The definition',
		definitionBody:
			'We call a cybersecurity incident any occurrence that actually or potentially jeopardizes the confidentiality, integrity, or availability of an information system or the data it stores, processes, or transmits, or that violates security policies. It is the standard technical term, and it records the event without presuming its cause.',
		definitionNote:
			'Key point: “incident” names the event, not the victim. That is why it covers a company, a government body, or a person’s personal account alike; the registry is not limited to organizations.',
		ladderTitle: 'An incident is not the same as an attack',
		ladderLede:
			'The reference frameworks (NIST) order these terms as nested sets: event ⊃ incident ⊃ cyberattack.',
		recordBadge: 'What we record',
		event: {
			term: 'Event',
			body: 'Any observable occurrence in a system. The broadest set, including changes with no security relevance. Too vague for a registry.'
		},
		incident: {
			term: 'Incident',
			body: 'An event that jeopardizes or threatens security. This is what we document: neutral as to intent and to the type of victim.'
		},
		attack: {
			term: 'Cyberattack',
			body: 'An intentional, malicious action. A subset of incident: it asserts intent and authorship, which many leaks or exposures cannot support.'
		},
		coversTitle: 'What the registry includes',
		coversLede:
			'All of these types fall under “incident,” whether the victim is an organization or an individual:',
		coversNote:
			'A database dumped on a forum, a site knocked offline by denial of service, data held hostage by ransomware, or a hijacked personal account are all incidents.',
		standardsTitle: 'How we use the standards',
		standardsLede:
			'The registry combines complementary frameworks. None is used as a single template; each one contributes one part of the data model.',
		standardsUseLabel: 'Why we use it',
		standardsAppliedLabel: 'How it appears in the registry',
		standardsNoteTitle: 'Scope',
		standardsNoteBody:
			'These frameworks guide classification. They do not turn the registry into a certification, an official reporting channel, or a state attribution.',
		standardsItems: [
			{
				name: 'FIRST CSIRT Services Framework',
				use: 'Intake, triage, coordination, and separation between services, functions, and evidence.',
				applied:
					'It structures the editorial workflow: what is received, what is validated, what is coordinated, and what remains pending.'
			},
			{
				name: 'NIST SP 800-61 Rev. 3',
				use: 'Incident handling within risk management: preparation, detection, response, recovery, and learning.',
				applied:
					'It supports status, chronology, verification notes, and severity criteria.'
			},
			{
				name: 'ENISA / TF-CSIRT RSIT',
				use: 'A common taxonomy for classifying incidents by category and subcategory.',
				applied:
					'It feeds classifications with categories such as availability, intrusions, fraud, or information content security.'
			},
			{
				name: 'CISA NCISS and Federal Incident Notification Guidelines',
				use: 'Attack vectors and functional, informational, and recoverability impact.',
				applied:
					'It informs vectors and severity without converting the case into a national score.'
			},
			{
				name: 'NIST CSF 2.0',
				use: 'A common language for connecting incidents with identify, protect, detect, respond, and recover outcomes.',
				applied:
					'It helps separate operational impact, critical service impact, affected scope, and public confidence.'
			},
			{
				name: 'ISO/IEC 27035',
				use: 'Incident management process: prepare, detect, report, assess, respond, and learn.',
				applied:
					'It reinforces traceability for sources, dates, evidence, uncertainty, and documentable lessons.'
			}
		],
		standardsDataTitle: 'What each data block organizes',
		standardsDataLede:
			'The structure avoids mixing different facts into one field. Each dimension can be searched, corrected, and audited separately.',
		standardsDataItems: [
			{
				label: 'Incidents',
				body: 'Classification, vector, impact, and severity are kept separate. A DDoS, a leak, and an account takeover can be compared without flattening their differences.'
			},
			{
				label: 'Victims',
				body: 'We record whether the victim is an organization, person, system, service, dataset, or platform, and whether its role was direct, indirect, or as an affected group.'
			},
			{
				label: 'Actors',
				body: 'An actor is not just a name. We keep actor type, form, motivation, attribution confidence, attribution basis, and claim source when one exists.'
			},
			{
				label: 'Evidence',
				body: 'Each source keeps its category, purpose, confidence level, and supported claims. If a source only provides context, it is not treated as primary evidence.'
			}
		],
		whyTitle: 'Why “incident” and not “cyberattack”',
		whyBody:
			'Much of what we record are leaks and exposures whose cause is unconfirmed. Calling them an “attack” would assert a hostile, successful action that the evidence often does not support. “Incident” is precise, sober, and verifiable — in keeping with a registry that puts evidence first and avoids alarm. We reserve “cyberattack” for cases with an attributed actor and a confirmed hostile action.',
		referencesTitle: 'References',
		referencesLede: 'Frameworks and literature this definition draws on (APA, 7th edition).',
		retrievedPrefix: 'Retrieved June 19, 2026',
		retrievedFrom: 'from'
	},
	footer: {
		tagline: 'Cybersecurity incidents in Venezuela, with verifiable evidence.',
		disclaimer: 'Compiled from public sources. Every record cites its evidence.',
		rights: 'Every record cites its sources.',
		appearance: 'Appearance',
		language: 'Language',
		light: 'Light',
		dark: 'Dark',
		madeBy: 'Made by'
	},
	error: {
		stampLabel: 'No record',
		notFoundTitle: 'This page isn’t in the registry',
		notFoundBody:
			'The address you’re looking for doesn’t exist or has moved. You can search the registry or head back home.',
		genericTitle: 'Something broke on our side',
		genericBody:
			'We hit a problem handling your request. It isn’t anything you did. Please try again in a moment.',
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

// --- Enum label maps -------------------------------------------------------

const SECTOR_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		communication_services: 'Comunicaciones',
		consumer_discretionary: 'Consumo discrecional',
		consumer_staples: 'Consumo básico',
		education: 'Educación',
		energy: 'Energía',
		financials: 'Finanzas',
		government: 'Gobierno',
		health_care: 'Salud',
		industrials: 'Industria',
		information_technology: 'Tecnología',
		materials: 'Materiales',
		utilities: 'Servicios públicos',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		communication_services: 'Communications',
		consumer_discretionary: 'Consumer discretionary',
		consumer_staples: 'Consumer staples',
		education: 'Education',
		energy: 'Energy',
		financials: 'Financials',
		government: 'Government',
		health_care: 'Health care',
		industrials: 'Industrials',
		information_technology: 'Information technology',
		materials: 'Materials',
		utilities: 'Utilities',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		leak_of_confidential_information: 'Filtración de información confidencial',
		unauthorised_modification_of_information: 'Modificación no autorizada de información',
		phishing: 'Suplantación',
		distributed_denial_of_service: 'Denegación de servicio distribuida',
		infected_system: 'Sistema infectado',
		unprivileged_account_compromise: 'Compromiso de cuenta no privilegiada',
		system_compromise: 'Compromiso de sistema',
		exploitation_of_known_vulnerabilities: 'Explotación de vulnerabilidades conocidas',
		outage: 'Interrupción de servicio',
		uncategorised: 'Sin categorizar',
		undetermined: 'Indeterminado',
		ransomware: 'Secuestro de datos',
		data_breach: 'Filtración de datos',
		defacement: 'Desfiguración web',
		ddos: 'Denegación de servicio distribuida',
		malware: 'Programa malicioso',
		credential_leak: 'Filtración de credenciales',
		account_takeover: 'Robo de cuentas',
		supply_chain: 'Cadena de suministro',
		vulnerability_exploitation: 'Explotación de vulnerabilidad',
		service_disruption: 'Interrupción de servicio',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		leak_of_confidential_information: 'Leak of confidential information',
		unauthorised_modification_of_information: 'Unauthorised modification of information',
		phishing: 'Phishing',
		distributed_denial_of_service: 'Distributed denial of service',
		infected_system: 'Infected system',
		unprivileged_account_compromise: 'Unprivileged account compromise',
		system_compromise: 'System compromise',
		exploitation_of_known_vulnerabilities: 'Exploitation of known vulnerabilities',
		outage: 'Service outage',
		uncategorised: 'Uncategorised',
		undetermined: 'Undetermined',
		ransomware: 'Ransomware',
		data_breach: 'Data breach',
		defacement: 'Defacement',
		ddos: 'DDoS',
		malware: 'Malware',
		credential_leak: 'Credential leak',
		account_takeover: 'Account takeover',
		supply_chain: 'Supply chain',
		vulnerability_exploitation: 'Vulnerability exploitation',
		service_disruption: 'Service disruption',
		other: 'Other',
		unknown: 'Unknown'
	}
};

const ACTOR_TYPE_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		criminal: 'Criminal',
		hacktivist: 'Hacktivista',
		state_linked: 'Vinculado a Estado',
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
		alias: 'Alias',
		coalition: 'Coalición',
		forum_user: 'Usuario de foro',
		leak_site_operator: 'Operador de sitio de filtración',
		automated_source: 'Fuente automatizada',
		unknown: 'Desconocida'
	},
	en: {
		group: 'Group',
		alias: 'Alias',
		coalition: 'Coalition',
		forum_user: 'Forum user',
		leak_site_operator: 'Leak-site operator',
		automated_source: 'Automated source',
		unknown: 'Unknown'
	}
};

const MOTIVATION_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		financial: 'Financiera',
		political: 'Política',
		espionage: 'Espionaje',
		disruption: 'Disrupción',
		unknown: 'Desconocida'
	},
	en: {
		financial: 'Financial',
		political: 'Political',
		espionage: 'Espionage',
		disruption: 'Disruption',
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
		actor_claim: 'Reclamo del actor',
		victim_statement: 'Declaración de la víctima',
		researcher_assessment: 'Evaluación de investigador',
		technical_evidence: 'Evidencia técnica',
		media_report: 'Reporte de prensa',
		unknown: 'Desconocida'
	},
	en: {
		actor_claim: 'Actor claim',
		victim_statement: 'Victim statement',
		researcher_assessment: 'Researcher assessment',
		technical_evidence: 'Technical evidence',
		media_report: 'Media report',
		unknown: 'Unknown'
	}
};

const SEVERITY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		baseline_negligible: 'Base negligible',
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

const INCIDENT_STATUS_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		suspected: 'Presunto',
		active: 'Activo',
		contained: 'Contenido',
		resolved: 'Resuelto',
		disputed: 'En disputa',
		unknown: 'Desconocido'
	},
	en: {
		suspected: 'Suspected',
		active: 'Active',
		contained: 'Contained',
		resolved: 'Resolved',
		disputed: 'Disputed',
		unknown: 'Unknown'
	}
};

const INCIDENT_CATEGORY_LABELS: Record<Lang, Record<string, string>> = {
	es: {
		abusive_content: 'Contenido abusivo',
		malicious_code: 'Código malicioso',
		information_gathering: 'Recolección de información',
		intrusion_attempts: 'Intentos de intrusión',
		intrusions: 'Intrusiones',
		availability: 'Disponibilidad',
		information_content_security: 'Seguridad del contenido de información',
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
		claimed_actor: 'Actor que se atribuye el hecho',
		attributed_actor: 'Actor atribuido',
		suspected_actor: 'Actor presunto',
		facilitator: 'Facilitador',
		other: 'Otro',
		unknown: 'Desconocido'
	},
	en: {
		claimed_actor: 'Self-claimed actor',
		attributed_actor: 'Attributed actor',
		suspected_actor: 'Suspected actor',
		facilitator: 'Facilitator',
		other: 'Other',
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

const humanize = (value: string) => value.replaceAll('_', ' ');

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
export const incidentStatusLabel = (value: string | null | undefined, lang: Lang) =>
	lookup(INCIDENT_STATUS_LABELS, lang, value);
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
export const technicalDescriptorLabel = (value: string | null | undefined, lang: Lang) => {
	if (!value) return '';
	const normalized = humanize(value).trim();
	return TECHNICAL_DESCRIPTOR_LABELS[lang][normalized.toLocaleLowerCase()] ?? normalized;
};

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
