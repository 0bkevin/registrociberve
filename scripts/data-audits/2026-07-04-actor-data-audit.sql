BEGIN;

-- High-confidence actor merge/deduplication.
UPDATE incident_attackers
SET
	attacker_id = 'UFclUDqtixWulbmulGaQ-',
	name = 'Actor desconocido',
	incident_role = 'unknown',
	observed_summary = 'Ataque de denegación de servicio distribuida confirmado por fuentes periodísticas y de derechos digitales; la autoría permanece no identificada y no hay evidencia técnica pública que confirme origen estatal.',
	updated_at = now()
WHERE attacker_id = 'soI_oL5NvsttJpS-zXrEO';

DELETE FROM attackers
WHERE id = 'soI_oL5NvsttJpS-zXrEO'
	AND NOT EXISTS (SELECT 1 FROM incident_attackers WHERE attacker_id = 'soI_oL5NvsttJpS-zXrEO');

UPDATE incident_attackers
SET
	attacker_id = 'Y6U2rKAq9xx95wyOVClM8',
	name = 'Anonymous',
	aliases = '["LulzSec", "LulzSecPeru"]'::jsonb,
	observed_summary = 'El incidente fue reclamado por una coalición hacktivista asociada a Anonymous, LulzSec y LulzSecPeru; se conserva como vínculo de campaña, no como actor organizacional separado.',
	updated_at = now()
WHERE attacker_id = 'St3RUPeQVJqqOAdOS3k5t';

DELETE FROM attackers
WHERE id = 'St3RUPeQVJqqOAdOS3k5t'
	AND NOT EXISTS (SELECT 1 FROM incident_attackers WHERE attacker_id = 'St3RUPeQVJqqOAdOS3k5t');

UPDATE incident_attackers
SET
	attacker_id = 'vkTBRBHSOzCVdcOhyH66K',
	name = 'TeamHDP',
	aliases = '["Sistem Fail", "FailSistem", "@FailSistema", "@FailSistem"]'::jsonb,
	observed_summary = 'Sistem Fail / FailSistem aparece en fuentes abiertas como identidad o subgrupo vinculado a TeamHDP; se modela como alias de TeamHDP para evitar doble conteo.',
	updated_at = now()
WHERE attacker_id = 'rK7Gx4-LlMRkGmEdyFe0r';

UPDATE attackers
SET
	aliases = '["Sistem Fail", "FailSistem", "@FailSistema", "@FailSistem"]'::jsonb,
	profile_summary = 'TeamHDP es una identidad hacktivista venezolana asociada a desfiguraciones de sitios web, intrusiones seguidas de filtración y filtraciones de archivos de instituciones estatales. También aparece vinculada a los alias Sistem Fail / FailSistem. La atribución y el impacto varían por incidente y deben leerse según sus fuentes específicas.',
	updated_at = now()
WHERE id = 'vkTBRBHSOzCVdcOhyH66K';

DELETE FROM attackers
WHERE id = 'rK7Gx4-LlMRkGmEdyFe0r'
	AND NOT EXISTS (SELECT 1 FROM incident_attackers WHERE attacker_id = 'rK7Gx4-LlMRkGmEdyFe0r');

-- Remove non-actor attribution from a BGP route leak that Cloudflare assessed as misconfiguration.
DELETE FROM incident_attackers
WHERE incident_id = 'Dk8gkWRnjcpCqNnuRGQ7d'
	AND attacker_id = 'UFclUDqtixWulbmulGaQ-';

-- Remove unsupported or duplicate incident records found during actor-by-actor review.
DELETE FROM incidents
WHERE id IN (
	'auC4bbJzFtWo-BDqoqygP', -- Anonymous / Venezuela News: no source row and no specific public corroboration found.
	'h2FBbIQDSiBBN2WQc9W1Q', -- Anonymous / SACS: no source row and no specific public corroboration found.
	'r3M5Gq_uNgj40mty7cp86', -- Anonymous / SICA: no source row and no specific public corroboration found.
	'pQcmzVHdaOhBiJ1COLl7h', -- Anonymous / Gobernacion de Carabobo: no source row and no specific public corroboration found.
	'6fGx1zfSylVhFQbf8ODGM', -- Anonymous / VenApp: no source row and no specific public corroboration found.
	'oZyv6INQ9ReQCnOn2nzqQ', -- Duplicate/less-specific Hidrolara claim; ColHackers record retains the shared source.
	'xF65S9YDGJ9Dn4TI803f5', -- Duplicate Babuk2/Bolipuertos-www.gob.ve claim; disputed www.gob.ve record retains fuller evidence.
	'-knmqpwkN3tbtOBa3-pGG', -- GlorySec / Solo Hardware: no source row and no specific public corroboration found.
	'pJPmsIFf2F3XlOyD-0v7V' -- Freshtools / MIBITURVEN: no source row and no public corroboration found.
);

