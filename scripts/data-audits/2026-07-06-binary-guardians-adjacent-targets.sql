-- Add adjacent July/August 2017 records found during the follow-up search for
-- VTV, ANTV, Ministerio de Educacion and MUD.
--
-- Research result:
-- - VTV, ANTV and the Ministerio del Poder Popular para la Educacion
--   Universitaria, Ciencia y Tecnologia (MPPEUCT) have public support as
--   July 31, 2017 targets in the The Binary Guardians post-ANC activity.
-- - The basic-education ministry domain me.gob.ve was searched separately; no
--   reliable public source was found tying it to the July/August 2017 The
--   Binary Guardians incidents. The supported education target is MPPEUCT.
-- - MUD/Unidad Venezuela has public support for two separate website
--   defacements on July 28/29 and August 6, 2017, but no public source found
--   attributes those MUD incidents to The Binary Guardians.

BEGIN;

CREATE TEMP TABLE _adjacent_victims (
	id text PRIMARY KEY,
	name text NOT NULL,
	website_url text,
	domain text,
	entity_sector text,
	industry text,
	organization_type text
) ON COMMIT DROP;

CREATE TEMP TABLE _adjacent_targets (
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
	incident_type text NOT NULL,
	impact_level text NOT NULL,
	incident_status text NOT NULL,
	verification_status text NOT NULL,
	publicly_reported_at date,
	attacker_claimed_at date,
	primary_timeline_date date,
	has_official_statement boolean NOT NULL,
	strongest_source_url text NOT NULL,
	link_binary_guardians boolean NOT NULL,
	service_disrupted boolean NOT NULL,
	affected_system_types jsonb NOT NULL,
	impact_description text NOT NULL,
	missing_evidence_items jsonb NOT NULL,
	conflicting_evidence_items jsonb NOT NULL,
	analyst_notes jsonb NOT NULL,
	source_codes text[] NOT NULL
) ON COMMIT DROP;

