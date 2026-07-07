-- Split the 2017-08-07 The Binary Guardians aggregate defacement record into
-- per-victim incident records.
--
-- Research result:
-- - Public sources support about 40 affected sites, but no public source found
--   a complete list of all 40 domains.
-- - This script creates one incident only for named targets with public source
--   support. Targets supported only by uncorroborated user observations are
--   intentionally left out.
-- - No public source found a confirmed second cyber actor. Operation David is
--   campaign context; Reuters/IBTimes reporting says The Binary Guardians
--   supported it but were not part of it or in direct contact with the military
--   groups.

BEGIN;

CREATE TEMP TABLE _tbguardians_targets (
	id text PRIMARY KEY,
	victim_id text NOT NULL,
	victim_name text NOT NULL,
	website_url text,
	domain text,
	sector text,
	industry text,
	organization_type text,
	title text NOT NULL,
	description text NOT NULL,
	impact_level text NOT NULL,
	incident_status text NOT NULL,
	verification_status text NOT NULL,
	has_official_statement boolean NOT NULL,
	strongest_source_url text NOT NULL,
	observed_domain_note text NOT NULL,
	source_codes text[] NOT NULL
) ON COMMIT DROP;

CREATE TEMP TABLE _tbguardians_victims (
	id text PRIMARY KEY,
	name text NOT NULL,
	website_url text,
	domain text,
	entity_sector text,
	industry text,
	organization_type text
) ON COMMIT DROP;

CREATE TEMP TABLE _tbguardians_source_templates (
	code text PRIMARY KEY,
	sort_order integer NOT NULL,
	url text NOT NULL,
	title text NOT NULL,
	publisher_name text NOT NULL,
	published_at date,
	source_category text NOT NULL,
	evidence_purpose text NOT NULL,
	confidence_level text NOT NULL,
	supported_claims jsonb NOT NULL,
	language text NOT NULL,
	uncertainty_explanation text,
	relevance_explanation text
) ON COMMIT DROP;

INSERT INTO _tbguardians_victims (
	id,
	name,
	website_url,
	domain,
	entity_sector,
	industry,
	organization_type
)
VALUES
	('victim-gobierno-en-linea-ve', 'Portal Gobierno en Línea de Venezuela', 'http://www.gobiernoenlinea.gob.ve/', 'gobiernoenlinea.gob.ve', 'government', 'e_government_portal', 'government'),
	('victim-cencoex-ve', 'Centro Nacional de Comercio Exterior (CENCOEX)', 'http://www.cencoex.gob.ve/', 'cencoex.gob.ve', 'government', 'foreign_exchange_administration', 'government'),
	('victim-fona-ve', 'Fondo Nacional Antidrogas (FONA)', 'https://www.fona.gob.ve/', 'fona.gob.ve', 'government', 'public_safety_administration', 'government'),
	('victim-viceministerio-africa-ve', 'Viceministerio para África (MPPRE)', 'http://www.viceministerioparaafrica.gob.ve/', 'viceministerioparaafrica.gob.ve', 'government', 'foreign_affairs', 'government'),
	('victim-ciara-ve', 'Fundación de Capacitación e Innovación para Apoyar la Revolución Agraria (CIARA)', 'http://www.ciara.gov.ve/', 'ciara.gov.ve', 'government', 'agricultural_development', 'government'),
	('victim-directv-ve', 'DIRECTV Venezuela', 'http://www.directv.com.ve/', 'directv.com.ve', 'communication_services', 'media_distribution', 'private'),
	('victim-despegar-ve', 'Despegar Venezuela', 'http://www.despegar.com.ve/', 'despegar.com.ve', 'consumer_discretionary', 'online_travel_services', 'private'),
	('victim-mercadolibre-ve', 'Mercado Libre Venezuela', 'http://www.mercadolibre.com.ve/', 'mercadolibre.com.ve', 'consumer_discretionary', 'online_marketplace', 'private'),
	('victim-bancaribe-ve', 'Bancaribe', 'https://www.bancaribe.com.ve/', 'bancaribe.com.ve', 'financials', 'banking', 'private');

INSERT INTO victims (
	id,
	name,
	website_url,
	domain,
	entity_sector,
	industry,
	organization_type,
	social_links
)
SELECT
	id,
	name,
	website_url,
	domain,
	entity_sector::victim_sector,
	industry,
	organization_type::organization_type,
	'[]'::jsonb