-- Actor profile corrections.
UPDATE attackers
SET
	name = 'Actor anónimo del reclamo Smartmatic/REP 2024',
	profile_summary = 'Actor anónimo asociado a un reclamo disputado sobre una presunta brecha del sistema electoral venezolano. Smartmatic negó la veracidad del reclamo y no hay atribución confiable a Medusa, LockBit u otro grupo concreto.',
	updated_at = now()
WHERE id = 'tYCUQBWxU0Upw_gbzv9lK';

UPDATE incident_attackers
SET
	name = 'Actor anónimo del reclamo Smartmatic/REP 2024',
	incident_role = 'unknown',
	observed_summary = 'Reclamo anónimo y disputado; no hay actor confirmado ni atribución confiable a Medusa, LockBit u otro grupo concreto.',
	updated_at = now()
WHERE attacker_id = 'tYCUQBWxU0Upw_gbzv9lK';

UPDATE attackers
SET
	name = 'Babuk2 / SkyWave / Bjorka',
	profile_summary = 'Babuk2, vinculado en fuentes abiertas con alias como SkyWave y Bjorka, es una identidad de extorsión digital que reutilizó la marca Babuk. Investigadores han señalado que varias reivindicaciones de Babuk2 parecen falsas, recicladas o insuficientemente probadas; no debe confundirse automáticamente con la operación Babuk original.',
	aliases = '["Babuk", "Babuk2", "SkyWave", "Bjorka"]'::jsonb,
	known_malware_families = '["Babuk2"]'::jsonb,
	updated_at = now()
WHERE id = 'NGq4BSfXFRsjo0dUbR7EY';

UPDATE incident_attackers
SET
	name = 'Babuk2 / SkyWave / Bjorka',
	observed_summary = 'Reivindicación de Babuk2/SkyWave/Bjorka; fuentes de seguridad advierten que varias afirmaciones de Babuk2 han sido falsas o recicladas, por lo que la intrusión debe tratarse como disputada.',
	updated_at = now()
WHERE attacker_id = 'NGq4BSfXFRsjo0dUbR7EY';

UPDATE attackers
SET
	name = 'Operadores no atribuidos de la campaña Bandidos/Bandook',
	actor_type = 'unknown',
	profile_summary = 'Bandidos es el nombre dado por ESET a una campaña de espionaje contra redes corporativas de países hispanohablantes, con fuerte concentración de detecciones en Venezuela, que usó variantes del troyano de acceso remoto Bandook. Los operadores no fueron atribuidos públicamente a una persona, grupo o Estado concreto.',
	aliases = '["Bandidos", "operadores del troyano de acceso remoto Bandook"]'::jsonb,
	updated_at = now()
WHERE id = 'ypR_YWvGSJJY-o5u3hwZL';

UPDATE incident_attackers
SET
	name = 'Operadores no atribuidos de la campaña Bandidos/Bandook',
	incident_role = 'suspected_actor',
	observed_summary = 'Campaña Bandidos/Bandook documentada por ESET; los operadores concretos no fueron atribuidos públicamente.',
	updated_at = now()
WHERE attacker_id = 'ypR_YWvGSJJY-o5u3hwZL';

UPDATE attackers
SET
	profile_summary = 'BaphyHack es un alias observado en reclamos de filtración publicados en foros como DarkForums. Los incidentes vinculados deben leerse como afirmaciones del actor o de fuentes de foro salvo corroboración externa.',
	updated_at = now()
WHERE id = 'mt1mkCs5i1KdclmAQSsD3';

UPDATE incident_attackers
SET
	observed_summary = CASE incident_id
		WHEN 'W-il9FSVwlPWd8kJoAUUm' THEN 'BaphyHack afirmó haber publicado o vendido datos de Credix; el registro permanece basado en fuentes de foro y de fuentes abiertas, no en confirmación de la víctima.'
		WHEN 'L5V1o_pVhQ9HJAgiZQbJp' THEN 'BaphyHack afirmó haber publicado la base de datos de SmartBuy en DarkForums; no hay confirmación independiente de intrusión.'
		ELSE observed_summary
	END,
	updated_at = now()
WHERE attacker_id = 'mt1mkCs5i1KdclmAQSsD3';

UPDATE attackers
SET
	profile_summary = 'BigBrother es un alias observado en reclamos de venta o filtración de datos en foros clandestinos. El caso FamilyBox.Store se conserva como afirmación del actor, no como brecha confirmada independientemente.',
	updated_at = now()
WHERE id = 'CVovl5LPncFqOVN_HbfRP';

UPDATE incident_attackers
SET
	observed_summary = 'BigBrother afirmó vender o publicar datos de FamilyBox.Store en foros clandestinos; la autenticidad y el alcance del conjunto de datos no están confirmados independientemente.',
	updated_at = now()