CREATE TEMP TABLE _adjacent_source_templates (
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

CREATE TEMP TABLE _adjacent_events (
	id text PRIMARY KEY,
	incident_id text NOT NULL,
	sequence integer NOT NULL,
	occurred_at date,
	event_type text NOT NULL,
	description text NOT NULL
) ON COMMIT DROP;

INSERT INTO _adjacent_victims (
	id,
	name,
	website_url,
	domain,
	entity_sector,
	industry,
	organization_type
)
VALUES
	('hN2tZGXVItQW4XikNPQ9d', 'Corporación Venezolana de Televisión, C.A. (VTV)', 'https://www.vtv.gob.ve', 'vtv.gob.ve', 'communication_services', 'media', 'government'),
	('victim-antv-ve', 'Asamblea Nacional Televisión (ANTV)', 'http://www.antv.gob.ve/', 'antv.gob.ve', 'communication_services', 'legislative_media', 'government'),
	('victim-mppeuct-ve', 'Ministerio del Poder Popular para la Educación Universitaria, Ciencia y Tecnología (MPPEUCT)', 'http://www.mppeuct.gob.ve/', 'mppeuct.gob.ve', 'education', 'higher_education_and_science_policy', 'government'),
	('victim-mud-unidadvenezuela-ve', 'Mesa de la Unidad Democrática (MUD)', 'http://www.unidadvenezuela.org/', 'unidadvenezuela.org', 'other', 'political_coalition', 'unknown');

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
FROM _adjacent_victims
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO _adjacent_source_templates (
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
		'wral-cnn-20170731',
		10,
		'https://www.wral.com/archive/16851590/',
		'Este es el mensaje del grupo que hackeo al CNE en Venezuela',
		'WRAL / CNN Espanol',
		'2017-07-31',
		'media_report',
		'corroborating',
		'high',
		'["2017-07-31", "The Binary Guardians", "CNE", "VTV", "VTV fuera de servicio alrededor de las 11 a.m.", "reclamo por Twitter"]'::jsonb,
		'es',
		NULL,
		'CNN reporto que The Binary Guardians afirmo haber hackeado paginas gubernamentales, incluyo a VTV y verifico que VTV seguia fuera de servicio hacia las 11 a.m.'
	),
	(
		'espaciopublico-20170731',
		20,
		'https://espaciopublico.ong/vulneran-web-gobierno-tras-anuncio-eleccion-anc/',
		'Vulneran sitios web del gobierno tras anuncio de participacion en la eleccion de los constituyentistas',
		'Espacio Publico',
		'2017-07-31',
		'security_research',
		'corroborating',
		'high',
		'["2017-07-31", "The Binary Guardians", "Ministerio del Poder Popular para la Educacion Universitaria, Ciencia y Tecnologia", "Venezolana de Television", "sitios vulnerados", "cuenta Twitter CNE"]'::jsonb,
		'es',
		NULL,
		'Reporte de derechos digitales que lista sitios vulnerados por The Binary Guardians durante la madrugada y tarde del 31 de julio de 2017.'
	),
	(
		'panampost-20170731',
		30,
		'https://panampost.com/sabrina-martin/2017/07/31/la-resistencia-online-en-venezuela/',
		'La resistencia online en Venezuela: hackers bloquean principales sitios web del regimen',
		'PanAm Post',
		'2017-07-31',
		'media_report',
		'corroborating',
		'medium',
		'["2017-07-31", "The Binary Guardians", "VTV.gob.ve", "ANTV", "Ministerio de Educacion", "servidor suspendido"]'::jsonb,
		'es',
		'El articulo usa el nombre corto Ministerio de Educacion; otra fuente precisa el objetivo educativo como MPPEUCT, no me.gob.ve.',
		'Lista publica de portales gubernamentales hackeados o inaccesibles tras la eleccion de la Constituyente.'
	),
	(
		'hispantv-20170731',
		40,
		'https://www.hispantv.com/noticias/venezuela/349076/hackean-consejo-electoral-asamblea-constituyente',
		'Hackean sitio del organo electoral de Venezuela tras Constituyente',
		'HispanTV',
		'2017-07-31',
		'media_report',
		'corroborating',
		'medium',
		'["2017-07-31", "The Binary Guardians", "CNE", "VTV", "ataque exitoso reportado", "paginas normalizadas"]'::jsonb,
		'es',
		'La nota atribuye el dato de VTV a un reporte recogido de Cuba Debate; no aporta captura directa del portal VTV.',
		'Corrobora que el grupo informo un ataque exitoso al portal del canal estatal VTV.'
	),
	(
		'freedomhouse-2018',
		50,
		'https://freedomhouse.org/country/venezuela/freedom-net/2018',
		'Venezuela: Freedom on the Net 2018 Country Report',
		'Freedom House',
		'2018-01-01',
		'security_research',
		'context',
		'high',
		'["2017", "The Binary Guardians", "40 sitios gubernamentales", "CNE", "TSJ", "SAIME", "CICPC", "PNB", "MUD separado de The Binary Guardians"]'::jsonb,
		'en',
		'Informe anual secundario; util para contexto y separacion de incidentes, no para detalles tecnicos por dominio.',
		'Resume la campana de The Binary Guardians contra sitios gubernamentales y, en otra linea, menciona ataques contra la coalicion opositora.'
	),
	(
		'diariorepublica-20170729',
		60,
		'https://www.diariorepublica.com/nacionales/hackearon-la-pagina-web-de-la-mud-denuncio-delsa-solorzano',
		'Hackearon la pagina web de la MUD, denuncio Delsa Solorzano',
		'Diario Republica',
		'2017-07-29',
		'media_report',
		'primary',
		'high',
		'["2017-07-29", "MUD", "unidadvenezuela.org", "Delsa Solorzano", "mensaje Fuera yanquis", "foto de Donald Trump", "mantenimiento temporal"]'::jsonb,
		'es',
		NULL,
		'Reporte directo de la denuncia publica sobre el defacement de la pagina de la MUD.'
	),
	(
		'2001-20170727',
		70,
		'https://2001online.com/nacionales/la-mud-denuncia-que-su-pagina-web-fue-hackeada',
		'La MUD denuncia que su pagina web fue hackeada',
		'2001',
		'2017-07-27',
		'media_report',
		'corroborating',
		'medium',
		'["2017-07-28", "MUD", "unidadvenezuela.org", "denuncia en Twitter", "pagina hackeada"]'::jsonb,
		'es',
		'La metadata visible de la nota muestra 27 de julio, pero el cuerpo ubica el hecho la noche del viernes 28 de julio.',
		'Corrobora el primer incidente de la pagina de Unidad Venezuela y cita la denuncia de la propia MUD.'
	),
	(
		'laprensa-20170730',
		80,
		'https://www.prensa.com/mundo/Unidad-Venezuela-denuncia-sitio-hackeado_0_4814518516.html',
		'Unidad Venezuela denuncia que su sitio web fue hackeado',
		'La Prensa Panama',
		'2017-07-30',
		'media_report',
		'corroborating',
		'medium',
		'["2017-07-29", "MUD", "Unidad Venezuela", "unidadvenezuela.org", "La democracia no se hackea"]'::jsonb,
		'es',
		'La nota ubica el hecho la noche del 29 de julio; otras fuentes y RedesAyuda lo ubican el 28 de julio, con denuncia publica el 29.',
		'Corrobora que Unidad Venezuela reporto su propio sitio hackeado y preserva el mensaje visible en el portal.'
	),
	(
		'redesayuda-2017',
		90,
		'https://redesayuda.org/wp-content/uploads/2018/03/Informe_Redes_Ayuda_2017_ESPAN%CC%83OL-.pdf',
		'Libertad de expresion 2.0 vulnerada en Venezuela 2017',
		'RedesAyuda',
		'2017-12-10',
		'security_research',
		'timeline',
		'high',
		'["2017-07-28", "2017-08-06", "MUD", "unidadvenezuela.org", "The Binary Guardians separado", "paginas gubernamentales"]'::jsonb,
		'es',
		NULL,
		'Cronologia de derechos digitales que lista dos hackeos de la pagina web de la MUD y separa esos hechos de la campana gubernamental de The Binary Guardians.'
	),
	(
		'carabobeno-20170806',
		100,
		'https://www.el-carabobeno.com/pagina-web-la-mud-fue-hackeada-nuevo/',
		'Pagina web de la MUD fue hackeada de nuevo',
		'El Carabobeno',
		'2017-08-06',
		'media_report',
		'primary',
		'high',
		'["2017-08-06", "MUD", "Unidad Venezuela", "segunda vez", "Jean-Luc Melenchon", "tweets de Unidad Venezuela"]'::jsonb,
		'es',
		NULL,
		'Reporte directo del segundo defacement de la pagina de la MUD, con mensajes de la cuenta oficial Unidad Venezuela.'
	);

INSERT INTO _adjacent_targets (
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
	incident_type,
	impact_level,
	incident_status,
	verification_status,
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date,
	has_official_statement,
	strongest_source_url,
	link_binary_guardians,
	service_disrupted,
	affected_system_types,
	impact_description,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	source_codes
)
VALUES
	(
		'tbguardians-vtv-2017-07-31',
		'hN2tZGXVItQW4XikNPQ9d',
		'Corporación Venezolana de Televisión, C.A. (VTV)',
		'https://www.vtv.gob.ve',
		'vtv.gob.ve',
		'communication_services',
		'media',
		'government',
		'The Binary Guardians deja fuera de servicio el portal de VTV tras la elección Constituyente venezolana',
		'El 31 de julio de 2017, The Binary Guardians incluyo a VTV entre los portales gubernamentales afectados tras la eleccion de la Asamblea Nacional Constituyente. CNN verifico que VTV seguia fuera de servicio hacia las 11 a.m.; otras fuentes reportaron el portal como hackeado o vulnerado. No se encontro captura archivada directa de una portada defaceada de VTV, por lo que el registro se formula como afectacion del portal publico.',
		'service_disruption',
		'low',
		'resolved',
		'verified',
		'2017-07-31',
		'2017-07-31',
		'2017-07-31',
		false,
		'https://www.wral.com/archive/16851590/',
		true,
		true,
		'["public_website"]'::jsonb,
		'Indisponibilidad o afectacion del portal publico de VTV durante la madrugada/manana del 31 de julio de 2017. No hay evidencia publica de exfiltracion, cifrado, dano a sistemas internos ni impacto financiero.',
		'["captura archivada directa del portal VTV durante el incidente", "confirmacion directa de VTV", "indicadores tecnicos del vector exacto"]'::jsonb,
		'["Una fuente progubernamental posterior afirma que un intento contra VTV no tuvo exito; CNN y otros medios reportaron VTV fuera de servicio o afectada el mismo dia."]'::jsonb,
		'["Revision 2026-07-06: registro creado tras busqueda especifica de VTV en espanol e ingles.", "El tipo se registra como service_disruption porque la evidencia mas fuerte verifica indisponibilidad, no una captura directa de defacement.", "La atribucion a The Binary Guardians se basa en reclamos publicos del actor y cobertura periodistica, no en pericia forense independiente."]'::jsonb,
		ARRAY['wral-cnn-20170731','espaciopublico-20170731','panampost-20170731','hispantv-20170731','freedomhouse-2018']
	),
	(
		'tbguardians-antv-2017-07-31',
		'victim-antv-ve',
		'Asamblea Nacional Televisión (ANTV)',
		'http://www.antv.gob.ve/',
		'antv.gob.ve',
		'communication_services',
		'legislative_media',
		'government',
		'The Binary Guardians reporta ANTV entre los portales gubernamentales afectados tras la elección Constituyente',
		'El 31 de julio de 2017, PanAm Post incluyo a ANTV entre los portales del gobierno venezolano hackeados o inaccesibles en la actividad atribuida a The Binary Guardians. No se encontro una captura archivada, confirmacion oficial ni segunda fuente publica que nombre especificamente antv.gob.ve, por lo que el incidente se registra como parcialmente verificado.',
		'service_disruption',
		'low',
		'resolved',
		'partially_verified',
		'2017-07-31',
		'2017-07-31',
		'2017-07-31',
		false,
		'https://panampost.com/sabrina-martin/2017/07/31/la-resistencia-online-en-venezuela/',
		true,
		true,
		'["public_website"]'::jsonb,
		'Afectacion reportada del portal publico de ANTV durante la campana del 31 de julio de 2017. No hay evidencia publica de exfiltracion, compromiso interno o impacto financiero.',
		'["segunda fuente publica independiente que nombre ANTV o antv.gob.ve", "captura archivada directa del sitio", "confirmacion directa de ANTV", "indicadores tecnicos del vector exacto"]'::jsonb,
		'["La fuente directa puede mezclar portales defaceados con portales inaccesibles o suspendidos.", "Las fuentes del 7 de agosto mencionan Asamblea Nacional, pero no necesariamente ANTV."]'::jsonb,
		'["Revision 2026-07-06: registro creado porque ANTV aparece en una lista publica especifica del 31 de julio.", "Se evita elevarlo a verificado porque no se encontro corroboracion independiente por dominio.", "La atribucion a The Binary Guardians es indirecta: ANTV aparece dentro de la misma actividad del grupo reportada por PanAm Post."]'::jsonb,
		ARRAY['panampost-20170731','espaciopublico-20170731','freedomhouse-2018']
	),
	(
		'tbguardians-mppeuct-2017-07-31',
		'victim-mppeuct-ve',
		'Ministerio del Poder Popular para la Educación Universitaria, Ciencia y Tecnología (MPPEUCT)',
		'http://www.mppeuct.gob.ve/',
		'mppeuct.gob.ve',
		'education',
		'higher_education_and_science_policy',
		'government',
		'The Binary Guardians vulnera el portal del MPPEUCT tras la elección Constituyente',
		'Espacio Publico reporto que The Binary Guardians listo al Ministerio del Poder Popular para la Educacion Universitaria, Ciencia y Tecnologia entre los sitios vulnerados el 31 de julio de 2017, tras los resultados de la Asamblea Nacional Constituyente. PanAm Post menciono de forma mas general al Ministerio de Educacion. No se encontro soporte publico suficiente para crear un incidente 2017 contra me.gob.ve.',
		'service_disruption',
		'low',
		'resolved',
		'partially_verified',
		'2017-07-31',
		'2017-07-31',
		'2017-07-31',
		false,
		'https://espaciopublico.ong/vulneran-web-gobierno-tras-anuncio-eleccion-anc/',
		true,
		true,
		'["public_website"]'::jsonb,
		'Afectacion reportada del portal publico del MPPEUCT durante la actividad de The Binary Guardians del 31 de julio de 2017. No hay evidencia publica de exfiltracion, compromiso interno o impacto financiero.',
		'["captura archivada directa del sitio", "confirmacion directa del ministerio", "segunda fuente publica independiente que nombre MPPEUCT o mppeuct.gob.ve", "indicadores tecnicos del vector exacto"]'::jsonb,
		'["PanAm Post usa el nombre corto Ministerio de Educacion, que podria confundirse con el ministerio de educacion basica; Espacio Publico precisa Educacion Universitaria, Ciencia y Tecnologia."]'::jsonb,
		'["Revision 2026-07-06: se investigaron me.gob.ve y MPPEUCT por separado.", "No se crea un registro contra me.gob.ve porque la evidencia publica hallada no sostiene ese dominio para 2017.", "La atribucion a The Binary Guardians se basa en la lista publica reportada por Espacio Publico."]'::jsonb,
		ARRAY['espaciopublico-20170731','panampost-20170731','freedomhouse-2018']
	),
	(
		'mud-unidadvenezuela-defacement-2017-07-29',
		'victim-mud-unidadvenezuela-ve',
		'Mesa de la Unidad Democrática (MUD)',
		'http://www.unidadvenezuela.org/',
		'unidadvenezuela.org',
		'other',
		'political_coalition',
		'unknown',
		'La página de la MUD/Unidad Venezuela es defaceada antes de la elección Constituyente',
		'Entre la noche del 28 y la publicacion del 29/30 de julio de 2017, el sitio unidadvenezuela.org de la Mesa de la Unidad Democratica fue reportado como hackeado. Las fuentes describen mensajes politicos visibles en la pagina, incluida una imagen de Donald Trump y lemas contra un supuesto golpe; La Prensa Panama reporto otro mensaje visible: "La democracia no se hackea. Constituyente es fraude". No se encontro atribucion publica confiable a The Binary Guardians.',
		'defacement',
		'low',
		'resolved',
		'verified',
		'2017-07-29',
		NULL,
		'2017-07-29',
		true,
		'https://www.diariorepublica.com/nacionales/hackearon-la-pagina-web-de-la-mud-denuncio-delsa-solorzano',
		false,
		true,
		'["public_website"]'::jsonb,
		'Defacement del sitio publico unidadvenezuela.org. No hay evidencia publica de exfiltracion, compromiso interno, perdida financiera o afectacion a sistemas distintos del portal web.',
		'["identidad del atacante", "captura archivada directa fuera de las imagenes reproducidas por medios", "indicadores tecnicos del vector exacto"]'::jsonb,
		'["Las fuentes discrepan entre noche del 28 y noche del 29 de julio; se usa 2017-07-29 como fecha publica primaria y se conserva la discrepancia en notas.", "No se encontro fuente que atribuya este defacement a The Binary Guardians."]'::jsonb,
		'["Revision 2026-07-06: registro creado como incidente separado de la campana de The Binary Guardians.", "La fuente RedesAyuda separa cronologicamente los hackeos de MUD de la posterior campana gubernamental atribuida a The Binary Guardians.", "No se vincula atacante porque la atribucion publica encontrada es generica o inexistente."]'::jsonb,
		ARRAY['diariorepublica-20170729','2001-20170727','laprensa-20170730','redesayuda-2017','freedomhouse-2018']
	),
	(
		'mud-unidadvenezuela-defacement-2017-08-06',
		'victim-mud-unidadvenezuela-ve',
		'Mesa de la Unidad Democrática (MUD)',
		'http://www.unidadvenezuela.org/',
		'unidadvenezuela.org',
		'other',
		'political_coalition',
		'unknown',
		'La página de la MUD/Unidad Venezuela es defaceada por segunda vez en agosto de 2017',
		'El 6 de agosto de 2017, la pagina de la Mesa de la Unidad Democratica fue reportada como hackeada por segunda vez en menos de un mes. El Carabobeno describio un video con un discurso de Jean-Luc Melenchon sobre Venezuela y cito mensajes de Unidad Venezuela denunciando el hackeo. No se encontro atribucion publica confiable a The Binary Guardians.',
		'defacement',
		'low',
		'resolved',
		'verified',
		'2017-08-06',
		NULL,
		'2017-08-06',
		true,
		'https://www.el-carabobeno.com/pagina-web-la-mud-fue-hackeada-nuevo/',
		false,
		true,
		'["public_website"]'::jsonb,
		'Segundo defacement reportado del sitio publico unidadvenezuela.org. No hay evidencia publica de exfiltracion, compromiso interno, perdida financiera o afectacion a sistemas distintos del portal web.',
		'["identidad del atacante", "captura archivada directa fuera de las imagenes reproducidas por medios", "indicadores tecnicos del vector exacto"]'::jsonb,
		'["El hecho ocurre en la misma ventana temporal de otras acciones politicas y ciberataques, pero las fuentes no lo atribuyen a The Binary Guardians."]'::jsonb,
		'["Revision 2026-07-06: registro creado como segundo incidente de MUD, separado del defacement de julio.", "RedesAyuda lista el 6 de agosto como otro hackeo de la pagina de MUD.", "No se vincula atacante porque la atribucion publica encontrada es generica o inexistente."]'::jsonb,
		ARRAY['carabobeno-20170806','redesayuda-2017','freedomhouse-2018']
	);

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
	incident_type::incident_type,
	impact_level::impact_level,
	incident_status::incident_status,
	verification_status::verification_status
FROM _adjacent_targets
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
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date
FROM _adjacent_targets
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
	updated_at = now();

INSERT INTO _adjacent_events (
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type,
	description
)
VALUES
	('tbguardians-vtv-2017-07-31-event-1', 'tbguardians-vtv-2017-07-31', 1, '2017-07-31', 'claim', 'The Binary Guardians afirma durante la madrugada que tumbo paginas gubernamentales venezolanas y fuentes periodisticas incluyen a VTV entre los objetivos.'),
	('tbguardians-vtv-2017-07-31-event-2', 'tbguardians-vtv-2017-07-31', 2, '2017-07-31', 'discovery', 'CNN verifica que el portal de VTV seguia fuera de servicio hacia las 11 a.m., mientras otros sitios ya funcionaban.'),
	('tbguardians-vtv-2017-07-31-event-3', 'tbguardians-vtv-2017-07-31', 3, '2017-07-31', 'publication', 'Espacio Publico, PanAm Post e HispanTV publican reportes que incluyen a VTV en la actividad posterior a la Constituyente.'),
	('tbguardians-antv-2017-07-31-event-1', 'tbguardians-antv-2017-07-31', 1, '2017-07-31', 'claim', 'The Binary Guardians reivindica una actividad contra portales gubernamentales tras los resultados de la Constituyente.'),
	('tbguardians-antv-2017-07-31-event-2', 'tbguardians-antv-2017-07-31', 2, '2017-07-31', 'publication', 'PanAm Post lista a ANTV entre los portales hackeados o inaccesibles, pero no se localiza segunda fuente publica especifica por dominio.'),
	('tbguardians-mppeuct-2017-07-31-event-1', 'tbguardians-mppeuct-2017-07-31', 1, '2017-07-31', 'claim', 'The Binary Guardians lista varios sitios vulnerados tras los resultados de la Constituyente.'),
	('tbguardians-mppeuct-2017-07-31-event-2', 'tbguardians-mppeuct-2017-07-31', 2, '2017-07-31', 'publication', 'Espacio Publico identifica al Ministerio del Poder Popular para la Educacion Universitaria, Ciencia y Tecnologia entre los sitios vulnerados.'),
	('tbguardians-mppeuct-2017-07-31-event-3', 'tbguardians-mppeuct-2017-07-31', 3, '2026-07-06', 'update', 'Revision posterior descarta crear un registro 2017 contra me.gob.ve por falta de evidencia publica especifica.'),
	('mud-unidadvenezuela-defacement-2017-07-29-event-1', 'mud-unidadvenezuela-defacement-2017-07-29', 1, '2017-07-28', 'compromise', 'RedesAyuda ubica el hackeo de la pagina web de la MUD el viernes 28 de julio de 2017.'),
	('mud-unidadvenezuela-defacement-2017-07-29-event-2', 'mud-unidadvenezuela-defacement-2017-07-29', 2, '2017-07-29', 'disclosure', 'Delsa Solorzano y Unidad Venezuela denuncian publicamente que unidadvenezuela.org fue hackeado.'),
	('mud-unidadvenezuela-defacement-2017-07-29-event-3', 'mud-unidadvenezuela-defacement-2017-07-29', 3, '2017-07-29', 'publication', 'Medios describen mensajes politicos visibles en la pagina y su posterior estado de mantenimiento temporal.'),
	('mud-unidadvenezuela-defacement-2017-08-06-event-1', 'mud-unidadvenezuela-defacement-2017-08-06', 1, '2017-08-06', 'compromise', 'La pagina de la MUD/Unidad Venezuela es hackeada nuevamente, por segunda vez en menos de un mes.'),
	('mud-unidadvenezuela-defacement-2017-08-06-event-2', 'mud-unidadvenezuela-defacement-2017-08-06', 2, '2017-08-07', 'disclosure', 'Unidad Venezuela publica mensajes en redes sociales denunciando el segundo hackeo de su pagina.'),
	('mud-unidadvenezuela-defacement-2017-08-06-event-3', 'mud-unidadvenezuela-defacement-2017-08-06', 3, '2017-08-06', 'publication', 'El Carabobeno reporta que el sitio mostraba un video de Jean-Luc Melenchon sobre Venezuela.');

DELETE FROM incident_chronology_events
WHERE incident_id IN (SELECT id FROM _adjacent_targets);

INSERT INTO incident_chronology_events (
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type,
	description
)
SELECT
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type::event_type,
	description
FROM _adjacent_events;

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
	service_disrupted,
	NULL,
	NULL,
	NULL,
	affected_system_types,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	NULL,
	NULL,
	'unknown'::victim_risk_rating,
	impact_description
FROM _adjacent_targets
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
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	now(),
	'codex'
FROM _adjacent_targets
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
WHERE incident_id IN (SELECT id FROM _adjacent_targets);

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
FROM _adjacent_targets AS target
JOIN _adjacent_source_templates AS source ON source.code = ANY(target.source_codes);

DELETE FROM incident_victims
WHERE incident_id IN (SELECT id FROM _adjacent_targets);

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
FROM _adjacent_targets;

UPDATE incident_victims AS link
SET
	name = victim.name,
	updated_at = now()
FROM victims AS victim
WHERE link.incident_id IN (SELECT id FROM _adjacent_targets)
	AND victim.id = link.victim_id;

DELETE FROM incident_attackers
WHERE incident_id IN (SELECT id FROM _adjacent_targets);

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
	'The Binary Guardians reivindico o fue identificado publicamente en la actividad contra portales gubernamentales venezolanos del 31 de julio de 2017. La atribucion se conserva como reclamo/cobertura publica, no como pericia forense independiente.',
	NULL,
	NULL,
	NULL,
	'afectacion de portal web publico'
FROM _adjacent_targets
WHERE link_binary_guardians;

COMMIT;