FROM _tbguardians_victims
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO _tbguardians_source_templates (
	code,
	sort_order,
	url,
	title,
	publisher_name,
	published_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
)
VALUES
	(
		'elpitazo',
		10,
		'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/',
		'Hackean al menos 25 paginas webs y llaman a protestar',
		'El Pitazo',
		'2017-08-07',
		'media_report',
		'corroborating',
		'high',
		'["2017-08-07", "The Binary Guardians", "25 paginas afectadas", "lista de victimas", "mensaje Nuestra lucha es digital", "tweet de Asamblea Nacional"]'::jsonb,
		'es',
		NULL,
		'Lista publica de 25 paginas afectadas; incluye el mensaje del actor y el reporte de la Asamblea Nacional sobre su propio sitio.'
	),
	(
		'itprojects',
		20,
		'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web',
		'Venezuela: hacktivistas en desobediencia civil electronica realizan ataque masivo a portales WEB',
		'IT Projects',
		'2017-08-07',
		'security_research',
		'corroborating',
		'medium',
		'["2017-08-07", "The Binary Guardians", "deface", "lista parcial de dominios", "mas de 30 portales"]'::jsonb,
		'es',
		'Fuente tecnica secundaria. Conserva dominios concretos, pero no reemplaza una captura archivada o confirmacion directa de cada victima.',
		'Lista parcial con dominios exactos afectados por la campana de The Binary Guardians.'
	),
	(
		'efe-economista',
		30,
		'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html',
		'"Hackean" webs de poderes publicos en Venezuela y llaman a protestar',
		'El Economista (EFE)',
		'2017-08-07',
		'media_report',
		'corroborating',
		'high',
		'["2017-08-07", "The Binary Guardians", "CNE", "TSJ", "Asamblea Nacional", "CANTV", "CONATEL", "Presidencia", "Gobierno en linea", "IVSS", "INTT", "CICPC", "PNB", "Ejercito", "Armada", "SAIME", "CENCOEX"]'::jsonb,
		'es',
		NULL,
		'Cable EFE con lista de instituciones afectadas y verificacion periodistica de que la mayoria de las paginas fueron pirateadas o no cargaban.'
	),
	(
		'latimes-bbc',
		40,
		'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808',
		'Un ciberataque en protesta contra el gobierno de Maduro afecta al menos a 40 instituciones de Venezuela',
		'Los Angeles Times / BBC Mundo',
		'2017-08-08',
		'media_report',
		'corroborating',
		'high',
		'["2017-08-07", "al menos 40 instituciones", "CNE", "TSJ", "CICPC", "PNB", "Ejercito", "Armada", "SAIME", "CENCOEX", "sitios aun fuera de linea"]'::jsonb,
		'es',
		NULL,
		'Reedicion de BBC Mundo que nombra objetivos concretos y reporta que CENCOEX y Policia Nacional seguian fuera de linea.'
	),
	(
		'14ymedio-efe',
		45,
		'https://www.14ymedio.com/internacional/piratas-hackean-oficiales-protestar-maduro_1_1056947.html',
		'Piratas "hackean" webs oficiales y piden protestar contra Maduro',
		'14ymedio (EFE)',
		'2017-08-07',
		'media_report',
		'corroborating',
		'high',
		'["2017-08-07", "The Binary Guardians", "CNE", "TSJ", "Asamblea Nacional", "CANTV", "CONATEL", "Presidencia", "Gobierno en linea", "Seguro Social", "INTT", "CICPC", "PNB", "Ejercito", "Armada", "SAIME", "control de divisas"]'::jsonb,
		'es',
		NULL,
		'Cable EFE con lista de instituciones y nota de que la mayoria de paginas fueron bloqueadas o no cargaban por completo.'
	),
	(
		'runrun',
		50,
		'https://runrun.es/nacional/320667/grupo-de-hackers-tumban-varias-paginas-web-venezolanas-publicas-y-privadas-en-protesta/',
		'Grupo de hackers tumban varias paginas web venezolanas publicas y privadas en protesta',
		'Runrun.es',
		'2017-08-07',
		'media_report',
		'corroborating',
		'medium',
		'["2017-08-07", "The Binary Guardians", "TSJ", "CNE", "Asamblea Nacional", "Movistar", "Digitel", "CANTV", "Mercado Libre", "Farmatodo", "Despegar", "paginas caidas"]'::jsonb,
		'es',
		'La fuente cita reporte social de Fran Monroy sobre paginas caidas; no prueba por si sola defacement visible de cada dominio.',
		'Corrobora objetivos publicos y privados que estuvieron caidos durante la campana.'
	),
	(
		'ibtimes',
		60,
		'https://www.ibtimes.co.uk/our-struggle-digital-hackers-open-about-attacks-venezuelan-government-websites-1634050',
		'''Our struggle is digital'' - Hackers open up about attacks on Venezuelan government websites',
		'IBTimes UK',
		'2017-08-08',
		'media_report',
		'attribution',
		'high',
		'["The Binary Guardians", "roughly 40 websites", "government", "Supreme Court", "legislature", "DirecTV", "Digitel", "defacements", "no direct contact with military groups"]'::jsonb,
		'en',
		NULL,
		'Entrevista y reporte en ingles que contextualiza la atribucion, el tipo de ataque y la falta de contacto directo con grupos militares.'
	),
	(
		'freedomhouse',
		70,
		'https://freedomhouse.org/country/venezuela/freedom-net/2018',
		'Venezuela: Freedom on the Net 2018 Country Report',
		'Freedom House',
		'2018-01-01',
		'security_research',
		'context',
		'high',
		'["The Binary Guardians", "at least 40 government websites", "CNE", "TSJ", "SAIME", "CICPC", "PNB", "Army", "Navy"]'::jsonb,
		'en',
		'Informe secundario anual; util para corroboracion contextual, no para detalles tecnicos por dominio.',
		'Resume la campana y nombra instituciones publicas afectadas.'
	),
	(
		'alba-cantv',
		80,
		'https://albaciudad.org/2017/08/red-de-telecomunicaciones-del-estado-registro-tres-ataques-simultaneos-de-extrema-gravedad/',
		'Red de telecomunicaciones del Estado registro tres ataques simultaneos de extrema gravedad',
		'Alba Ciudad / VTV',
		'2017-08-10',
		'official_statement',
		'impact',
		'medium',
		'["NIC.ve", "CONATEL", "DNS", "dominios .ve", "redireccion de paginas oficiales", "The Binary Guardians", "Movilnet", "CANTV"]'::jsonb,
		'es',
		'Fuente gubernamental; atribuye el ataque a sabotaje desde el extranjero, pero no identifica publicamente un segundo actor tecnico.',
		'Declaracion del presidente de CANTV sobre ataque a NIC.ve/DNS y redireccion de paginas oficiales.'
	),
	(
		'securityweek-afp',
		90,
		'https://www.securityweek.com/cyberattack-leaves-millions-without-mobile-phone-service-venezuela/',
		'Cyberattack Leaves Millions Without Mobile Phone Service in Venezuela',
		'SecurityWeek (AFP)',
		'2017-08-11',
		'media_report',
		'impact',
		'medium',
		'["The Binary Guardians", "government websites", "Supreme Court", "National Assembly", "Movilnet GSM", "foreign agents allegation"]'::jsonb,
		'en',
		'La declaracion oficial citada se refiere sobre todo a Movilnet, fibra optica y conectividad; no debe usarse como prueba unica de defacement por dominio.',
		'Contextualiza la ola de ataques y la afectacion de Movilnet despues del defacement web.'
	),
	(
		'versionfinal-an',
		100,
		'https://diarioversionfinal.com/politica-dinero/hackeada-pagina-web-de-la-asamblea-nacional/',
		'Hackeada pagina web de la Asamblea Nacional',
		'Diario Version Final',
		'2017-08-07',
		'media_report',
		'primary',
		'high',
		'["Asamblea Nacional", "tweet oficial", "pagina web hackeada", "2017-08-07"]'::jsonb,
		'es',
		NULL,
		'Nota especifica sobre la Asamblea Nacional basada en el aviso de su cuenta oficial.'
	),
	(
		'maduradas',
		110,
		'https://maduradas.com/protesta-digital-hackearon-varias-paginas-web-del-gobierno-otra-vez-le-toco-al-cne/',
		'Protesta digital: Hackearon varias paginas web del gobierno; otra vez le toco al CNE',
		'Maduradas',
		'2017-08-07',
		'media_report',
		'corroborating',
		'medium',
		'["CNE", "CANTV", "Movilnet", "TSJ", "CICPC", "INCE", "INTT", "The Binary Guardians"]'::jsonb,
		'es',
		'Fuente secundaria con reportes sociales incrustados; INCE se normaliza como INCES cuando se usa con IT Projects.',
		'Corrobora sitios especificos reportados como hackeados durante la misma campana.'
	),
	(
		'reuters-straits',
		120,
		'https://www.straitstimes.com/world/americas/venezuela-launches-manhunt-for-leaders-of-attack-on-army-base',
		'Venezuela launches manhunt for leaders of attack on army base',
		'The Straits Times (Reuters)',
		'2017-08-08',
		'media_report',
		'attribution',
		'high',
		'["The Binary Guardians", "about 40 state websites", "CNE", "not part of Operation David", "supported Operation David"]'::jsonb,
		'en',
		NULL,
		'Reuterizacion publica que respalda el volumen de la campana y la ausencia de afiliacion directa con Operation David.'
	);

INSERT INTO _tbguardians_targets (
	id,
	victim_id,
	victim_name,
	website_url,
	domain,
	sector,
	industry,
	organization_type,
	title,
	description,
	impact_level,
	incident_status,
	verification_status,
	has_official_statement,
	strongest_source_url,
	observed_domain_note,
	source_codes
)
VALUES
	('tbguardians-cne-2017-08-07', 'f3L78NGkVQxlk0uei7ER6', 'Consejo Nacional Electoral (CNE)', 'https://www.cne.gob.ve', 'cne.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians defacea el sitio del Consejo Nacional Electoral (CNE) en la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, The Binary Guardians volvio a afectar el sitio del Consejo Nacional Electoral como parte de una campana de defacement y redireccion DNS contra portales .ve. Fuentes publicas indican que la pagina del CNE mostro un panfleto de apoyo a la Operacion David y un video de El Gran Dictador; un vocero del CNE confirmo a BBC Mundo que el sitio habia sido hackeado y fue restablecido pasado el mediodia. No hay evidencia publica de exfiltracion de datos.', 'medium', 'resolved', 'verified', true, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Fuentes mencionan cne.gob.ve y cne.gov.ve; el perfil canonico conserva cne.gob.ve.', ARRAY['elpitazo','itprojects','latimes-bbc','reuters-straits','alba-cantv','freedomhouse','maduradas']),
	('tbguardians-tsj-2017-08-07', 'h0dl0C5sTEgVFGx8-aebJ', 'Tribunal Supremo de Justicia (TSJ)', 'http://www.tsj.gob.ve/', 'tsj.gob.ve', 'government', 'justice_system', 'government', 'The Binary Guardians defacea el sitio del Tribunal Supremo de Justicia (TSJ) en la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, el sitio del Tribunal Supremo de Justicia fue nombrado por medios y fuentes tecnicas como uno de los portales afectados por The Binary Guardians. Las paginas alteradas mostraron mensajes antigubernamentales, referencias a la Operacion David y el discurso de El Gran Dictador. No hay evidencia publica de robo de datos o compromiso de sistemas judiciales internos.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: tsj.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse','runrun','ibtimes']),
	('tbguardians-asamblea-nacional-2017-08-07', 'TL5p0R1i72Z_Qg3xMGcH1', 'Asamblea Nacional de Venezuela', 'http://www.asambleanacional.gob.ve', 'asambleanacional.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians defacea el sitio de la Asamblea Nacional de Venezuela en la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, la Asamblea Nacional informo en su cuenta oficial que su pagina web habia sido hackeada. El sitio tambien aparece en listas publicas y tecnicas de objetivos afectados por The Binary Guardians durante la campana vinculada al mensaje de la Operacion David. No hay evidencia publica de exfiltracion de datos.', 'medium', 'resolved', 'verified', true, 'https://diarioversionfinal.com/politica-dinero/hackeada-pagina-web-de-la-asamblea-nacional/', 'Dominio observado: asambleanacional.gob.ve.', ARRAY['versionfinal-an','elpitazo','itprojects','efe-economista','runrun','ibtimes']),
	('tbguardians-cantv-2017-08-07', 'FVGGJNz-QZJ5VuDrtc8p7', 'Compania Anonima Nacional Telefonos de Venezuela (CANTV)', 'https://www.cantv.com.ve', 'cantv.com.ve', 'communication_services', 'diversified_telecommunication_services', 'state_owned', 'The Binary Guardians defacea o redirige el portal de CANTV durante la campana contra dominios .ve', 'El 7 de agosto de 2017, CANTV fue nombrada por EFE, El Pitazo, Runrun.es e IT Projects entre los portales afectados por The Binary Guardians. Dias despues, el presidente de CANTV describio publicamente un ataque contra NIC.ve/DNS que redirigio multiples paginas oficiales .ve. No hay evidencia publica de exfiltracion de datos del operador.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: cantv.com.ve.', ARRAY['elpitazo','itprojects','efe-economista','runrun','alba-cantv']),
	('tbguardians-conatel-2017-08-07', 'LHAipQYsd-kNmOnHmQA-Q', 'Comision Nacional de Telecomunicaciones (CONATEL)', 'http://www.conatel.gob.ve', 'conatel.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians afecta el portal de CONATEL durante la campana contra dominios .ve', 'El 7 de agosto de 2017, CONATEL fue nombrada como objetivo afectado en fuentes EFE/El Pitazo y aparece en la lista tecnica de IT Projects. La relevancia de CONATEL es adicional porque NIC.ve, descrita por CANTV como blanco del ataque DNS, depende de ese regulador. No hay evidencia publica de exfiltracion.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: conatel.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','alba-cantv']),
	('tbguardians-presidencia-2017-08-07', 'bEQ_REWa0dSv__iwyjamI', 'Presidencia de la Republica Bolivariana de Venezuela', 'http://presidencia.gob.ve', 'presidencia.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians afecta el portal de la Presidencia de Venezuela durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, el portal de la Presidencia de la Republica fue nombrado por EFE/El Pitazo y aparece como presidencia.gob.ve en la lista tecnica de IT Projects. IBTimes reporto que el sitio presidencial habia sido restaurado mas tarde ese dia. No hay evidencia publica de exfiltracion.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: presidencia.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','ibtimes']),
	('tbguardians-gobierno-en-linea-2017-08-07', 'victim-gobierno-en-linea-ve', 'Portal Gobierno en Linea de Venezuela', 'http://www.gobiernoenlinea.gob.ve/', 'gobiernoenlinea.gob.ve', 'government', 'e_government_portal', 'government', 'The Binary Guardians afecta el portal Gobierno en Linea durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, el portal Gobierno en Linea fue nombrado por EFE/El Pitazo y aparece con dominio exacto gobiernoenlinea.gob.ve en la lista tecnica de IT Projects. BBC tambien enlazo el sitio gubernamental venezolano en su cobertura del ataque. No hay evidencia publica de exfiltracion.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: gobiernoenlinea.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista']),
	('tbguardians-ivss-2017-08-07', 'oUnmuwyjzTRH5d9ngJ7Xm', 'Instituto Venezolano de los Seguros Sociales (IVSS)', 'http://www.ivss.gob.ve/', 'ivss.gob.ve', 'government', 'Seguridad social / Administracion publica', 'government', 'The Binary Guardians afecta el portal del Instituto Venezolano de los Seguros Sociales (IVSS)', 'El 7 de agosto de 2017, fuentes EFE/El Pitazo nombraron al Seguro Social o IVSS entre los sitios afectados por The Binary Guardians. IT Projects conserva el dominio IVSS.GOB.VE en su lista parcial. No se encontro confirmacion directa del IVSS ni evidencia de exfiltracion.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado por fuentes: ivss.gob.ve; algunas notas lo describen como Seguro Social.', ARRAY['elpitazo','itprojects','efe-economista','14ymedio-efe']),
	('tbguardians-intt-2017-08-07', 'gV8j37GmTrNkbqWeBUvQu', 'Instituto Nacional de Transporte Terrestre (INTT)', 'https://www.intt.gob.ve/', 'intt.gob.ve', 'government', 'transportation_regulation', 'government', 'The Binary Guardians afecta el portal del Instituto Nacional de Transporte Terrestre (INTT)', 'El 7 de agosto de 2017, EFE/El Pitazo nombraron al instituto de transporte o INTT entre los sitios afectados por The Binary Guardians. IT Projects y Maduradas tambien listan INTT.GOB.VE entre las paginas alcanzadas. No hay evidencia publica de exfiltracion.', 'medium', 'resolved', 'verified', false, 'https://www.eleconomista.net/actualidad/Hackean-webs-de-poderes-publicos-en-Venezuela-y-llaman-a-protestar-20170807-0017.html', 'Dominio observado: intt.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','14ymedio-efe','maduradas']),
	('tbguardians-saime-2017-08-07', 'J8_WT9sejQ85NZ9O6hKBe', 'Servicio Administrativo de Identificacion, Migracion y Extranjeria (SAIME)', 'https://www.saime.gob.ve/', 'saime.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians afecta el portal del SAIME durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, el SAIME fue nombrado por EFE/El Pitazo, BBC Mundo/Los Angeles Times, Freedom House e IT Projects como uno de los objetivos afectados. Las fuentes describen defacement o redireccion de paginas con mensajes politicos; no hay evidencia de exfiltracion de datos migratorios o de identidad.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado: saime.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse']),
	('tbguardians-cicpc-2017-08-07', 'C0zexlGE9QAPp3Ctkr8Ig', 'Cuerpo de Investigaciones Cientificas, Penales y Criminalisticas (CICPC)', 'https://www.cicpc.gob.ve/', 'cicpc.gob.ve', 'government', 'law_enforcement', 'government', 'The Binary Guardians afecta el portal del CICPC durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, CICPC o la policia cientifica fue nombrada por EFE, BBC Mundo, El Pitazo, IT Projects y Freedom House entre los portales afectados por The Binary Guardians. No hay evidencia publica de exfiltracion ni de compromiso de sistemas policiales internos.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado: cicpc.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse','maduradas']),
	('tbguardians-pnb-2017-08-07', 'mqmuzIMH8fKamBU270Y8X', 'Cuerpo de Policia Nacional Bolivariana (CPNB)', 'https://www.cpnb.com.ve/', 'policianacional.gob.ve', 'government', 'law_enforcement', 'government', 'The Binary Guardians afecta el sitio de la Policia Nacional Bolivariana durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, la Policia Nacional o PNB fue nombrada por EFE, BBC Mundo, El Pitazo, IT Projects y Freedom House como sitio afectado por The Binary Guardians. BBC Mundo reporto que el sitio de la Policia Nacional seguia fuera de linea. El perfil institucional actual se mantiene como CPNB, mientras este registro conserva el dominio observado policianacional.gob.ve.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado historico: policianacional.gob.ve; perfil canonico actual: cpnb.com.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse']),
	('tbguardians-ejercito-2017-08-07', 'c2QM7sWXwHm4e3ZSzeeMW', 'Ejercito Bolivariano (EB)', 'https://www.ejercito.mil.ve/', 'ejercito.mil.ve', 'government', 'military_defense', 'government', 'The Binary Guardians afecta el portal del Ejercito Bolivariano durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, el Ejercito fue nombrado por EFE/BBC Mundo, El Pitazo, IT Projects y Freedom House como uno de los sitios militares afectados por The Binary Guardians. No hay evidencia publica de exfiltracion o compromiso de redes militares internas.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado: ejercito.mil.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse']),
	('tbguardians-armada-2017-08-07', 'T_tRxcmrwVj84ZFTbSbIJ', 'Armada Bolivariana (AB)', 'https://www.armada.mil.ve/', 'armada.mil.ve', 'government', 'military_defense', 'government', 'The Binary Guardians afecta el portal de la Armada Bolivariana durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, la Armada fue nombrada por EFE/BBC Mundo, El Pitazo, IT Projects y Freedom House como uno de los sitios militares afectados por The Binary Guardians. BBC en ingles tambien nombro a la marina venezolana. No hay evidencia publica de exfiltracion o compromiso de sistemas navales internos.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado: armada.mil.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc','freedomhouse']),
	('tbguardians-cencoex-2017-08-07', 'victim-cencoex-ve', 'Centro Nacional de Comercio Exterior (CENCOEX)', 'http://www.cencoex.gob.ve/', 'cencoex.gob.ve', 'government', 'foreign_exchange_administration', 'government', 'The Binary Guardians afecta el portal de CENCOEX durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, CENCOEX fue nombrado por EFE/BBC Mundo, El Pitazo e IT Projects como uno de los portales afectados. BBC Mundo reporto que CENCOEX seguia fuera de linea mientras otros sitios ya habian sido restablecidos. No hay evidencia publica de exfiltracion o alteracion de sistemas cambiarios internos.', 'medium', 'resolved', 'verified', false, 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808', 'Dominio observado: cencoex.gob.ve.', ARRAY['elpitazo','itprojects','efe-economista','latimes-bbc']),
	('tbguardians-fona-2017-08-07', 'victim-fona-ve', 'Fondo Nacional Antidrogas (FONA)', 'https://www.fona.gob.ve/', 'fona.gob.ve', 'government', 'public_safety_administration', 'government', 'The Binary Guardians afecta el portal del Fondo Nacional Antidrogas (FONA)', 'El 7 de agosto de 2017, El Pitazo incluyo a FONA en su lista de al menos 25 paginas victimas del ataque y IT Projects conservo el dominio FONA.GOB.VE en su lista parcial de portales afectados. No se encontro una fuente oficial o captura archivada directa del sitio, por lo que el registro se conserva con verificacion parcial.', 'low', 'resolved', 'partially_verified', false, 'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/', 'Dominio observado: fona.gob.ve.', ARRAY['elpitazo','itprojects']),
	('tbguardians-caracas-2017-08-07', 'zNi3V1xIVQN5mbxPvLq87', 'Alcaldia del Municipio Bolivariano Libertador de Caracas', 'https://www.caracas.gob.ve', 'caracas.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians afecta el portal Gobierno de Caracas durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, El Pitazo listo Gobierno de Caracas entre las paginas victimas del ataque y IT Projects conservo el dominio caracas.gob.ve en su lista parcial. No se encontro confirmacion directa de la alcaldia ni una captura archivada, por lo que se registra como afectacion parcialmente verificada del portal publico.', 'low', 'resolved', 'partially_verified', false, 'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/', 'La fuente dice Gobierno de Caracas; se vincula al perfil Alcaldia del Municipio Bolivariano Libertador de Caracas por el dominio caracas.gob.ve.', ARRAY['elpitazo','itprojects']),
	('tbguardians-viceministerio-africa-2017-08-07', 'victim-viceministerio-africa-ve', 'Viceministerio para Africa (MPPRE)', 'http://www.viceministerioparaafrica.gob.ve/', 'viceministerioparaafrica.gob.ve', 'government', 'foreign_affairs', 'government', 'The Binary Guardians afecta el portal del Viceministerio para Africa durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, El Pitazo incluyo al Viceministerio para Africa entre las paginas victimas del ataque y IT Projects conservo el dominio viceministerioparaafrica.gob.ve. No se encontro confirmacion directa del MPPRE ni captura archivada publica, por lo que se registra como parcialmente verificado.', 'low', 'resolved', 'partially_verified', false, 'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/', 'Dominio observado: viceministerioparaafrica.gob.ve.', ARRAY['elpitazo','itprojects']),
	('tbguardians-inpsasel-2017-08-07', 'Sjvd9s2mHj9v3J_mRg6_l', 'Instituto Nacional de Prevencion, Salud y Seguridad Laborales (INPSASEL)', 'http://www.inpsasel.gob.ve/', 'inpsasel.gob.ve', 'government', 'government_agencies', 'government', 'The Binary Guardians afecta el portal de INPSASEL durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, El Pitazo listo Inpsaasel entre las paginas victimas del ataque, una grafia que se normaliza como INPSASEL porque IT Projects lista el dominio inpsasel.gob.ve. No se encontro confirmacion directa del organismo ni captura archivada del sitio.', 'low', 'resolved', 'partially_verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'El Pitazo escribe Inpsaasel; el dominio observado por IT Projects es inpsasel.gob.ve.', ARRAY['elpitazo','itprojects']),
	('tbguardians-movilnet-web-2017-08-07', 'nsJiYI-lxx-kfwdxrrbMA', 'Telecomunicaciones Movilnet, C.A.', 'https://www.movilnet.com.ve/sitio/', 'movilnet.com.ve', 'communication_services', 'wireless_communication_services', 'state_owned', 'The Binary Guardians afecta el portal de Movilnet durante la campana web del 7 de agosto de 2017', 'El 7 de agosto de 2017, Movilnet fue nombrada por El Pitazo, IT Projects y Runrun.es entre las paginas afectadas o caidas durante la campana de The Binary Guardians. Este registro documenta la afectacion del portal web movilnet.com.ve y se mantiene separado del incidente posterior de interrupcion GSM/fibra que dejo sin servicio movil a millones de usuarios.', 'medium', 'resolved', 'verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Dominio observado: movilnet.com.ve. Separar de la interrupcion GSM/fibra del 9-10 de agosto de 2017.', ARRAY['elpitazo','itprojects','runrun','securityweek-afp','alba-cantv','maduradas']),
	('tbguardians-digitel-web-2017-08-07', 'R_fi0hE68_yYshYMo0er0', 'Corporacion Digitel C.A.', 'https://www.digitel.com.ve/', 'digitel.com.ve', 'communication_services', 'wireless_communication_services', 'private', 'The Binary Guardians afecta el portal de Digitel durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, Runrun.es cito al periodista Fran Monroy reportando a Digitel entre los sitios .ve caidos durante la campana. IBTimes, citando a Deutsche Welle, tambien reporto que el proveedor telefonico Digitel fue objetivo de los ciberataques. No se encontro confirmacion directa de la empresa ni captura archivada del sitio, por lo que se registra como parcialmente verificado y se describe como afectacion del portal publico, no como brecha de datos.', 'low', 'resolved', 'partially_verified', false, 'https://www.ibtimes.co.uk/our-struggle-digital-hackers-open-about-attacks-venezuelan-government-websites-1634050', 'Dominio inferido desde el perfil institucional: digitel.com.ve. Las fuentes nombran a Digitel como afectada/objetivo, pero no conservan captura directa del portal.', ARRAY['runrun','ibtimes']),
	('tbguardians-movistar-web-2017-08-07', 'knhyKBt3FtPw6esRqE88k', 'Movistar Venezuela', 'https://www.movistar.com.ve/', 'movistar.com.ve', 'communication_services', 'wireless_communication_services', 'private', 'The Binary Guardians afecta el portal de Movistar Venezuela durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, Runrun.es cito al periodista Fran Monroy reportando a Movistar entre los sitios caidos durante la campana contra paginas .ve. No se encontro confirmacion directa de la operadora, una segunda fuente periodistica independiente que nombre Movistar ni una captura archivada del sitio; se registra como afectacion parcialmente verificada y no como defacement confirmado.', 'low', 'resolved', 'partially_verified', false, 'https://runrun.es/nacional/320667/grupo-de-hackers-tumban-varias-paginas-web-venezolanas-publicas-y-privadas-en-protesta/', 'Dominio inferido desde el perfil institucional: movistar.com.ve. La fuente disponible habla de sitio caido, no de defacement confirmado.', ARRAY['runrun']),
	('tbguardians-directv-2017-08-07', 'victim-directv-ve', 'DIRECTV Venezuela', 'http://www.directv.com.ve/', 'directv.com.ve', 'communication_services', 'media_distribution', 'private', 'The Binary Guardians afecta el portal de DIRECTV Venezuela durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, DIRECTV fue nombrado por El Pitazo en la lista de paginas victimas del ataque y por IT Projects entre las empresas privadas incluidas en el deface. IBTimes tambien reporto que DirecTV fue objetivo de los ciberataques. No se encontro confirmacion directa de la empresa.', 'low', 'resolved', 'verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Dominio observado: directv.com.ve.', ARRAY['elpitazo','itprojects','ibtimes']),
	('tbguardians-despegar-2017-08-07', 'victim-despegar-ve', 'Despegar Venezuela', 'http://www.despegar.com.ve/', 'despegar.com.ve', 'consumer_discretionary', 'online_travel_services', 'private', 'The Binary Guardians afecta el portal de Despegar Venezuela durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, Despegar fue nombrado por Runrun.es como una de las paginas .ve caidas y aparece como despegar.com.ve en la lista tecnica de IT Projects. El Pitazo lo incluyo como Depegar.com.ve, probablemente por error tipografico. No se encontro confirmacion directa de la empresa.', 'low', 'resolved', 'verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'El Pitazo escribe Depegar.com.ve; se normaliza como despegar.com.ve por IT Projects y Runrun.es.', ARRAY['elpitazo','itprojects','runrun']),
	('tbguardians-mercadolibre-2017-08-07', 'victim-mercadolibre-ve', 'Mercado Libre Venezuela', 'http://www.mercadolibre.com.ve/', 'mercadolibre.com.ve', 'consumer_discretionary', 'online_marketplace', 'private', 'The Binary Guardians afecta el portal de Mercado Libre Venezuela durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, Mercado Libre fue nombrado por El Pitazo, Runrun.es e IT Projects entre las paginas afectadas o caidas durante la campana de The Binary Guardians. El registro distingue este episodio del ataque separado contra Mercado Libre reportado a finales de julio de 2017 y atribuido en otras fuentes a Anonymous Venezuela.', 'low', 'resolved', 'verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Dominio observado: mercadolibre.com.ve. No confundir con el ataque separado reportado el 28-29 de julio de 2017.', ARRAY['elpitazo','itprojects','runrun']),
	('tbguardians-farmatodo-2017-08-07', '0JYt4Yq-9KU2WwtE6TjMu', 'Farmatodo C.A.', 'https://www.farmatodo.com.ve/', 'farmatodo.com.ve', 'consumer_staples', 'pharmacy_retail', 'private', 'The Binary Guardians afecta el portal de Farmatodo durante la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, Farmatodo fue nombrada por El Pitazo, Runrun.es e IT Projects entre las paginas privadas afectadas o caidas durante la campana de The Binary Guardians. No se encontro confirmacion directa de la empresa ni evidencia de exfiltracion.', 'low', 'resolved', 'verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Dominio observado: farmatodo.com.ve.', ARRAY['elpitazo','itprojects','runrun']),
	('tbguardians-bancaribe-2017-08-07', 'victim-bancaribe-ve', 'Bancaribe', 'https://www.bancaribe.com.ve/', 'bancaribe.com.ve', 'financials', 'banking', 'private', 'The Binary Guardians lista a Bancaribe entre las paginas afectadas por la campana del 7 de agosto de 2017', 'El 7 de agosto de 2017, El Pitazo incluyo a Bancaribe en su lista de al menos 25 paginas victimas del ataque de The Binary Guardians. No se encontro una segunda fuente publica que nombre a Bancaribe, una captura archivada ni confirmacion del banco; se registra como afectacion parcialmente verificada.', 'low', 'resolved', 'partially_verified', false, 'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/', 'Dominio inferido para el perfil: bancaribe.com.ve. La fuente lista el nombre Bancaribe, no un dominio exacto.', ARRAY['elpitazo']),
	('tbguardians-ciara-2017-08-07', 'victim-ciara-ve', 'Fundacion de Capacitacion e Innovacion para Apoyar la Revolucion Agraria (CIARA)', 'http://www.ciara.gov.ve/', 'ciara.gov.ve', 'government', 'agricultural_development', 'government', 'The Binary Guardians lista el dominio CIARA entre los portales afectados por la campana del 7 de agosto de 2017', 'IT Projects conservo ciara.gov.ve en su lista parcial de dominios afectados por la campana de The Binary Guardians del 7 de agosto de 2017. No se encontro corroboracion independiente por nombre, confirmacion oficial ni captura archivada directa del sitio, por lo que se registra como parcialmente verificado.', 'low', 'resolved', 'partially_verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Dominio observado: ciara.gov.ve.', ARRAY['itprojects']),
	('tbguardians-inces-2017-08-07', 'weiUHsqgOjUm8F2iNwQQ6', 'Instituto Nacional de Capacitacion y Educacion Socialista (INCES)', 'https://inces.gob.ve', 'inces.gob.ve', 'education', 'technical_vocational_education', 'government', 'The Binary Guardians lista INCES/INCE entre los portales afectados por la campana del 7 de agosto de 2017', 'IT Projects conservo INCES.GOB.VE en su lista parcial de dominios afectados y Maduradas reporto INCE entre las paginas hackeadas durante la misma campana. Se normaliza como INCES, nombre institucional vigente. No se encontro confirmacion directa ni captura archivada, por lo que se conserva como parcialmente verificado.', 'low', 'resolved', 'partially_verified', false, 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', 'Maduradas escribe INCE; IT Projects lista inces.gob.ve.', ARRAY['itprojects','maduradas']);

INSERT INTO incidents (
	id,
	title,
	description,
	incident_type,
	impact_level,
	incident_status,
	verification_status
)
SELECT
	id,
	title,
	description,
	'defacement'::incident_type,
	impact_level::impact_level,
	incident_status::incident_status,
	verification_status::verification_status
FROM _tbguardians_targets
ON CONFLICT (id) DO UPDATE
SET
	title = EXCLUDED.title,
	description = EXCLUDED.description,
	incident_type = EXCLUDED.incident_type,
	impact_level = EXCLUDED.impact_level,
	incident_status = EXCLUDED.incident_status,
	verification_status = EXCLUDED.verification_status,
	updated_at = now();

INSERT INTO incident_date_summaries (
	incident_id,
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date
)
SELECT
	id,
	'2017-08-07'::date,
	'2017-08-07'::date,
	'2017-08-07'::date
FROM _tbguardians_targets
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
	updated_at = now();

DELETE FROM incident_chronology_events
WHERE incident_id IN (SELECT id FROM _tbguardians_targets);

INSERT INTO incident_chronology_events (
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type,
	description
)
SELECT
	id || '-event-1',
	id,
	1,
	'2017-08-07'::date,
	'compromise'::event_type,
	'The Binary Guardians afecta el portal publico de ' || victim_name || ' como parte de una campana de defacement/redireccion contra dominios .ve.'
FROM _tbguardians_targets
UNION ALL
SELECT
	id || '-event-2',
	id,
	2,
	'2017-08-07'::date,
	'claim'::event_type,
	'El grupo difunde el mensaje "Nuestra lucha es digital" y expresa apoyo a la Operacion David; fuentes Reuters/IBTimes indican que no formaba parte de la operacion militar.'
FROM _tbguardians_targets
UNION ALL
SELECT
	id || '-event-3',
	id,
	3,
	'2017-08-07'::date,
	'publication'::event_type,
	'Medios y fuentes tecnicas publican listas de sitios afectados, con distinto alcance: al menos 25, mas de 30 y cerca de 40 paginas.'
FROM _tbguardians_targets;

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	estimated_downtime_hours,
	financial_impact,
	financial_impact_currency,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	cve_ids,
	exposed_record_count,
	affected_person_count,
	victim_risk_rating,
	impact_description
)
SELECT
	id,
	false,
	false,
	true,
	NULL,
	NULL,
	NULL,
	'["public_website", "dns_resolution"]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	NULL,
	NULL,
	'unknown'::victim_risk_rating,
	'Defacement o redireccion visible del portal publico durante la campana de The Binary Guardians. No hay evidencia publica de exfiltracion, cifrado, perdida financiera o compromiso de sistemas internos. ' || observed_domain_note
FROM _tbguardians_targets
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	estimated_downtime_hours = EXCLUDED.estimated_downtime_hours,
	financial_impact = EXCLUDED.financial_impact,
	financial_impact_currency = EXCLUDED.financial_impact_currency,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
	cve_ids = EXCLUDED.cve_ids,
	exposed_record_count = EXCLUDED.exposed_record_count,
	affected_person_count = EXCLUDED.affected_person_count,
	victim_risk_rating = EXCLUDED.victim_risk_rating,
	impact_description = EXCLUDED.impact_description,
	updated_at = now();

INSERT INTO incident_verifications (
	incident_id,
	has_official_statement,
	strongest_source_url,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	verified_at,
	verified_by
)
SELECT
	id,
	has_official_statement,
	strongest_source_url,
	CASE
		WHEN verification_status = 'partially_verified' THEN
			'["segunda fuente publica independiente que nombre el dominio o victima", "captura archivada directa del sitio afectado", "confirmacion directa de la victima", "indicadores tecnicos del vector exacto"]'::jsonb
		ELSE
			'["captura archivada directa del sitio afectado", "indicadores tecnicos del vector exacto", "confirmacion directa de la victima cuando no existe declaracion oficial"]'::jsonb
	END,
	CASE
		WHEN verification_status = 'partially_verified' THEN
			'["La fuente disponible puede mezclar paginas defaceadas con paginas que no cargaban por volumen de trafico o por redireccion DNS.", "No se encontro lista publica completa de los cerca de 40 sitios; los conteos varian entre alrededor de 20, al menos 25, mas de 30 y cerca de 40."]'::jsonb
		ELSE
			'["No se encontro lista publica completa de los cerca de 40 sitios; los conteos varian entre alrededor de 20, al menos 25, mas de 30 y cerca de 40."]'::jsonb
	END,
	jsonb_build_array(
		'Revision 2026-07-06: registro individual creado al separar el incidente agregado khPW4DaVIexmfJva1lk48.',
		'La investigacion en espanol e ingles encontro soporte publico para este objetivo especifico, pero no una lista completa de los 40 sitios reclamados.',
		'No se encontro segundo actor confirmado. Operation David se conserva como contexto politico: Reuters/IBTimes reportan que The Binary Guardians la apoyaba, pero no era parte de ella ni tenia contacto directo con grupos militares.',
		'No se encontro evidencia publica de exfiltracion de datos; el impacto se limita al portal publico, defacement/redireccion y posible indisponibilidad temporal.'
	),
	now(),
	'codex'
FROM _tbguardians_targets
ON CONFLICT (incident_id) DO UPDATE
SET
	has_official_statement = EXCLUDED.has_official_statement,
	strongest_source_url = EXCLUDED.strongest_source_url,
	missing_evidence_items = EXCLUDED.missing_evidence_items,
	conflicting_evidence_items = EXCLUDED.conflicting_evidence_items,
	analyst_notes = EXCLUDED.analyst_notes,
	verified_at = EXCLUDED.verified_at,
	verified_by = EXCLUDED.verified_by,
	updated_at = now();

DELETE FROM incident_evidence_sources
WHERE incident_id IN (SELECT id FROM _tbguardians_targets);

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	archived_url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
)
SELECT
	target.id || '-source-' || row_number() OVER (
		PARTITION BY target.id
		ORDER BY source.sort_order, source.code
	),
	target.id,
	row_number() OVER (
		PARTITION BY target.id
		ORDER BY source.sort_order, source.code
	)::int,
	source.url,
	NULL,
	source.title,
	source.publisher_name,
	source.published_at,
	now(),
	source.source_category::source_category,
	source.evidence_purpose::evidence_purpose,
	source.confidence_level::confidence_level,
	source.supported_claims,
	source.language,
	source.uncertainty_explanation,
	source.relevance_explanation || ' Objetivo de este registro: ' || target.victim_name || ' (' || COALESCE(target.domain, 'sin dominio') || ').'
FROM _tbguardians_targets AS target
JOIN _tbguardians_source_templates AS source ON source.code = ANY(target.source_codes);

DELETE FROM incident_victims
WHERE incident_id IN (SELECT id FROM _tbguardians_targets);

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	website_url,
	domain,
	sector,
	industry,
	organization_type
)
SELECT
	id,
	victim_id,
	victim_name,
	website_url,
	domain,
	sector::victim_sector,
	industry,
	organization_type::organization_type
FROM _tbguardians_targets;

UPDATE incident_victims AS link
SET
	name = victim.name,
	updated_at = now()
FROM victims AS victim
WHERE link.incident_id IN (SELECT id FROM _tbguardians_targets)
	AND victim.id = link.victim_id;

DELETE FROM incident_attackers
WHERE incident_id IN (SELECT id FROM _tbguardians_targets);

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary,
	observed_malware_type,
	observed_malware_family,
	observed_variant,
	observed_attack_vector
)
SELECT
	id,
	'NHQeqoeN1h8ZQbNbr1rew',
	'The Binary Guardians',
	'[]'::jsonb,
	'claimed_actor'::incident_role,
	'The Binary Guardians reivindico o fue identificado publicamente como responsable de la campana de defacement/redireccion contra sitios venezolanos del 7 de agosto de 2017. No se encontro coactor tecnico confirmado; Operation David se conserva como contexto politico, no como atacante digital.',
	NULL,
	NULL,
	NULL,
	'defacement web / redireccion DNS'
FROM _tbguardians_targets;

DELETE FROM record_translations
WHERE record_id = 'khPW4DaVIexmfJva1lk48'
	OR record_id LIKE 'khPW4DaVIexmfJva1lk48:%';

DELETE FROM incidents
WHERE id = 'khPW4DaVIexmfJva1lk48';

DELETE FROM victims AS victim
WHERE victim.id = 'GmoO1Nk8XHA_LQRl8ai5K'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims AS link
		WHERE link.victim_id = victim.id
	);

COMMIT;