WHERE attacker_id = 'CVovl5LPncFqOVN_HbfRP';

UPDATE attackers
SET
	actor_type = 'cybercriminal',
	profile_summary = 'Coinbase Cartel es una identidad de extorsión por robo de datos observada en sitios de filtración. Las fuentes públicas la describen principalmente como extorsión de datos; no hay evidencia suficiente para tratarla como una familia de programas de secuestro de datos con cifrado confirmado.',
	known_malware_types = '["extorsión de datos"]'::jsonb,
	known_malware_families = '[]'::jsonb,
	updated_at = now()
WHERE id = 'L2J0lXAXdqHyiKM2xocoC';

UPDATE attackers
SET
	name = 'Operadoras venezolanas de Internet y atacantes de denegación de servicio distribuida no identificados',
	actor_type = 'unknown',
	profile_summary = 'Registro compuesto para un episodio que combinó bloqueos selectivos por operadoras venezolanas con ataques de denegación de servicio distribuida no identificados contra medios independientes. El componente de bloqueo por proveedor de Internet corresponde al bloqueo documentado; la autoría del ataque permanece no identificada.',
	updated_at = now()
WHERE id = '5Sb9_NVrSd6ppCK6wpIAt';

UPDATE incident_attackers
SET
	name = 'Operadoras venezolanas de Internet y atacantes de denegación de servicio distribuida no identificados',
	incident_role = 'suspected_actor',
	observed_summary = 'Las fuentes documentan bloqueos por proveedores de Internet y ataques de denegación de servicio distribuida, pero no identifican al actor del ataque. No debe leerse como atribución forense única.',
	updated_at = now()
WHERE attacker_id = '5Sb9_NVrSd6ppCK6wpIAt';

UPDATE attackers
SET
	name = 'Estados Unidos (operación Absolute Resolve; rol cibernético no confirmado)',
	profile_summary = 'Actor estatal asociado en el registro a la operación Absolute Resolve. Fuentes públicas mencionan capacidades o efectos cibernéticos como parte del contexto operativo, pero no confirman que el Comando Cibernético de Estados Unidos haya causado por sí solo la interrupción eléctrica registrada.',
	updated_at = now()
WHERE id = 'YlIO8gSl4r2WfR50iA0gN';

UPDATE incident_attackers
SET
	name = 'Estados Unidos (operación Absolute Resolve; rol cibernético no confirmado)',
	incident_role = 'suspected_actor',
	observed_summary = 'Fuentes públicas debaten si la interrupción se debió a efectos cibernéticos, daño físico o una combinación; no hay confirmación pública de causalidad cibernética directa.',
	updated_at = now()
WHERE attacker_id = 'YlIO8gSl4r2WfR50iA0gN';

UPDATE attackers
SET
	profile_summary = 'Atribución presunta a fuerzas militares o estatales venezolanas en ataques de denegación de servicio distribuida contra medios digitales independientes, basada en la evaluación de Freedom House. No representa una confirmación forense individualizada.',
	updated_at = now()
WHERE id = 'bsQS6IvgZn2bCfCXEpmxC';

UPDATE attackers
SET
	actor_type = 'hacktivist',
	profile_summary = 'N33 fue una identidad progubernamental asociada al secuestro de cuentas de periodistas y opositores venezolanos en 2011-2012. Fuentes periodísticas la describen como progubernamental o posiblemente vinculada a estructuras estatales, pero el control estatal directo no está probado públicamente.',
	updated_at = now()
WHERE id = 'LhRCn6dvX5oni8H96RKkP';

UPDATE attackers
SET
	profile_summary = 'NightSpire es un grupo de extorsión digital con secuestro de datos observado a comienzos de 2025, con sitio de filtración activo desde marzo de 2025 y tácticas de doble extorsión. Sus reclamos por víctima deben leerse como afirmaciones del actor salvo confirmación independiente.',
	updated_at = now()
WHERE id = '_DZ5puw1QQQBBFVwUHkTZ';

UPDATE attackers
SET
	profile_summary = 'Nova, también rastreado como RALord en algunos índices, es una operación de extorsión digital con sitio de filtraciones. Sus reclamos deben verificarse por víctima; el caso Cisneros involucra un conglomerado de origen venezolano con sede actual en Miami.',
	updated_at = now()
WHERE id = '1VHPQznBA0abd-TeVl0pQ';

UPDATE attackers
SET
	profile_summary = 'Orion Leaks (también observado como OrionTeam u Orion) opera como identidad o sitio de filtraciones para publicar datos presuntamente adquiridos de forma ilícita. La capacidad de intrusión o secuestro de datos no está verificada independientemente para cada víctima.',
	updated_at = now()
WHERE id = 'iEVmmfoR3nAg5xZejXizc';

UPDATE attackers
SET
	actor_type = 'unknown',
	profile_summary = 'Packrat es una campaña regional de ciberespionaje documentada por Citizen Lab contra periodistas, activistas y figuras políticas en América Latina. Citizen Lab evaluó probable patrocinio estatal por persistencia y selección de objetivos, pero no atribuyó públicamente la operación a un gobierno concreto.',
	updated_at = now()
WHERE id = 'VC1DRxEdE-EKLoLXd-cyO';

UPDATE attackers
SET
	profile_summary = 'Royal fue una operación de secuestro de datos activa desde 2022, posteriormente vinculada a la evolución o cambio de marca hacia BlackSuit. Los registros locales de EPA corresponden a un reclamo Royal de 2023.',
	updated_at = now()
WHERE id = 'qWg-oWgOtLfPYNprzR27r';

UPDATE attackers
SET
	profile_summary = 'The Gentlemen es una operación de doble extorsión ofrecida como servicio y observada públicamente desde mediados de 2025. Opera un sitio de filtración y utiliza un programa de cifrado escrito en Go contra varias plataformas; los reclamos por víctima requieren verificación independiente.',
	updated_at = now()
WHERE id = 'l7MQWgRl5v85lJsHzZQ_f';

UPDATE attackers
SET
	profile_summary = 'Valerie es un alias hacktivista que publicó o reivindicó material atribuido a sistemas militares venezolanos tras las elecciones presidenciales de 2024. La evidencia pública sugiere revisar posibles coactores como ctf en algunos índices.',
	updated_at = now()
WHERE id = 'Tq2kA5dldipPuKYMqscK_';

UPDATE attackers
SET
	profile_summary = 'X Forum Bot parece ser una cuenta automatizada o fuente de publicación de xforums.st usada para registrar credenciales expuestas. No debe interpretarse como intruso humano confirmado.',
	updated_at = now()
WHERE id = 'nbYSVBKXufJrk5Kw5sauC';

UPDATE incident_attackers
SET
	incident_role = 'other',
	observed_summary = 'Cuenta automatizada o fuente de foro que publicó credenciales; no hay actor humano confirmado en el registro público.',
	updated_at = now()
WHERE attacker_id = 'nbYSVBKXufJrk5Kw5sauC';

UPDATE attackers
SET
	profile_summary = 'Cuenta de foro clandestino vinculada a un reclamo de abril de 2026 sobre FarmaPatria. El incidente local debe tratarse como reclamo no confirmado salvo corroboración externa.',
	updated_at = now()
WHERE id = 'dLxOUSMLBhPz4XbJnI_QI';

UPDATE attackers
SET
	profile_summary = 'anonmoose es un nombre de usuario de foro observado en una republicación o reclamo relacionado con IVOO Electronics. No hay fuente pública accesible que confirme que fuera el intruso original ni que Chucky haya sido el publicador inicial.',
	updated_at = now()
WHERE id = 'UxwO4s-Q2WWejmSxwP4D9';

UPDATE attackers
SET
	profile_summary = 'Alias cibercriminal observado en reclamos públicos o foros. En BANAVIH aparece mencionado como líder o miembro de L4TAMFUCK3RS, no como actor directo independiente confirmado.',
	updated_at = now()
WHERE id = 'DRewHfKimb6srsh64wlpg';

UPDATE attackers
SET
	profile_summary = 'Alias reportado en el registro de INPSASEL. La fuente oficial confirma un ciberataque al portal, pero no atribuye públicamente la autoría a ctf; se mantiene como atribución no verificada.',
	updated_at = now()
WHERE id = '-lx8m5Pcbb8IfC1Hall93';

UPDATE attackers
SET
	profile_summary = 'Freshtools se modela como mercado o fuente de venta de accesos a cPanel y correo web, no como persona o grupo único. Los vendedores observados incluyen seller271 y seller305.',
	aliases = '["seller271", "seller305"]'::jsonb,
	updated_at = now()
WHERE id = 'qTM6qDmKZt4xbsuaLkmPV';

UPDATE incident_attackers
SET
	incident_role = 'other',
	observed_summary = 'FreshTools funciona como mercado o fuente de venta de accesos; el vendedor concreto y la autenticidad de las credenciales no están confirmados independientemente.',
	updated_at = now()
WHERE attacker_id = 'qTM6qDmKZt4xbsuaLkmPV';

UPDATE attackers
SET
	profile_summary = 'Alias de contacto observado en publicaciones de venta de bases de datos y contactos comerciales en Telegram. Se conserva como reclamo genérico de catálogo, no como actor confirmado de una brecha específica.',
	updated_at = now()
WHERE id = 'M6sMZh4Ds1WRRDU2PVxtp';

UPDATE attackers
SET
	profile_summary = 'Nombre de usuario en LeakBase observado en un reclamo de venta de acceso o respaldo de Global C&D Venezuela. No hay perfil público más amplio confirmado.',
	known_attack_vectors = '["venta de respaldo de base de datos", "venta en foro clandestino"]'::jsonb,
	updated_at = now()
WHERE id = 'RPrMF2FRlIzh5LFvxvgmu';

UPDATE attackers
SET
	profile_summary = 'Nombre de usuario de foro que presuntamente ofreció acceso administrativo FortiOS a un banco venezolano no identificado. No hay confirmación oficial ni identificación pública del banco afectado.',
	updated_at = now()
WHERE id = 'Dnt-VD1wPFliQgxbZsvbv';

UPDATE attackers
SET
	profile_summary = 'Nombre de usuario de foro observado en un reclamo de filtración de datos de INCES. No hay perfil público más amplio confirmado fuera de ese reclamo.',
	updated_at = now()
WHERE id = 'wMHBk4ZJPZS-K0Xf_v0Xn';

UPDATE attackers
SET
	profile_summary = 'Alias que ofreció un supuesto volcado de 360NET C.A. por 350 USDT en un foro de la red Tor. La autenticidad del volcado no está confirmada.',
	updated_at = now()
WHERE id = 'lXW0YnoYYfvt313tdGK_J';

UPDATE attackers
SET
	profile_summary = 'Un actor de amenazas no identificado afirmó acceder a repositorios internos de código fuente del Ministerio de Ciencia y Tecnología de Venezuela (MINCYT) con el alias @yefrey_so y publicó capturas en X. El alcance real no está confirmado.',
	aliases = '["@yefrey_so"]'::jsonb,
	updated_at = now()
WHERE id = 'PK6nehW4a9v8orQ3_MTNw';

UPDATE attackers
SET
	profile_summary = 'MDGhost es un alias observado en foros y canales de fuentes abiertas con reclamos de filtración de datos contra objetivos venezolanos. Los registros locales deben leerse como reclamos del actor, no como brechas confirmadas por análisis forense.',
	updated_at = now()
WHERE id = '5HpL0rCOK2YkBXiKCBpk7';

UPDATE attackers
SET
	profile_summary = 'Omoikane es un alias observado en VCert y BreachForums en un reclamo sobre debilidades de Banco Plaza. No hay perfil público más amplio confirmado.',
	updated_at = now()
WHERE id = 'P1whjg18p5cg0c6wApQpK';

UPDATE attackers
SET
	profile_summary = 'Kazu es un alias observado en un reclamo sobre SINCOOP/SUNACOOP. La fuente pública disponible no sostiene todos los detalles originalmente capturados, por lo que el registro se conserva como reclamo no confirmado.',
	updated_at = now()
WHERE id = 'eryz52rIpixXLbB9PqqLY';

UPDATE attackers
SET
	profile_summary = 'HvcKMvsoneria33 es un alias o nombre de usuario asociado en fuentes abiertas a BlackHex Brotherhood y a reclamos contra entidades venezolanas. Las atribuciones por víctima se conservan como reclamos no verificados salvo fuente independiente.',
	aliases = '["BlackHexBrother", "BlackHex Brotherhood"]'::jsonb,
	updated_at = now()
WHERE id = 'QyjeyMJJhxKT79dL8j_0w';

UPDATE attackers
SET
	profile_summary = 'BlackHexBrotherHood / BlackHex Brotherhood es un canal o identidad de Telegram vinculada a reclamos contra entidades venezolanas. El caso CPNB se mantiene como reclamo no verificado apoyado por rastreadores de fuentes abiertas y trazas públicas del canal.',
	aliases = '["BlackHex Brotherhood", "BlackHexBrother"]'::jsonb,
	updated_at = now()
WHERE id = 'ezEMQqr4H6OKpploHQqxi';

UPDATE attackers
SET
	profile_summary = 'SoftVoid aparece como alias asociado al ecosistema Chronus/Chronus Leaks en fuentes abiertas. El reclamo contra Digitel se conserva como no verificado y dependiente de rastreadores de fuentes abiertas, no de confirmación de la víctima.',
	aliases = '["Chronus Leaks", "Chronus Team"]'::jsonb,
	updated_at = now()
WHERE id = 'avBoQzOzv50ddadOzrwCp';

UPDATE attackers
SET
	profile_summary = 'Cyber Hunters es un colectivo hacktivista vinculado a #OpVenezuela y a colaboraciones con Anonymous/GhostSec. Sus reclamos deben desduplicarse por incidente porque algunos objetivos se publican bajo cuentas o afiliados distintos.',
	updated_at = now()
WHERE id = 'pcUsH_IKGdLyiovuK9clD';

UPDATE attackers
SET
	profile_summary = 'Anonymous Venezuela se modela como cuenta o célula afiliada a Anonymous usada en reclamos locales. No debe tratarse automáticamente como organización separada de Anonymous sin evidencia por incidente.',
	updated_at = now()
WHERE id = 'OS3Gq-soYLNAC3LFKWCrY';

-- Incident-level wording and status corrections.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'Investigaciones periodísticas publicadas en 2025, citadas por CNN, Wired y análisis posteriores, reportaron que durante el primer mandato de Donald Trump la CIA ejecutó operaciones cibernéticas encubiertas contra Venezuela, incluyendo acciones contra el sistema de nómina militar y la red informática usada por el servicio de inteligencia de Nicolás Maduro. La existencia pública del reporte está documentada, pero los detalles técnicos y la atribución no cuentan con prueba forense pública independiente.',
	updated_at = now()
WHERE id = 'apjDVNLwF8JrAcYON7jGY';

UPDATE incidents
SET
	description = 'El 4 de enero de 2026 Corpoelec denunció un "ataque criminal" contra el Sistema Eléctrico Nacional (SEN) ocurrido durante la operación militar estadounidense "Absolute Resolve" del 3 de enero. Resultaron afectadas las subestaciones Panamericana (69 kV) y Escuela Militar (4.8 kV) y varias líneas de 69 kV, dejando sin servicio amplias zonas de Caracas. El gobierno venezolano atribuyó el hecho a Estados Unidos; medios y especialistas de ciberseguridad debatieron si la interrupción se debió a un ciberataque sobre sistemas de control industrial, a daños físicos o a una combinación. No hay confirmación pública de que U.S. Cyber Command causara directamente la interrupción eléctrica.',
	updated_at = now()
WHERE id = 'esZJ-HeGTrF-4CoKzRqjS';

UPDATE incidents
SET
	title = 'Denegación de servicio distribuida contra medios digitales independientes probablemente perpetrada por fuerzas militares venezolanas, según Freedom House',
	description = 'El informe Freedom on the Net 2020 de Freedom House documentó que varios medios digitales independientes de Venezuela fueron blanco de ataques de denegación de servicio distribuida durante el periodo junio 2019-mayo 2020, los cuales la organización evaluó como probablemente perpetrados por fuerzas militares como mecanismo de censura. La atribución debe leerse como evaluación de fuente secundaria, no como confirmación forense individualizada.',
	updated_at = now()
WHERE id = '5TNJ_DuGmxQY47w57QT0Q';

UPDATE incidents
SET
	description = 'El 16 de diciembre de 2025, rastreadores de sitios de extorsión digital registraron que Devman incluyó a Productos Lácteos Flor de Aragua, C.A. como víctima. El actor afirmó haber robado datos financieros, de clientes y de recursos humanos, pero el alcance no fue confirmado por la empresa. Una fuente secundaria replicó un dominio incorrecto del sitio de filtración (www.unre.com), por lo que se conserva el dominio verificado de la víctima, flordearagua.com.',
	updated_at = now()
WHERE id = 'mnCvSu9BwIRwg9pLNi2io';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2025-12-16',
	primary_timeline_date = '2025-12-16',
	updated_at = now()
WHERE incident_id = 'mnCvSu9BwIRwg9pLNi2io';

UPDATE incidents
SET
	title = 'J Group reclama ataque contra Dayco Host (Dayco Telecom C.A.)',
	description = 'En junio de 2025, J Group supuestamente lanzó un ataque de secuestro de datos contra Dayco Host / Dayco Telecom C.A. (daycohost.com), organización privada de tecnologías de información en Venezuela. No está claro si se filtró algún dato o si se produjeron pérdidas materiales debido al incidente.',
	updated_at = now()
WHERE id = '7yMwfsCCQqnhIiKY5JvdB';

UPDATE incidents
SET
	description = 'En noviembre de 2025, Kazu apareció en un rastreador de brechas asociado a un reclamo contra el Sistema Nacional de Cooperativas / SINCOOP. La fuente pública disponible no sostiene de forma independiente los detalles de precio, tamaño o cantidad exacta de registros previamente capturados, por lo que el caso se mantiene como reclamo no confirmado.',
	updated_at = now()
WHERE id = 'GMfAVkM-T9cyrjGY_Sf4T';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2025-11-11',
	attacker_claimed_at = '2025-11-11',
	primary_timeline_date = '2025-11-11',
	updated_at = now()
WHERE incident_id = 'GMfAVkM-T9cyrjGY_Sf4T';

UPDATE incidents
SET
	description = 'El 20 de abril de 2026, una cuenta de foro identificada como [Mod] Tanaka afirmó haber publicado datos atribuidos a FarmaPatria. Las fuentes públicas disponibles registran el reclamo de foro, pero no sostienen de forma verificable los detalles previos sobre noviembre de 2024 ni una API expuesta en GitHub. El alcance y la autenticidad del material permanecen sin confirmar.',
	updated_at = now()
WHERE id = 'fHn-CfDb6wWFj3ftxdkNJ';

UPDATE incidents
SET
	description = 'El 15 de abril de 2026, el alias anonmoose fue asociado a una republicación o reclamo relacionado con datos de IVOO Electronics. Existen reportes públicos sobre datos de IVOO ofrecidos en foros, pero no se encontró fuente accesible que confirme que anonmoose fuera el intruso original ni que Chucky haya sido el primer publicador. El alcance exacto permanece no verificado.',
	updated_at = now()
WHERE id = '7kusJF8Bj2OB79vQzvp0C';

UPDATE incidents
SET
	description = 'El 2 de octubre de 2025, el alias mainstr publicó en LeakBase un reclamo de venta de acceso o respaldo de 700 GB atribuido a Global C&D Venezuela. El dominio globalcyd.com corresponde a una entidad real, pero no hay confirmación independiente de la intrusión ni del contenido ofrecido.',
	updated_at = now()
WHERE id = 'jr4NG9Dk04Oo_y8xqlwYr';

UPDATE incidents
SET
	description = 'El 6 de octubre de 2024, un actor que operaba con el alias @yefrey_so afirmó haber obtenido acceso no autorizado a repositorios internos de código fuente del Ministerio del Poder Popular para Ciencia y Tecnología (MINCYT). El atacante publicó capturas de pantalla en X; el alcance total y la autenticidad del acceso no han sido confirmados por fuentes independientes.',
	updated_at = now()
WHERE id = 'iiwunlOOwoRd-OiN89pXM';

UPDATE incident_attackers
SET
	observed_summary = 'El reclamo oficial de ataque a INPSASEL fue confirmado por el Ministerio del Trabajo; la atribución específica al alias ctf proviene del registro de fuentes abiertas y permanece no verificada.',
	incident_role = 'suspected_actor',
	updated_at = now()
WHERE attacker_id = '-lx8m5Pcbb8IfC1Hall93';

UPDATE incident_attackers
SET
	incident_role = 'other',
	observed_summary = 'HackNotice y fuentes abiertas mencionan a cantpwn como líder o miembro de L4TAMFUCK3RS; el actor directo del reclamo es la etiqueta o grupo L4TAMFUCK3R$.',
	updated_at = now()
WHERE incident_id = 'banavih-dataset-sale-2026-06-23'
	AND attacker_id = 'DRewHfKimb6srsh64wlpg';

UPDATE incident_attackers
SET
	observed_summary = 'MDGhost afirmó haber comprometido o filtrado datos; la autenticidad y el alcance dependen de fuentes de foro y fuentes abiertas, no de confirmación forense pública.',
	updated_at = now()
WHERE attacker_id = '5HpL0rCOK2YkBXiKCBpk7';

UPDATE incident_attackers
SET
	observed_summary = 'BlackHexBrotherHood / BlackHex Brotherhood es una identidad o canal de Telegram observado en rastreadores de fuentes abiertas; el caso CPNB se conserva como reclamo no verificado, no como intrusión confirmada.',
	updated_at = now()
WHERE attacker_id = 'ezEMQqr4H6OKpploHQqxi';

UPDATE incident_attackers
SET
	observed_summary = 'SoftVoid aparece como alias asociado al ecosistema Chronus/Chronus Leaks; el reclamo contra Digitel depende de rastreadores de fuentes abiertas y permanece sin confirmación de la víctima.',
	updated_at = now()
WHERE attacker_id = 'avBoQzOzv50ddadOzrwCp';

UPDATE incident_attackers
SET
	observed_summary = 'Cuenta de foro identificada como [Mod] Tanaka; el reclamo de FarmaPatria es no confirmado y las fuentes disponibles no sostienen los detalles previos sobre API expuesta o fecha de 2024.',
	updated_at = now()
WHERE attacker_id = 'dLxOUSMLBhPz4XbJnI_QI';

UPDATE incident_attackers
SET
	observed_summary = 'anonmoose es un nombre de usuario de foro asociado a una republicación o reclamo de IVOO; no hay fuente pública que confirme que fuera el intruso original ni que otro actor llamado Chucky fuera el primer publicador.',
	updated_at = now()
WHERE attacker_id = 'UxwO4s-Q2WWejmSxwP4D9';

UPDATE incident_attackers
SET
	observed_summary = 'Kazu aparece en un reclamo rastreado sobre SINCOOP/SUNACOOP; los detalles de precio, tamaño y conteo exacto de registros no están confirmados por la fuente pública disponible.',
	updated_at = now()
WHERE attacker_id = 'eryz52rIpixXLbB9PqqLY';

UPDATE incident_attackers
SET
	observed_summary = 'Nombre de usuario de foro observado en un reclamo sobre Banco Plaza; no hay perfil público más amplio ni confirmación independiente de la explotación.',
	updated_at = now()
WHERE attacker_id = 'P1whjg18p5cg0c6wApQpK';

UPDATE incident_attackers
SET
	observed_summary = 'Nombre de usuario de foro que ofreció un supuesto acceso administrativo FortiOS a un banco venezolano no identificado; reclamo no confirmado.',
	updated_at = now()
WHERE attacker_id = 'Dnt-VD1wPFliQgxbZsvbv';

UPDATE incident_attackers
SET
	observed_summary = 'Nombre de usuario de foro observado en un reclamo de filtración de INCES; no hay perfil público más amplio confirmado.',
	updated_at = now()
WHERE attacker_id = 'wMHBk4ZJPZS-K0Xf_v0Xn';

UPDATE incident_attackers
SET
	observed_summary = 'Alias que ofreció un supuesto volcado de 360NET C.A. por 350 USDT; la autenticidad del volcado no está confirmada.',
	updated_at = now()
WHERE attacker_id = 'lXW0YnoYYfvt313tdGK_J';

UPDATE incident_attackers
SET
	observed_summary = 'El alias @yefrey_so afirmó tener acceso y publicó capturas; el alcance real no está confirmado.',
	updated_at = now()
WHERE attacker_id = 'PK6nehW4a9v8orQ3_MTNw';

-- Add missing evidence rows for retained records that had public corroboration but no stored source.
INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	created_at,
	updated_at
) VALUES
	(
		'audit-src-blackhex-vecert-20260704',
		'navzYsYJHxV_TTY4S-w4H',
		1,
		'https://analyzer.vecert.io/graph_actor?actor=BlackHexBrotherHood',
		'VECERT graph actor: BlackHexBrotherHood',
		'VECERT',
		'security_research',
		'attribution',
		'medium',
		'["BlackHexBrotherHood actor page references one tracked CPNB Venezuela post dated 2026-04-09"]'::jsonb,
		'en',
		now(),
		now()
	),
	(
		'audit-src-blackhex-telegram-20260704',
		'navzYsYJHxV_TTY4S-w4H',
		2,
		'https://t.me/BlackHexBrotherHood',
		'BlackHex Brotherhood Telegram channel',
		'Telegram',
		'social_media',
		'context',
		'low',
		'["Public channel identity exists; content remains actor-controlled and unverified"]'::jsonb,
		'en',
		now(),
		now()
	),
	(
		'audit-src-softvoid-vecert-20260704',
		'FRlHWHDvBLzUZAaLbA3sY',
		1,
		'https://analyzer.vecert.io/graph_actor?actor=SoftVoid',
		'VECERT graph actor: SoftVoid',
		'VECERT',
		'security_research',
		'attribution',
		'medium',
		'["SoftVoid actor page references Venezuela Digitel post dated 2025-11-27"]'::jsonb,
		'en',
		now(),
		now()
	),
	(
		'audit-src-softvoid-seguinfo-20260704',
		'FRlHWHDvBLzUZAaLbA3sY',
		2,
		'https://blog.segu-info.com.ar/2026/03/chronus-team-actor-activo-en-america.html',
		'Chronus Team, actor activo en America Latina y Argentina',
		'Segu-Info',
		'security_research',
		'context',
		'medium',
		'["SoftVoid is listed as an alias associated with the Chronus Team ecosystem"]'::jsonb,
		'es',
		now(),
		now()
	),
	(
		'audit-src-injectioninferno2-telemetr-20260704',
		'kMGh37ZdiL6cghZ-FYP0u',
		1,
		'https://telemetr.io/es/channels/2443211983-leadsandleaks1/posts',
		'Leads and Leaks Telegram mirror posts',
		'Telemetr.io',
		'archive',
		'primary',
		'medium',
		'["Telemetr mirror shows BASE DE DATOS DE VENEZUELA 2026 catalog and contact @injectioninferno2"]'::jsonb,
		'es',
		now(),
		now()
	),
	(
		'audit-src-mdghost-vecert-20260704',
		'sHT52nWrOjrrm_Y6wGYHT',
		4,
		'https://x.com/VECERTRadar/status/2054581131333488818',
		'VECERT Radar post on MDGhost / Credicard claim',
		'VECERT Radar (X)',
		'social_media',
		'corroborating',
		'medium',
		'["OSINT post attributes the Credicard claim to MDGhost"]'::jsonb,
		'es',
		now(),
		now()
	),
	(
		'audit-src-omoikane-vecert-20260704',
		'3UxDQPLI0ZjHhmId6QvN6',
		2,
		'https://x.com/VECERTRadar/status/2020498206178599196',
		'VECERT Radar post on Omoikane / Banco Plaza claim',
		'VECERT Radar (X)',
		'social_media',
		'corroborating',
		'medium',
		'["OSINT post attributes the Banco Plaza claim to Omoikane"]'::jsonb,
		'es',
		now(),
		now()
	)
ON CONFLICT (id) DO NOTHING;

COMMIT;
