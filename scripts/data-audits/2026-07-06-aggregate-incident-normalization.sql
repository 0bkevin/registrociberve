-- Normalize aggregate incident records found during the post-Binary Guardians audit.
--
-- Research result:
-- - Split only records where public sources support victim-level incidents.
-- - Keep aggregate/campaign records where sources describe one shared
--   infrastructure compromise, one campaign/trend, or insufficiently named
--   victims.
-- - Use cautious wording for actor claims without official or forensic
--   confirmation.

BEGIN;

CREATE TEMP TABLE _audit_victims (
	id text PRIMARY KEY,
	name text NOT NULL,
	website_url text,
	domain text,
	entity_sector text,
	industry text,
	organization_type text
) ON COMMIT DROP;

CREATE TEMP TABLE _audit_attackers (
	id text PRIMARY KEY,
	name text NOT NULL,
	aliases jsonb NOT NULL,
	actor_type text NOT NULL,
	profile_summary text
) ON COMMIT DROP;

CREATE TEMP TABLE _audit_incidents (
	id text PRIMARY KEY,
	title text NOT NULL,
	description text NOT NULL,
	incident_type text NOT NULL,
	impact_level text NOT NULL,
	incident_status text NOT NULL,
	verification_status text NOT NULL,
	victim_id text NOT NULL,
	victim_name text NOT NULL,
	website_url text,
	domain text,
	sector text,
	industry text,
	organization_type text,
	attacker_id text,
	attacker_name text,
	attacker_aliases jsonb,
	incident_role text,
	observed_summary text,
	publicly_reported_at date,
	attacker_claimed_at date,
	primary_timeline_date date,
	exfiltration_claimed boolean,
	exfiltration_confirmed boolean,
	service_disrupted boolean NOT NULL,
	estimated_downtime_hours integer,
	affected_system_types jsonb NOT NULL,
	exposed_data_types jsonb NOT NULL,
	exposed_file_types jsonb NOT NULL,
	exposed_record_count integer,
	affected_person_count integer,
	victim_risk_rating text,
	impact_description text NOT NULL,
	has_official_statement boolean,
	strongest_source_url text NOT NULL,
	missing_evidence_items jsonb NOT NULL,
	conflicting_evidence_items jsonb NOT NULL,
	analyst_notes jsonb NOT NULL
) ON COMMIT DROP;

CREATE TEMP TABLE _audit_sources (
	incident_id text NOT NULL,
	display_order integer NOT NULL,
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
	relevance_explanation text,
	PRIMARY KEY (incident_id, display_order)
) ON COMMIT DROP;

CREATE TEMP TABLE _audit_events (
	id text PRIMARY KEY,
	incident_id text NOT NULL,
	sequence integer NOT NULL,
	occurred_at date,
	event_type text NOT NULL,
	description text NOT NULL
) ON COMMIT DROP;

INSERT INTO _audit_victims (
	id,
	name,
	website_url,
	domain,
	entity_sector,
	industry,
	organization_type
)
VALUES
	('victim-policia-municipal-vargas', 'Policia Municipal de Vargas', 'http://policiamunicipalvargas.gob.ve/', 'policiamunicipalvargas.gob.ve', 'government', 'municipal_police', 'government'),
	('victim-atmb-ve', 'Academia Tecnica Militar Bolivariana (ATMB)', 'http://etm.mil.ve/', 'etm.mil.ve', 'government', 'military_education', 'government'),
	('victim-gdc-ve', 'Gobierno del Distrito Capital', 'http://www.gdc.gob.ve/', 'gdc.gob.ve', 'government', 'regional_government', 'government'),
	('victim-sunaval-ve', 'Superintendencia Nacional de Valores (SUNAVAL)', 'https://www.sunaval.gob.ve/', 'sunaval.gob.ve', 'financials', 'securities_regulator', 'government'),
	('victim-funvisis-estudiosydesastres-ve', 'FUNVISIS / portal Estudios y Desastres', 'http://estudiosydesastres.gob.ve/', 'estudiosydesastres.gob.ve', 'government', 'seismology_and_disaster_research', 'government'),
	('victim-caraota-digital', 'Caraota Digital', 'https://www.caraotadigital.net/', 'caraotadigital.net', 'communication_services', 'digital_media', 'private'),
	('victim-provea', 'PROVEA', 'https://provea.org/', 'provea.org', 'other', 'human_rights_organization', 'non_profit'),
	('victim-accion-solidaria', 'Accion Solidaria', 'https://accionsolidaria.info/', 'accionsolidaria.info', 'health_care', 'human_rights_and_health_organization', 'non_profit'),
	('victim-correo-del-caroni', 'Correo del Caroni', 'https://correodelcaroni.com/', 'correodelcaroni.com', 'communication_services', 'digital_media', 'private'),
	('victim-cazadores-fake-news', 'Cazadores de Fake News', 'https://www.cazadoresdefakenews.info/', 'cazadoresdefakenews.info', 'communication_services', 'fact_checking', 'non_profit'),
	('victim-portuguesa-al-dia', 'Portuguesa al Dia', NULL, NULL, 'communication_services', 'digital_media', 'private'),
	('victim-sandy-aveledo', 'Sandy Aveledo', 'https://sandyaveledo.net/', 'sandyaveledo.net', 'communication_services', 'digital_media', 'private'),
	('victim-el-nacional', 'El Nacional', 'https://www.elnacional.com/', 'elnacional.com', 'communication_services', 'digital_media', 'private'),
	('victim-qpev', 'Que Pasa En Venezuela (QPEV)', NULL, NULL, 'communication_services', 'digital_media', 'private'),
	('victim-alertas24', 'Alertas 24', NULL, NULL, 'communication_services', 'digital_media', 'private'),
	('victim-diario-panorama', 'Diario Panorama', 'https://www.panorama.com.ve/', 'panorama.com.ve', 'communication_services', 'digital_media', 'private'),
	('victim-laura-clisanchez', 'Laura Clisanchez', NULL, NULL, 'communication_services', 'journalist', 'private'),
	('victim-joel-dullroy', 'Joel Dullroy', NULL, NULL, 'communication_services', 'journalist', 'private'),
	('victim-roberto-deniz', 'Roberto Deniz', NULL, NULL, 'communication_services', 'journalist', 'private'),
	('victim-rdn-venezuela', 'Red Digital Noticias (RDN)', 'https://rdnvenezuela.com/', 'rdnvenezuela.com', 'communication_services', 'digital_media', 'private'),
	('victim-radio-fe-alegria-noticias', 'Radio Fe y Alegria Noticias', 'https://www.radiofeyalegrianoticias.com/', 'radiofeyalegrianoticias.com', 'communication_services', 'digital_media', 'non_profit'),
	('victim-melanio-escobar', 'Melanio Escobar', NULL, NULL, 'communication_services', 'journalist', 'private');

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
FROM _audit_victims
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO _audit_attackers (
	id,
	name,
	aliases,
	actor_type,
	profile_summary
)
VALUES
	('attacker-lulzsecperu', 'LulzSecPeru', '["LulzSec Peru", "@LulzSecPeru"]'::jsonb, 'hacktivist', 'Hacktivist identity reported in 2014 as responsible for taking over the PSUV Twitter account during #OpVenezuela.'),
	('V8t9py0U0yzCEt5iV8T4E', 'Kapustkiy', '[]'::jsonb, 'hacktivist', NULL),
	('CWFODsg-JlpWRdeo426o8', 'Los Libertadores de la Patria', '["@LDLP2020"]'::jsonb, 'hacktivist', 'Self-described cyber group that publicly claimed actions against Venezuelan intelligence agencies in 2020; its claim of active-military membership is unverified.'),
	('UFclUDqtixWulbmulGaQ-', 'Actor desconocido', '[]'::jsonb, 'unknown', NULL),
	('_IFDca8PxHjCsqQLMGiKw', 'Actores desconocidos (suplantacion contra la prensa; IPYS no atribuye autoria confirmada)', '[]'::jsonb, 'unknown', NULL);

INSERT INTO attackers (
	id,
	name,
	aliases,
	actor_type,
	profile_summary,
	known_malware_types,
	known_malware_families,
	known_variants,
	known_attack_vectors
)
SELECT
	id,
	name,
	aliases,
	actor_type::actor_type,
	profile_summary,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb
FROM _audit_attackers
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	actor_type = EXCLUDED.actor_type,
	profile_summary = COALESCE(EXCLUDED.profile_summary, attackers.profile_summary),
	updated_at = now();

INSERT INTO _audit_incidents (
	id,
	title,
	description,
	incident_type,
	impact_level,
	incident_status,
	verification_status,
	victim_id,
	victim_name,
	website_url,
	domain,
	sector,
	industry,
	organization_type,
	attacker_id,
	attacker_name,
	attacker_aliases,
	incident_role,
	observed_summary,
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	estimated_downtime_hours,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	exposed_record_count,
	affected_person_count,
	victim_risk_rating,
	impact_description,
	has_official_statement,
	strongest_source_url,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes
)
VALUES
	(
		'anonvz-atmb-op15o-defacement-2013-10-16',
		'Anonymous Venezuela defacea el dominio etm.mil.ve de la Academia Tecnica Militar Bolivariana durante #Op15O',
		'El 16 de octubre de 2013, durante la operacion #Op15O, Anonymous Venezuela y participantes asociados reportaron el defacement de dominios de la Academia Tecnica Militar Bolivariana. La evidencia mas fuerte corresponde a etm.mil.ve, con metadata de mirror Zone-H guardada el 16 de octubre de 2013. atmb.mil.ve aparece en reportes de prensa y reposts, pero uno de los mirrors citados publicamente corresponde a un incidente distinto de julio de 2013, por lo que se conserva solo como activo relacionado en las notas.',
		'defacement',
		'low',
		'resolved',
		'verified',
		'victim-atmb-ve',
		'Academia Tecnica Militar Bolivariana (ATMB)',
		'http://etm.mil.ve/',
		'etm.mil.ve',
		'government',
		'military_education',
		'government',
		'OS3Gq-soYLNAC3LFKWCrY',
		'Anonymous Venezuela',
		'[]'::jsonb,
		'claimed_actor',
		'Reported as part of Anonymous Venezuela #Op15O. Public sources also reference handles and mirrors associated with ColombianH and other participants.',
		'2013-10-16',
		'2013-10-16',
		'2013-10-16',
		false,
		false,
		true,
		NULL,
		'["public_website", "military_education_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Public website defacement. No public evidence of data theft was found.',
		false,
		'https://hackread.com/anonymous-defaces-venezuela-army-sites/',
		'["official confirmation", "complete direct mirror set for atmb.mil.ve"]'::jsonb,
		'["Zone-H identifier 20349344 cited in some reporting appears tied to a different July 2013 incident and is not used as October evidence."]'::jsonb,
		'["Split from the former combined Policia Municipal de Vargas / ATMB record after source review.", "etm.mil.ve has stronger direct mirror support than atmb.mil.ve."]'::jsonb
	),
	(
		'anonvz-policia-vargas-op15o-defacement-2013-10-16',
		'Anonymous Venezuela reporta defacement del sitio de la Policia Municipal de Vargas durante #Op15O',
		'El 16 de octubre de 2013, reportes sobre #Op15O nombraron a policiamunicipalvargas.gob.ve entre los sitios defaceados por Anonymous Venezuela. La evidencia publica disponible es principalmente periodistica y reposts contemporaneos; no se localizo un mirror directo independiente para este dominio durante la revision.',
		'defacement',
		'low',
		'resolved',
		'partially_verified',
		'victim-policia-municipal-vargas',
		'Policia Municipal de Vargas',
		'http://policiamunicipalvargas.gob.ve/',
		'policiamunicipalvargas.gob.ve',
		'government',
		'municipal_police',
		'government',
		'OS3Gq-soYLNAC3LFKWCrY',
		'Anonymous Venezuela',
		'[]'::jsonb,
		'claimed_actor',
		'Reported as part of Anonymous Venezuela #Op15O.',
		'2013-10-16',
		'2013-10-16',
		'2013-10-16',
		false,
		false,
		true,
		NULL,
		'["public_website", "municipal_police_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Reported public website defacement. No public evidence of data theft was found.',
		false,
		'https://hackread.com/anonymous-defaces-venezuela-army-sites/',
		'["direct mirror or official confirmation for policiamunicipalvargas.gob.ve"]'::jsonb,
		'[]'::jsonb,
		'["Split from the former combined Policia Municipal de Vargas / ATMB record.", "Confidence is lower than ATMB because source support is not mirror-level."]'::jsonb
	),
	(
		'lulzsecperu-psuv-twitter-takeover-2014-02-14',
		'LulzSecPeru toma la cuenta de Twitter del PSUV durante #OpVenezuela',
		'La noche del 14 de febrero de 2014, LulzSecPeru tomo control de la cuenta oficial de Twitter del Partido Socialista Unido de Venezuela (@PartidoPSUV) y publico mensajes hostiles vinculados a #OpVenezuela. Fuentes contemporaneas citan el comunicado del PSUV y publicaciones del actor; algunos embeds muestran fecha UTC del 15 de febrero, pero la denuncia y el horario local ubican el hecho el 14 de febrero.',
		'account_takeover',
		'medium',
		'resolved',
		'verified',
		'v8PM_seOC_Uydk1wWwRhA',
		'Cuenta de Twitter del Partido Socialista Unido de Venezuela (PSUV)',
		'https://x.com/PartidoPSUV',
		'x.com',
		'other',
		'political_party_social_media',
		'non_profit',
		'attacker-lulzsecperu',
		'LulzSecPeru',
		'["LulzSec Peru", "@LulzSecPeru"]'::jsonb,
		'claimed_actor',
		'LulzSecPeru was named in contemporaneous reporting and in the PSUV response as the account takeover actor.',
		'2014-02-14',
		'2014-02-14',
		'2014-02-14',
		false,
		false,
		false,
		NULL,
		'["twitter_account", "political_party_social_media"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Unauthorized posts were published from the PSUV account. The party said it recovered the account and rejected the attacker messages.',
		true,
		'https://diariolavoz.net/2014/02/14/hackean-cuenta-en-twitter-del-partido-psuv/',
		'["forensic confirmation of access method"]'::jsonb,
		'["Embedded tweets in some sources display 2014-02-15 because of timezone/UTC rendering; Venezuelan reporting places the takeover on 2014-02-14."]'::jsonb,
		'["Split from the broader OpVenezuela 2014 web-attack record because the PSUV account takeover has a distinct victim, actor, technique, and timeline."]'::jsonb
	),
	(
		'kapustkiy-gdc-data-breach-2017-01-14',
		'Kapustkiy reclama compromiso del portal del Gobierno del Distrito Capital',
		'El 14 de enero de 2017, Kapustkiy, asociado en la publicacion con New World Hackers, reclamo haber comprometido www.gdc.gob.ve mediante una vulnerabilidad LFI y haber publicado datos en Pastebin. Security Affairs y Hackmageddon nombran el dominio gdc.gob.ve; otras notas de la misma fecha cubren una lista distinta de tres dominios .gob.ve, por lo que este registro se separa como grupo de evidencia propio.',
		'data_breach',
		'medium',
		'resolved',
		'verified',
		'victim-gdc-ve',
		'Gobierno del Distrito Capital',
		'http://www.gdc.gob.ve/',
		'gdc.gob.ve',
		'government',
		'regional_government',
		'government',
		'V8t9py0U0yzCEt5iV8T4E',
		'Kapustkiy',
		'[]'::jsonb,
		'claimed_actor',
		'Kapustkiy publicly claimed the compromise and framed it as protest against Nicolas Maduro.',
		'2017-01-14',
		'2017-01-14',
		'2017-01-14',
		true,
		false,
		false,
		NULL,
		'["public_website", "government_portal"]'::jsonb,
		'["names", "emails", "phone_numbers", "hashed_passwords"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Actor claimed database extraction and Pastebin publication; no official confirmation was found.',
		false,
		'https://securityaffairs.com/55312/hacking/kapustkiy-hacked-government-of-venezuela.html',
		'["official confirmation", "independent forensic validation"]'::jsonb,
		'["Sources conflict on whether the affected set was gdc.gob.ve or the Softpedia three-domain list; records are split by evidence group."]'::jsonb,
		'["Split from the former Gobierno de Venezuela varios organismos aggregate."]'::jsonb
	),
	(
		'kapustkiy-sunaval-data-breach-2017-01-14',
		'Kapustkiy reporta filtracion de datos de dominios de SUNAVAL',
		'El 14 de enero de 2017, Softpedia reporto que Kapustkiy habia comprometido tres sitios .gob.ve, incluyendo snv.gob.ve y sunaval.gob.ve. Ambos dominios se normalizan bajo la misma entidad, la Superintendencia Nacional de Valores (SUNAVAL). La evidencia de incidente para estos dominios proviene principalmente de Softpedia y reposts, por lo que se conserva como parcialmente verificada.',
		'data_breach',
		'medium',
		'resolved',
		'partially_verified',
		'victim-sunaval-ve',
		'Superintendencia Nacional de Valores (SUNAVAL)',
		'https://www.sunaval.gob.ve/',
		'sunaval.gob.ve',
		'financials',
		'securities_regulator',
		'government',
		'V8t9py0U0yzCEt5iV8T4E',
		'Kapustkiy',
		'[]'::jsonb,
		'claimed_actor',
		'Kapustkiy was named by Softpedia as the claimant.',
		'2017-01-14',
		'2017-01-14',
		'2017-01-14',
		true,
		false,
		false,
		NULL,
		'["public_website", "securities_regulator_portals", "snv.gob.ve", "sunaval.gob.ve"]'::jsonb,
		'["names", "emails", "phone_numbers", "hashed_passwords"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Reported database extraction from SUNAVAL-related domains; no official confirmation or separate per-domain technical evidence was found.',
		false,
		'https://news.softpedia.com/news/government-of-venezuela-websites-hacked-511842.shtml',
		'["official confirmation", "direct mirror or forensic data for SUNAVAL domains"]'::jsonb,
		'[]'::jsonb,
		'["snv.gob.ve and sunaval.gob.ve are treated as assets of the same victim, not two separate victims."]'::jsonb
	),
	(
		'kapustkiy-funvisis-estudiosydesastres-2017-01-14',
		'Kapustkiy reporta filtracion del portal Estudios y Desastres',
		'El 14 de enero de 2017, Softpedia incluyo estudiosydesatres.gob.ve entre los dominios .gob.ve supuestamente comprometidos por Kapustkiy. La revision encontro que la grafia probablemente corresponde a estudiosydesastres.gob.ve, un portal asociado a referencias de FUNVISIS. La grafia original de la fuente se preserva en las notas y la confianza se mantiene parcial.',
		'data_breach',
		'medium',
		'resolved',
		'partially_verified',
		'victim-funvisis-estudiosydesastres-ve',
		'FUNVISIS / portal Estudios y Desastres',
		'http://estudiosydesastres.gob.ve/',
		'estudiosydesastres.gob.ve',
		'government',
		'seismology_and_disaster_research',
		'government',
		'V8t9py0U0yzCEt5iV8T4E',
		'Kapustkiy',
		'[]'::jsonb,
		'claimed_actor',
		'Kapustkiy was named by Softpedia as the claimant.',
		'2017-01-14',
		'2017-01-14',
		'2017-01-14',
		true,
		false,
		false,
		NULL,
		'["public_website", "disaster_research_portal"]'::jsonb,
		'["names", "emails", "phone_numbers", "hashed_passwords"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Reported database extraction. The domain spelling and exact owning entity require caution.',
		false,
		'https://news.softpedia.com/news/government-of-venezuela-websites-hacked-511842.shtml',
		'["official confirmation", "independent confirmation of the corrected domain spelling as the attacked asset"]'::jsonb,
		'["Softpedia printed estudiosydesatres.gob.ve; this record uses the likely corrected spelling estudiosydesastres.gob.ve and notes the source typo."]'::jsonb,
		'["Separated from gdc.gob.ve and SUNAVAL because the evidence is weaker and source-specific."]'::jsonb
	),
	(
		'caraota-digital-cyberattack-2017-03-08',
		'Caraota Digital queda fuera de linea durante mas de 12 horas por ataque web',
		'El 8 de marzo de 2017, Caraota Digital sufrio ataques contra su portal: uno redirigio usuarios a una pagina de venta y otro dejo el sitio fuera de linea durante unas 12 a 13 horas. Las fuentes lo ubican dentro de una ola contra medios y ONG venezolanas, pero la tecnica publica no es un DDoS limpio; se clasifica como interrupcion de servicio por compromiso o ataque web.',
		'service_disruption',
		'medium',
		'resolved',
		'verified',
		'victim-caraota-digital',
		'Caraota Digital',
		'https://www.caraotadigital.net/',
		'caraotadigital.net',
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2017-03-08',
		NULL,
		'2017-03-08',
		false,
		false,
		true,
		13,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Site unavailable for roughly 12 to 13 hours and users were redirected during one phase of the attack.',
		false,
		'https://provea.org/actualidad/medios-alternativos-y-ongs-sufrieron-ataques-ciberneticos/',
		'["forensic confirmation of technique", "confirmed actor"]'::jsonb,
		'["Some summaries group Caraota with DDoS victims, but contemporaneous descriptions indicate redirection/virus intrusion and service disruption."]'::jsonb,
		'["Split from the former March 2017 aggregate media/NGO DDoS record."]'::jsonb
	),
	(
		'el-pitazo-ddos-2017-03-09',
		'El Pitazo sufre ataque DDoS y queda inaccesible unas 17 horas',
		'El 9 de marzo de 2017, El Pitazo contuvo un ataque DDoS despues de una primera fase de desindexacion o bloqueo preventivo, y su portal estuvo inaccesible aproximadamente 17 horas. Las fuentes lo describen como uno de los casos mas claros de DDoS dentro de la ola de ataques contra medios y organizaciones venezolanas.',
		'ddos',
		'medium',
		'resolved',
		'verified',
		'BAGCEL0H0arT6PwC69k3q',
		'El Pitazo',
		'https://elpitazo.net/',
		'elpitazo.net',
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed; sources mention suspicions but not attribution.',
		'2017-03-09',
		NULL,
		'2017-03-09',
		false,
		false,
		true,
		17,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Portal was inaccessible for about 17 hours during a two-phase attack.',
		false,
		'https://elpitazo.net/pitazo-radio/audio-el-pitazo-contuvo-ataque-cibernetico/',
		'["confirmed actor"]'::jsonb,
		'["Sources discuss possible state-linked capacity and IP traces, but do not prove attribution."]'::jsonb,
		'["Split from the former March 2017 aggregate media/NGO DDoS record."]'::jsonb
	),
	(
		'provea-ddos-attempt-2017-03-09',
		'PROVEA sufre intento de ataque DDoS y queda fuera de linea cerca de 30 minutos',
		'El 9 de marzo de 2017, PROVEA reporto un ataque contra su plataforma web que la dejo fuera de linea alrededor de 30 minutos. Reportes posteriores de la CIDH/OEA lo listan como DDoS, mientras que fuentes contemporaneas lo describen con cautela como intento de ataque cibernetico.',
		'ddos',
		'low',
		'resolved',
		'verified',
		'victim-provea',
		'PROVEA',
		'https://provea.org/',
		'provea.org',
		'other',
		'human_rights_organization',
		'non_profit',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2017-03-09',
		NULL,
		'2017-03-09',
		false,
		false,
		true,
		1,
		'["public_website", "human_rights_organization_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Site disruption lasted about 30 minutes.',
		false,
		'https://provea.org/actualidad/medios-alternativos-y-ongs-sufrieron-ataques-ciberneticos/',
		'["confirmed actor", "forensic confirmation of traffic source"]'::jsonb,
		'["Technique is described as DDoS by some later sources and as attempted cyberattack by contemporaneous sources."]'::jsonb,
		'["Split from the former March 2017 aggregate media/NGO DDoS record."]'::jsonb
	),
	(
		'accion-solidaria-webattack-2017-03-09',
		'Accion Solidaria pierde contenido y queda fuera de linea tras ataque web',
		'El 9 de marzo de 2017, Accion Solidaria sufrio un ataque contra su sitio web; PROVEA reporto perdida de contenido publicado y que el portal seguia fuera de la red al momento de su reporte del 15 de marzo. Se clasifica como interrupcion de servicio con posible compromiso destructivo, no como DDoS confirmado.',
		'service_disruption',
		'medium',
		'resolved',
		'verified',
		'victim-accion-solidaria',
		'Accion Solidaria',
		'https://accionsolidaria.info/',
		'accionsolidaria.info',
		'health_care',
		'human_rights_and_health_organization',
		'non_profit',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2017-03-15',
		NULL,
		'2017-03-09',
		false,
		false,
		true,
		NULL,
		'["public_website", "human_rights_and_health_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Published site content was reportedly lost and the portal remained offline as of the PROVEA report.',
		false,
		'https://provea.org/actualidad/medios-alternativos-y-ongs-sufrieron-ataques-ciberneticos/',
		'["confirmed actor", "exact downtime", "forensic confirmation of destructive action"]'::jsonb,
		'[]'::jsonb,
		'["Split from the former March 2017 aggregate media/NGO DDoS record."]'::jsonb
	),
	(
		'correo-caroni-webattack-2017-03-10',
		'Correo del Caroni saca su portal de linea tras ataque cibernetico',
		'Entre el 10 y el 11 de marzo de 2017, Correo del Caroni retiro su portal de linea tras un ataque cibernetico para proteger su informacion. El Pitazo y Efecto Cocuyo reportaron que el sitio seguia fuera de linea tras aproximadamente 17 horas.',
		'service_disruption',
		'medium',
		'resolved',
		'verified',
		'victim-correo-del-caroni',
		'Correo del Caroni',
		'https://correodelcaroni.com/',
		'correodelcaroni.com',
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2017-03-11',
		NULL,
		'2017-03-10',
		false,
		false,
		true,
		17,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Portal remained offline for at least 17 hours after the attack.',
		false,
		'https://efectococuyo.com/la-humanidad/correo-del-caroni-saca-su-portal-web-tras-un-nuevo-ataque-cibernetico/',
		'["confirmed actor", "forensic confirmation of technique"]'::jsonb,
		'[]'::jsonb,
		'["Split from the former March 2017 aggregate media/NGO DDoS record."]'::jsonb
	),
	(
		'ldlp-sebin-db-destruction-claim-2020-03',
		'Los Libertadores de la Patria reclaman destruccion de base de datos del SEBIN',
		'Los Libertadores de la Patria (@LDLP2020) afirmaron que su primer objetivo fue el SEBIN y que en marzo de 2020 destruyeron su base de datos y paralizaron sistemas durante semanas. La afirmacion se difundio publicamente en septiembre y octubre de 2020, pero no hay confirmacion oficial ni verificacion tecnica independiente.',
		'data_breach',
		'unknown',
		'disputed',
		'partially_verified',
		'gycboi5e5gwHrJFP0WLnF',
		'Servicio Bolivariano de Inteligencia Nacional (SEBIN)',
		NULL,
		NULL,
		'government',
		'intelligence_service',
		'government',
		'CWFODsg-JlpWRdeo426o8',
		'Los Libertadores de la Patria',
		'["@LDLP2020"]'::jsonb,
		'claimed_actor',
		'The group self-attributed the action and claimed to be active military members; that identity claim is unverified.',
		'2020-09-18',
		'2020-09-18',
		'2020-03-01',
		true,
		false,
		false,
		NULL,
		'["database", "internal_systems"]'::jsonb,
		'["names", "salaries", "aliases", "locations"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'high',
		'Claimed destruction of SEBIN database and claimed weeks-long operational disruption. Impact is unconfirmed.',
		false,
		'https://porlacalledelmedio.com/grupo-cibernetico-hackeo-las-bases-de-datos-del-sebin-y-la-dgcim/',
		'["official confirmation", "independent forensic validation", "exact March 2020 operation date"]'::jsonb,
		'["Public reports repeat the actor claim and third-party amplification; no official or forensic confirmation was found."]'::jsonb,
		'["Split from the former joint SEBIN/DGCIM record because the actor described a March SEBIN action and a later DGCIM action."]'::jsonb
	),
	(
		'ldlp-dgcim-db-destruction-claim-2020-09',
		'Los Libertadores de la Patria reclaman ataque contra bases de datos de la DGCIM',
		'En septiembre de 2020, Los Libertadores de la Patria (@LDLP2020) afirmaron haber atacado o destruido datos de la DGCIM, comparando el hecho con una accion previa contra el SEBIN en marzo. La cobertura amplia ocurrio el 9 y 10 de octubre de 2020. Las fuentes publicas preservan la reivindicacion, pero no verifican de forma independiente la destruccion o el alcance tecnico.',
		'data_breach',
		'unknown',
		'disputed',
		'partially_verified',
		'otkya2SH9pzm4quxp6WzN',
		'Direccion General de Contrainteligencia Militar (DGCIM)',
		'http://dgim.mil.ve/',
		'dgim.mil.ve',
		'government',
		'military_counterintelligence',
		'government',
		'CWFODsg-JlpWRdeo426o8',
		'Los Libertadores de la Patria',
		'["@LDLP2020"]'::jsonb,
		'claimed_actor',
		'The group self-attributed the action and claimed to be active military members; that identity claim is unverified.',
		'2020-10-10',
		'2020-09-18',
		'2020-09-18',
		true,
		false,
		false,
		NULL,
		'["database", "internal_systems"]'::jsonb,
		'["names", "salaries", "aliases", "locations", "detention_or_torture_site_references"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'high',
		'Claimed compromise or destruction of DGCIM data. Reported data categories include personnel details and alleged clandestine detention site information; impact is unconfirmed.',
		false,
		'https://miamidiario.com/atacaron-base-de-datos-del-sebin-los-libertadores-de-la-patria-se-atribuyeron-el-hecho/',
		'["official confirmation", "independent forensic validation", "exact operation date"]'::jsonb,
		'["Public reports repeat the actor claim and third-party amplification; no official or forensic confirmation was found."]'::jsonb,
		'["Split from the former joint SEBIN/DGCIM record because the actor described a March SEBIN action and a later DGCIM action."]'::jsonb
	),
	(
		'aporrea-ddos-2023-05-07',
		'Aporrea.org reporta ataque DDoS contra su portal en mayo de 2023',
		'El 7 de mayo de 2023, Aporrea reporto un ataque DDoS contra aporrea.org, con una renovacion del ataque el 8 de mayo despues de una pausa temporal. Espacio Publico y reportes anuales posteriores documentan el caso como parte de las violaciones digitales de 2023.',
		'ddos',
		'medium',
		'resolved',
		'verified',
		'FONXradYkhkYiqwTxqjJx',
		'Aporrea.org',
		'https://www.aporrea.org/',
		'aporrea.org',
		'communication_services',
		'digital_media',
		'non_profit',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2023-05-08',
		NULL,
		'2023-05-07',
		false,
		false,
		true,
		NULL,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'DDoS attack against the portal; exact downtime was not established in the reviewed public sources.',
		false,
		'https://espaciopublico.ong/portal-de-aporrea-sufrio-un-ataque-ddos/',
		'["exact downtime", "confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the former 2023 IPYS DDoS aggregate record."]'::jsonb
	),
	(
		'cazadores-fake-news-ddos-2023-09-14',
		'Cazadores de Fake News sufre segundo ataque DDoS en una semana',
		'El 14 de septiembre de 2023, Cazadores de Fake News sufrio un ataque DDoS que dejo temporalmente inaccesible su sitio. Espacio Publico reporto que era el segundo ataque en menos de una semana, luego de publicaciones de verificacion sobre desinformacion politica.',
		'ddos',
		'medium',
		'resolved',
		'verified',
		'victim-cazadores-fake-news',
		'Cazadores de Fake News',
		'https://www.cazadoresdefakenews.info/',
		'cazadoresdefakenews.info',
		'communication_services',
		'fact_checking',
		'non_profit',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2023-09-14',
		NULL,
		'2023-09-14',
		false,
		false,
		true,
		NULL,
		'["public_website", "fact_checking_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Portal became temporarily inaccessible during the second DDoS attack in less than a week.',
		false,
		'https://espaciopublico.ong/atacan-portal-de-cazadores-de-fake-news-por-segunda-vez-en-una-semana/',
		'["exact downtime", "confirmed actor"]'::jsonb,
		'["Victim-side comments mention a possible hacker group on social media, but no confirmed attribution was found."]'::jsonb,
		'["Split from the former 2023 IPYS DDoS aggregate record."]'::jsonb
	),
	(
		'la-gran-aldea-ddos-2023-11-23',
		'La Gran Aldea sufre ataque DDoS entre el 23 y el 25 de noviembre de 2023',
		'Desde poco despues del mediodia del 23 de noviembre hasta la tarde del 25 de noviembre de 2023, La Gran Aldea sufrio un ataque DDoS con solicitudes automatizadas dirigidas a articulos especificos. El portal se ralentizo y dos articulos quedaron inaccesibles.',
		'ddos',
		'medium',
		'resolved',
		'verified',
		'5ii4xkkSNYrE360oh-rt9',
		'La Gran Aldea',
		'https://lagranaldea.com/',
		'lagranaldea.com',
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2023-11-27',
		NULL,
		'2023-11-23',
		false,
		false,
		true,
		52,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'DDoS lasted roughly from noon on 2023-11-23 to the afternoon of 2023-11-25; site slowed and two articles became inaccessible.',
		false,
		'https://vocesdelsurunidas.org/incidentes/portal-de-la-gran-aldea-sufrio-un-ciberataque/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the former 2023 IPYS DDoS aggregate record."]'::jsonb
	),
	(
		'portuguesa-al-dia-ddos-2023-ipys',
		'IPYS registra ataque DoS/DDoS contra Portuguesa al Dia durante 2023',
		'IPYS Venezuela incluyo a Portuguesa al Dia entre los portales que estuvieron fuera de linea luego de ataques DoS/DDoS durante 2023. No se encontro una alerta publica independiente con fecha exacta durante la revision, por lo que el registro queda parcialmente verificado y fechado solo por publicacion del reporte anual.',
		'ddos',
		'unknown',
		'resolved',
		'partially_verified',
		'victim-portuguesa-al-dia',
		'Portuguesa al Dia',
		NULL,
		NULL,
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2024-05-16',
		NULL,
		NULL,
		false,
		false,
		true,
		NULL,
		'["public_website", "news_portal"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Annual IPYS report says the portal was offline after a DoS/DDoS attack; date and duration were not found in standalone public sources.',
		false,
		'https://ipysvenezuela.org/wp-content/uploads/2024/05/IPYS_ReporteDerechosDigitales-2023.pdf',
		'["standalone alert or primary victim post", "exact date", "downtime", "confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Created as a low-detail victim-level record rather than preserving the old aggregate victim."]'::jsonb
	),
	(
		'sandy-aveledo-ddos-2023-ipys',
		'IPYS registra ataque DoS/DDoS contra el sitio de Sandy Aveledo durante 2023',
		'IPYS Venezuela incluyo el sitio de la periodista Sandy Aveledo entre los portales que estuvieron fuera de linea luego de ataques DoS/DDoS durante 2023. No se encontro una alerta publica independiente con fecha exacta durante la revision, por lo que el registro queda parcialmente verificado y fechado solo por publicacion del reporte anual.',
		'ddos',
		'unknown',
		'resolved',
		'partially_verified',
		'victim-sandy-aveledo',
		'Sandy Aveledo',
		'https://sandyaveledo.net/',
		'sandyaveledo.net',
		'communication_services',
		'digital_media',
		'private',
		'UFclUDqtixWulbmulGaQ-',
		'Actor desconocido',
		'[]'::jsonb,
		'unknown',
		'No actor was publicly confirmed.',
		'2024-05-16',
		NULL,
		NULL,
		false,
		false,
		true,
		NULL,
		'["public_website", "journalist_site"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Annual IPYS report says the site was offline after a DoS/DDoS attack; date and duration were not found in standalone public sources.',
		false,
		'https://ipysvenezuela.org/wp-content/uploads/2024/05/IPYS_ReporteDerechosDigitales-2023.pdf',
		'["standalone alert or primary victim post", "exact date", "downtime", "confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Created as a low-detail victim-level record rather than preserving the old aggregate victim."]'::jsonb
	),
	(
		'roberto-deniz-false-copyright-impersonation-2023-03-02',
		'Actor desconocido suplanta a Roberto Deniz en falsas denuncias de plagio contra medios',
		'El 2 de marzo de 2023, una cuenta de correo que suplantaba al periodista Roberto Deniz fue usada para enviar falsas denuncias de plagio o copyright contra contenidos de El Nacional y Que Pasa En Venezuela. La accion derivo en restricciones temporales a publicaciones de esos medios en dias posteriores.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-roberto-deniz',
		'Roberto Deniz',
		NULL,
		NULL,
		'communication_services',
		'journalist',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-03-02',
		NULL,
		'2023-03-02',
		false,
		false,
		false,
		NULL,
		'["email", "identity_impersonation", "copyright_complaint_abuse"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Journalist identity was impersonated to file false complaints against news content.',
		false,
		'https://vocesdelsurunidas.org/incidentes/portales-de-el-nacional-y-que-pasa-en-venezuela-fueron-limitados-tras-falsa-denuncia-por-plagio%EF%BF%BC/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'el-nacional-false-copyright-restriction-2023-03-06',
		'El Nacional queda limitado por falsa denuncia enviada con identidad de Roberto Deniz',
		'El 6 de marzo de 2023, contenidos de El Nacional fueron limitados tras una falsa denuncia de plagio o copyright enviada desde una cuenta que suplantaba al periodista Roberto Deniz. IPYS/Voces del Sur documento el caso junto con una afectacion previa a Que Pasa En Venezuela.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-el-nacional',
		'El Nacional',
		'https://www.elnacional.com/',
		'elnacional.com',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-03-06',
		NULL,
		'2023-03-06',
		false,
		false,
		true,
		NULL,
		'["publishing_platform", "copyright_complaint_process"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Content was temporarily limited after a false plagiarism/copyright complaint.',
		false,
		'https://vocesdelsurunidas.org/incidentes/portales-de-el-nacional-y-que-pasa-en-venezuela-fueron-limitados-tras-falsa-denuncia-por-plagio%EF%BF%BC/',
		'["confirmed actor", "full platform moderation record"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'qpev-false-copyright-restriction-2023-03-04',
		'Que Pasa En Venezuela queda limitado por falsa denuncia de plagio',
		'Entre el 4 y el 5 de marzo de 2023, Que Pasa En Venezuela fue limitado tras una falsa denuncia de plagio o copyright enviada desde una cuenta que suplantaba al periodista Roberto Deniz.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-qpev',
		'Que Pasa En Venezuela (QPEV)',
		NULL,
		NULL,
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-03-04',
		NULL,
		'2023-03-04',
		false,
		false,
		true,
		NULL,
		'["publishing_platform", "copyright_complaint_process"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Content was temporarily limited after a false plagiarism/copyright complaint.',
		false,
		'https://vocesdelsurunidas.org/incidentes/portales-de-el-nacional-y-que-pasa-en-venezuela-fueron-limitados-tras-falsa-denuncia-por-plagio%EF%BF%BC/',
		'["confirmed actor", "full platform moderation record"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'alertas24-whatsapp-impersonation-2023-04-20',
		'Suplantan a Alertas 24 para difundir una cadena falsa por WhatsApp',
		'Entre el 20 y el 21 de abril de 2023, actores no identificados suplantaron la identidad de Alertas 24 para difundir informacion falsa en una cadena de WhatsApp.',
		'phishing',
		'low',
		'resolved',
		'verified',
		'victim-alertas24',
		'Alertas 24',
		NULL,
		NULL,
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-04-21',
		NULL,
		'2023-04-20',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "brand_impersonation"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Brand identity was misused to circulate false information through WhatsApp.',
		false,
		'https://vocesdelsurunidas.org/incidentes/suplantan-identidad-de-medio-digital-para-difundir-informacion-falsa/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'diario-panorama-domain-impersonation-2023-05-03',
		'Diario Panorama denuncia suplantacion de identidad en su dominio web',
		'Diario Panorama denuncio en mayo de 2023 una suplantacion de identidad asociada a su dominio web. IPYS/Voces del Sur documento actividad vista el 2 de enero, 10 de febrero y entre el 13 de marzo y el 15 de mayo, con denuncia publica el 3 de mayo y disponibilidad afectada el 9 de mayo.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-diario-panorama',
		'Diario Panorama',
		'https://www.panorama.com.ve/',
		'panorama.com.ve',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-05-03',
		NULL,
		'2023-05-03',
		false,
		false,
		true,
		NULL,
		'["domain", "public_website", "brand_impersonation"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Domain/brand impersonation was publicly denounced; site availability was reportedly affected in May.',
		false,
		'https://vocesdelsurunidas.org/incidentes/diario-panorama-denuncio-suplantacion-de-identidad-en-su-dominio-web/',
		'["confirmed actor", "technical details of domain control or impersonation method"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'laura-clisanchez-impersonation-2023-05-15',
		'Suplantan a Laura Clisanchez con correos y capturas falsas',
		'El 15 de mayo de 2023, actores anonimos crearon un correo fraudulento y difundieron supuestas conversaciones de WhatsApp para desacreditar a la periodista Laura Clisanchez, de Correo del Caroni. La periodista denuncio el hecho ante el Ministerio Publico el 16 de mayo.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-laura-clisanchez',
		'Laura Clisanchez',
		NULL,
		NULL,
		'communication_services',
		'journalist',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-05-16',
		NULL,
		'2023-05-15',
		false,
		false,
		false,
		NULL,
		'["email", "instagram", "whatsapp_screenshot_impersonation"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Identity impersonation and defamatory false messages targeted the journalist.',
		false,
		'https://vocesdelsurunidas.org/incidentes/dos-periodistas-fueron-objeto-de-suplantacion-de-identidad-en-plataformas-digitales/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'joel-dullroy-impersonation-2023-05-15',
		'Suplantan a Joel Dullroy con fotografia y perfil falso',
		'El 15 de mayo de 2023, IPYS/Voces del Sur reporto una suplantacion de identidad contra el periodista Joel Dullroy mediante uso de fotografia y perfil falso en plataformas digitales.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-joel-dullroy',
		'Joel Dullroy',
		NULL,
		NULL,
		'communication_services',
		'journalist',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-05-15',
		NULL,
		'2023-05-15',
		false,
		false,
		false,
		NULL,
		'["identity_impersonation", "fake_profile"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Photo/profile impersonation targeted the journalist.',
		false,
		'https://vocesdelsurunidas.org/incidentes/dos-periodistas-fueron-objeto-de-suplantacion-de-identidad-en-plataformas-digitales/',
		'["confirmed actor", "exact first creation date of fake profile"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'el-pitazo-whatsapp-phishing-2023-05-26',
		'Desconocidos suplantan a El Pitazo para pedir codigos de WhatsApp a lectores',
		'Entre el 26 de mayo y el 6 de junio de 2023, desconocidos suplantaron a El Pitazo en WhatsApp para llamar a lectores y pedir codigos de verificacion, una tecnica orientada al secuestro de cuentas.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'BAGCEL0H0arT6PwC69k3q',
		'El Pitazo',
		'https://elpitazo.net/',
		'elpitazo.net',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-06-06',
		NULL,
		'2023-05-26',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "reader_groups", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Impersonators contacted readers and requested WhatsApp verification codes.',
		false,
		'https://vocesdelsurunidas.org/incidentes/desconocidos-suplantaron-la-identidad-de-el-pitazo-para-pedir-informacion-a-lectores/',
		'["confirmed actor", "number of contacted readers"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'el-nacional-whatsapp-phishing-2023-06-12',
		'El Nacional alerta sobre llamadas falsas para pedir codigos de WhatsApp',
		'El 12 de junio de 2023, El Nacional alerto que no llamaba a usuarios para pedir codigos de activacion de WhatsApp, en respuesta a intentos de suplantacion orientados al robo de cuentas.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-el-nacional',
		'El Nacional',
		'https://www.elnacional.com/',
		'elnacional.com',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'El Nacional did not identify a confirmed actor.',
		'2023-06-12',
		NULL,
		'2023-06-12',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Impersonators used calls requesting WhatsApp activation codes.',
		false,
		'https://www.elnacional.com/2023/06/el-nacional-no-llama-a-nadie-para-pedir-que-activen-un-codigo-en-whatsapp-alerta-con-los-estafadores/',
		'["confirmed actor", "exact first call date"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'laura-clisanchez-impersonation-2023-06-19',
		'Nueva cuenta en Instagram vuelve a desacreditar a Laura Clisanchez',
		'El 19 de junio de 2023, una cuenta de Instagram volvio a suplantar o desacreditar a la periodista Laura Clisanchez con contenido falso, segun IPYS/Voces del Sur y Correo del Caroni.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-laura-clisanchez',
		'Laura Clisanchez',
		NULL,
		NULL,
		'communication_services',
		'journalist',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-06-21',
		NULL,
		'2023-06-19',
		false,
		false,
		false,
		NULL,
		'["instagram", "identity_impersonation", "defamation"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Second public impersonation/defamation episode against the journalist.',
		false,
		'https://vocesdelsurunidas.org/incidentes/nuevamente-cuenta-en-instagram-desacredita-a-periodista-de-bolivar/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'rdn-whatsapp-phishing-2023-07-21',
		'Red Digital Noticias es suplantado por WhatsApp para pedir codigos de verificacion',
		'El 21 de julio de 2023, Red Digital Noticias (RDN) fue uno de los medios suplantados por WhatsApp para pedir codigos de verificacion a usuarios, segun IPYS/Voces del Sur.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-rdn-venezuela',
		'Red Digital Noticias (RDN)',
		'https://rdnvenezuela.com/',
		'rdnvenezuela.com',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-07-21',
		NULL,
		'2023-07-21',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Medium identity was impersonated to request WhatsApp verification codes.',
		false,
		'https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'correo-caroni-whatsapp-phishing-2023-08-14',
		'Correo del Caroni es suplantado por WhatsApp para pedir codigos de verificacion',
		'El 14 de agosto de 2023, Correo del Caroni fue suplantado por WhatsApp para pedir codigos de verificacion a usuarios, segun IPYS/Voces del Sur.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-correo-del-caroni',
		'Correo del Caroni',
		'https://correodelcaroni.com/',
		'correodelcaroni.com',
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-08-14',
		NULL,
		'2023-08-14',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Medium identity was impersonated to request WhatsApp verification codes.',
		false,
		'https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'radio-fe-alegria-whatsapp-phishing-2023-08-14',
		'Radio Fe y Alegria Noticias es suplantado por WhatsApp',
		'El 14 de agosto de 2023, Radio Fe y Alegria Noticias fue uno de los medios suplantados por WhatsApp para pedir codigos de verificacion a usuarios, segun IPYS/Voces del Sur.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-radio-fe-alegria-noticias',
		'Radio Fe y Alegria Noticias',
		'https://www.radiofeyalegrianoticias.com/',
		'radiofeyalegrianoticias.com',
		'communication_services',
		'digital_media',
		'non_profit',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-08-14',
		NULL,
		'2023-08-14',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Medium identity was impersonated to request WhatsApp verification codes.',
		false,
		'https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'qpev-whatsapp-phishing-2023-08-16',
		'Que Pasa En Venezuela es suplantado por WhatsApp',
		'El 16 de agosto de 2023, Que Pasa En Venezuela fue uno de los medios suplantados por WhatsApp para pedir codigos de verificacion a usuarios, segun IPYS/Voces del Sur.',
		'phishing',
		'medium',
		'resolved',
		'verified',
		'victim-qpev',
		'Que Pasa En Venezuela (QPEV)',
		NULL,
		NULL,
		'communication_services',
		'digital_media',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'IPYS/Voces del Sur did not identify a confirmed actor.',
		'2023-08-16',
		NULL,
		'2023-08-16',
		false,
		false,
		false,
		NULL,
		'["whatsapp", "verification_code_phishing"]'::jsonb,
		'["phone_numbers"]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Medium identity was impersonated to request WhatsApp verification codes.',
		false,
		'https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/',
		'["confirmed actor"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate."]'::jsonb
	),
	(
		'melanio-escobar-manipulated-video-2023-11-28',
		'Manipulan video del periodista Melanio Escobar para desacreditarlo',
		'El 28 de noviembre de 2023, IPYS/Voces del Sur reporto que simpatizantes oficialistas manipularon un video del periodista Melanio Escobar para desacreditarlo. El video original era una parodia publicada el 25 de noviembre y la denuncia publica ocurrio el 27 de noviembre.',
		'other',
		'medium',
		'resolved',
		'verified',
		'victim-melanio-escobar',
		'Melanio Escobar',
		NULL,
		NULL,
		'communication_services',
		'journalist',
		'private',
		'_IFDca8PxHjCsqQLMGiKw',
		'Actores desconocidos',
		'[]'::jsonb,
		'suspected_actor',
		'Sources describe pro-government sympathizers, but no accountable operator was confirmed.',
		'2023-11-28',
		NULL,
		'2023-11-27',
		false,
		false,
		false,
		NULL,
		'["social_media", "video_manipulation", "identity_impersonation"]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'medium',
		'Manipulated video was used to impersonate or discredit the journalist.',
		false,
		'https://vocesdelsurunidas.org/incidentes/simpatizantes-oficialistas-manipularon-video-del-periodista-melanio-escobar/',
		'["confirmed operator identity"]'::jsonb,
		'[]'::jsonb,
		'["Split from the annual IPYS 2023 impersonation aggregate.", "Actor wording remains cautious; pro-government sympathizers are described by sources but not tied to a confirmed organization."]'::jsonb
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
FROM _audit_incidents
ON CONFLICT (id) DO UPDATE
SET
	title = EXCLUDED.title,
	description = EXCLUDED.description,
	incident_type = EXCLUDED.incident_type,
	impact_level = EXCLUDED.impact_level,
	incident_status = EXCLUDED.incident_status,
	verification_status = EXCLUDED.verification_status,
	updated_at = now();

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
FROM _audit_incidents
ON CONFLICT (incident_id, victim_id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary
)
SELECT
	id,
	attacker_id,
	attacker_name,
	COALESCE(attacker_aliases, '[]'::jsonb),
	incident_role::incident_role,
	observed_summary
FROM _audit_incidents
WHERE attacker_id IS NOT NULL
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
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
FROM _audit_incidents
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
	updated_at = now();

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	estimated_downtime_hours,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	exposed_record_count,
	affected_person_count,
	victim_risk_rating,
	impact_description
)
SELECT
	id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	estimated_downtime_hours,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	exposed_record_count,
	affected_person_count,
	victim_risk_rating::victim_risk_rating,
	impact_description
FROM _audit_incidents
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	estimated_downtime_hours = EXCLUDED.estimated_downtime_hours,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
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
	'data-audit-2026-07-06'
FROM _audit_incidents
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

INSERT INTO _audit_sources (
	incident_id,
	display_order,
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
SELECT
	id,
	1,
	strongest_source_url,
	'Primary source for normalized incident',
	'Source listed in analyst notes',
	publicly_reported_at,
	CASE
		WHEN strongest_source_url LIKE '%darkforums%' THEN 'threat_actor_claim'
		WHEN strongest_source_url LIKE '%vocesdelsur%' OR strongest_source_url LIKE '%ipys%' OR strongest_source_url LIKE '%provea%' THEN 'official_statement'
		ELSE 'media_report'
	END,
	'primary',
	CASE WHEN verification_status = 'verified' THEN 'high' ELSE 'medium' END,
	jsonb_build_array(title, victim_name, incident_type),
	'es',
	NULL,
	'Primary or strongest public source selected during the 2026-07-06 aggregate incident normalization audit.'
FROM _audit_incidents;

-- Add selected corroborating sources where one source alone does not carry the
-- key correction.
INSERT INTO _audit_sources (
	incident_id,
	display_order,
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
	('anonvz-atmb-op15o-defacement-2013-10-16', 2, 'https://www.elhacker.net/trucos_google15.html', 'Spanish repost of Op15O targets', 'elhacker.net', '2013-10-16', 'media_report', 'corroborating', 'medium', '["Op15O", "ATMB", "policiamunicipalvargas.gob.ve", "atmb.mil.ve", "etm.mil.ve"]'::jsonb, 'es', 'Forum/repost source; useful for corroborating target list only.', 'Corroborates Spanish-language target names for #Op15O.'),
	('anonvz-policia-vargas-op15o-defacement-2013-10-16', 2, 'https://www.elhacker.net/trucos_google15.html', 'Spanish repost of Op15O targets', 'elhacker.net', '2013-10-16', 'media_report', 'corroborating', 'medium', '["Op15O", "Policia Municipal de Vargas", "policiamunicipalvargas.gob.ve"]'::jsonb, 'es', 'Forum/repost source; useful for corroborating target list only.', 'Corroborates Spanish-language target names for #Op15O.'),
	('lulzsecperu-psuv-twitter-takeover-2014-02-14', 2, 'https://diariocorreo.pe/mundo/hackers-peruanos-capturan-twitter-del-partid-50419/', 'Hackers peruanos capturan Twitter del partido PSUV', 'Diario Correo', '2014-02-14', 'media_report', 'corroborating', 'high', '["LulzSecPeru", "@PartidoPSUV", "2014-02-14", "20:42"]'::jsonb, 'es', NULL, 'Contemporaneous report with actor and timing details.'),
	('lulzsecperu-psuv-twitter-takeover-2014-02-14', 3, 'https://socialgeek.co/noticias/hackean-twitter-del-partido-partido-socialista-unido-venezuela-psuv/', 'Hackean Twitter del PSUV', 'SocialGeek', '2014-02-14', 'media_report', 'corroborating', 'medium', '["LulzSecPeru", "PSUV Twitter", "embedded tweets"]'::jsonb, 'es', 'Embedded tweet dates can render as 2014-02-15 depending on timezone.', 'Corroborates the account takeover and public attacker messaging.'),
	('kapustkiy-gdc-data-breach-2017-01-14', 2, 'https://www.hackmageddon.com/2017/01/30/1-15-january-2017-cyber-attacks-timeline/', '1-15 January 2017 Cyber Attacks Timeline', 'Hackmageddon', '2017-01-30', 'security_research', 'corroborating', 'medium', '["2017-01-14", "Kapustkiy", "gdc.gob.ve", "LFI", "SQLi"]'::jsonb, 'en', 'Timeline source repeats the public reporting.', 'Corroborates the GDC target and date.'),
	('kapustkiy-sunaval-data-breach-2017-01-14', 2, 'https://www.sunaval.gob.ve/wp-content/eridu/documentos/ecofinmer/informes%20anuales/infoanual15.pdf', 'SUNAVAL Informe Anual 2015', 'SUNAVAL', '2015-01-01', 'official_statement', 'context', 'medium', '["www.snv.gob.ve", "SUNAVAL official domain history"]'::jsonb, 'es', 'Official report predates the incident and supports entity/domain normalization, not compromise.', 'Confirms snv.gob.ve as a SUNAVAL asset.'),
	('caraota-digital-cyberattack-2017-03-08', 2, 'https://www.caracaschronicles.com/2017/03/12/ddosgemony-civil-society-websites-attack/', 'DDoSgemony: Civil society websites under attack', 'Caracas Chronicles', '2017-03-12', 'media_report', 'corroborating', 'high', '["Caraota Digital", "12 hours offline", "March 2017 wave"]'::jsonb, 'en', NULL, 'English-language corroboration of the March 2017 wave and Caraota impact.'),
	('el-pitazo-ddos-2017-03-09', 2, 'https://latamjournalismreview.org/articles/freedom-of-the-press-also-targeted-virtually-in-venezuela-where-cyberattacks-can-force-independent-sites-offline/', 'Freedom of the press also targeted virtually in Venezuela', 'LatAm Journalism Review', '2017-03-01', 'media_report', 'corroborating', 'high', '["El Pitazo", "2017-03-09", "DDoS", "17 hours offline"]'::jsonb, 'en', NULL, 'Corroborates El Pitazo timeline and impact.'),
	('provea-ddos-attempt-2017-03-09', 2, 'https://www.oas.org/es/cidh/informes/pdfs/Venezuela2018-es.pdf', 'Informe de Pais Venezuela', 'CIDH/OEA', '2018-01-01', 'public_record', 'corroborating', 'high', '["PROVEA", "DDoS", "March 2017"]'::jsonb, 'es', 'Later human-rights report; useful for classification but not technical detail.', 'Supports listing PROVEA among DDoS/DoS affected organizations.'),
	('accion-solidaria-webattack-2017-03-09', 2, 'https://espaciopublico.ong/informe-2017-situacion-del-derecho-a-la-libertad-de-expresion-html/', 'Informe 2017 Libertad de Expresion', 'Espacio Publico', '2018-01-01', 'public_record', 'corroborating', 'high', '["Accion Solidaria", "sitio fuera de linea", "medicamentos"]'::jsonb, 'es', NULL, 'Corroborates human-rights impact context.'),
	('correo-caroni-webattack-2017-03-10', 2, 'https://elpitazo.net/sucesos/le-toco-el-turno-al-correo-del-caroni-en-los-ataques-ciberneticos/', 'Le toco el turno al Correo del Caroni en los ataques ciberneticos', 'El Pitazo', '2017-03-11', 'media_report', 'corroborating', 'high', '["Correo del Caroni", "17 horas fuera de linea", "2017-03-10"]'::jsonb, 'es', NULL, 'Provides victim-specific chronology and downtime.'),
	('ldlp-sebin-db-destruction-claim-2020-03', 2, 'https://lapatilla.com/2020/10/10/grupo-cibernetico-se-atribuye-ataques-a-los-sistemas-informaticos-del-sebin-y-la-dgcim/', 'Grupo cibernetico se atribuye ataques contra SEBIN y DGCIM', 'La Patilla', '2020-10-10', 'media_report', 'corroborating', 'high', '["Los Libertadores de la Patria", "SEBIN", "DGCIM", "claim"]'::jsonb, 'es', 'Repeats actor claims without independent technical validation.', 'Corroborates actor identity and campaign framing.'),
	('ldlp-dgcim-db-destruction-claim-2020-09', 2, 'https://elpolitico.com/hackers-se-atribuyen-entrada-en-las-bases-de-datos-de-policias-politicas-venezolana/', 'Hackers se atribuyen entrada en bases de datos de policias politicas venezolanas', 'El Politico', '2020-09-24', 'media_report', 'corroborating', 'medium', '["DGCIM", "SEBIN", "no official confirmation"]'::jsonb, 'es', 'Explicitly notes lack of official reaction or independent confirmation.', 'Supports cautious verification status.'),
	('aporrea-ddos-2023-05-07', 2, 'https://www.oas.org/es/cidh/docs/anual/2023/capitulos/ia2023_cap_4b_venezuela_spa.pdf', 'Informe Anual 2023 capitulo Venezuela', 'CIDH/OEA', '2024-01-01', 'public_record', 'corroborating', 'high', '["Aporrea", "2023-05-07", "DDoS"]'::jsonb, 'es', NULL, 'Corroborates the Aporrea DDoS in a public annual report.'),
	('cazadores-fake-news-ddos-2023-09-14', 2, 'https://freedomhouse.org/country/venezuela/freedom-net/2024', 'Venezuela Freedom on the Net 2024', 'Freedom House', '2024-01-01', 'security_research', 'corroborating', 'high', '["Cazadores de Fake News", "2023-09-14", "DDoS"]'::jsonb, 'en', NULL, 'English-language corroboration of the Cazadores DDoS.'),
	('la-gran-aldea-ddos-2023-11-23', 2, 'https://espaciopublico.ong/atacan-portal-web-del-medio-la-gran-aldea/', 'Atacan portal web del medio La Gran Aldea', 'Espacio Publico', '2023-11-27', 'media_report', 'corroborating', 'high', '["La Gran Aldea", "2023-11-23", "DDoS"]'::jsonb, 'es', NULL, 'Corroborates La Gran Aldea timeline and impact.'),
	('portuguesa-al-dia-ddos-2023-ipys', 2, 'https://talcualdigital.com/ipys-venezuela-46-portales-web-fueron-bloqueados-por-proveedoras-de-internet-en-2023/', 'IPYS Venezuela: 46 portales web fueron bloqueados en 2023', 'TalCual', '2024-05-17', 'media_report', 'corroborating', 'medium', '["Portuguesa al Dia", "DoS/DDoS", "2023"]'::jsonb, 'es', 'Derivative summary of IPYS annual report.', 'Corroborates that media summaries repeated the IPYS naming.'),
	('sandy-aveledo-ddos-2023-ipys', 2, 'https://www.aporrea.org/medios/n393024.html', 'Reporte sobre bloqueos y ataques digitales 2023', 'Aporrea', '2024-05-17', 'media_report', 'corroborating', 'medium', '["Sandy Aveledo", "DoS/DDoS", "2023"]'::jsonb, 'es', 'Derivative summary of IPYS annual report.', 'Corroborates that media summaries repeated the IPYS naming.'),
	('diario-panorama-domain-impersonation-2023-05-03', 2, 'https://ipysvenezuela.org/wp-content/uploads/2024/05/IPYS_ReporteDerechosDigitales-2023.pdf', 'Reporte Derechos Digitales 2023', 'IPYS Venezuela', '2024-05-16', 'official_statement', 'context', 'high', '["Diario Panorama", "suplantacion", "2023"]'::jsonb, 'es', NULL, 'Annual context for the impersonation category.'),
	('melanio-escobar-manipulated-video-2023-11-28', 2, 'https://ipysvenezuela.org/wp-content/uploads/2024/05/IPYS_ReporteDerechosDigitales-2023.pdf', 'Reporte Derechos Digitales 2023', 'IPYS Venezuela', '2024-05-16', 'official_statement', 'context', 'high', '["Melanio Escobar", "video manipulado", "2023"]'::jsonb, 'es', NULL, 'Annual context for the impersonation category.');

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
SELECT
	'audit-src-' || incident_id || '-' || display_order,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	source_category::source_category,
	evidence_purpose::evidence_purpose,
	confidence_level::confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
FROM _audit_sources
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

INSERT INTO _audit_events (
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type,
	description
)
SELECT
	'audit-event-' || id || '-1',
	id,
	1,
	primary_timeline_date,
	CASE
		WHEN attacker_claimed_at IS NOT NULL AND attacker_claimed_at = primary_timeline_date THEN 'claim'
		WHEN incident_type IN ('data_breach', 'phishing', 'account_takeover') THEN 'compromise'
		ELSE 'discovery'
	END,
	'Primary timeline event from aggregate incident normalization audit: ' || title
FROM _audit_incidents
WHERE primary_timeline_date IS NOT NULL;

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
FROM _audit_events
ON CONFLICT (incident_id, sequence) DO UPDATE
SET
	occurred_at = EXCLUDED.occurred_at,
	event_type = EXCLUDED.event_type,
	description = EXCLUDED.description,
	updated_at = now();

-- Normalize records that should remain aggregate rather than be split.
UPDATE incidents
SET
	title = 'OpVenezuela 2014: Anonymous y aliados reclaman ataques contra sitios oficiales venezolanos',
	description = 'Entre el 13 y el 17 de febrero de 2014, actores asociados a Anonymous, capitulos sudamericanos y marcas LulzSec reclamaron ataques contra sitios oficiales venezolanos durante #OpVenezuela. El gobierno venezolano afirmo que 61 paginas oficiales fueron atacadas en 48 horas, con DDoS, defacements y borrado de contenidos. Las fuentes publicas nombran algunos dominios o instituciones, pero no permiten convertir la cifra de 61 paginas en 61 incidentes verificados. La toma de la cuenta @PartidoPSUV por LulzSecPeru se separo en un incidente propio porque tuvo victima, tecnica y actor especificos.',
	incident_type = 'defacement',
	impact_level = 'medium',
	incident_status = 'resolved',
	verification_status = 'verified',
	updated_at = now()
WHERE id = 'tAywzFCALYrs94_kFuqHZ';

UPDATE incident_victims
SET
	name = 'Gobierno de Venezuela (sitios oficiales afectados durante #OpVenezuela 2014)',
	sector = 'government',
	industry = 'government_websites',
	organization_type = 'government',
	updated_at = now()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
		'audit-src-tAywzFCALYrs94_kFuqHZ-6',
		'tAywzFCALYrs94_kFuqHZ',
		6,
		'https://www.con-cafe.com/2014/02/13/tango-asi-anuncia-anonymous-ataques-webs-del-estado/',
		'TANGO: asi anuncia Anonymous ataques a webs del Estado',
		'Con-Cafe',
		'2014-02-13',
		'media_report',
		'corroborating',
		'medium',
		'["conatel.gob.ve", "mpprij.gob.ve", "fgma.gov.ve", "merida.gov.ve", "sudebip.mpf.gob.ve", "funtha.gov.ve", "Anonymous", "OpVenezuela"]'::jsonb,
		'es',
		'Source names claimed web targets but gives limited per-domain impact detail.',
		'Supports keeping the website wave as a named but not fully split aggregate.'
	)
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incidents
SET
	title = 'Actor no identificado desfigura portales de embajadas venezolanas alojados por Cancilleria',
	description = 'El 7 de febrero de 2019, portales de embajadas venezolanas alojados en infraestructura de la Cancilleria/MPPRE publicaron comunicados falsos de apoyo a Juan Guaido. Fuentes nombran once paises afectados, con formulas como al menos diez o mas de diez: Argentina, Mexico, Brasil, Colombia, Rusia, Canada, Uruguay, Guatemala, Italia, Egipto y Costa Rica. La evidencia apunta a un compromiso compartido de infraestructura del MPPRE, no a once intrusiones independientes contra embajadas separadas. No se encontro una reivindicacion creible de un actor concreto.',
	incident_type = 'defacement',
	impact_level = 'medium',
	incident_status = 'resolved',
	verification_status = 'verified',
	updated_at = now()
WHERE id = 'QuzKZquBrCgGtzx2rzXUJ';

UPDATE incident_attackers
SET
	incident_role = 'unknown',
	observed_summary = 'No credible public actor claim was found. Sources describe pro-Guaido messages, but that is content/context rather than attribution.',
	updated_at = now()
WHERE incident_id = 'QuzKZquBrCgGtzx2rzXUJ';

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	victim_risk_rating,
	impact_description
)
VALUES (
	'QuzKZquBrCgGtzx2rzXUJ',
	false,
	false,
	true,
	'["public_website", "embassy_portals", "MPPRE_web_hosting"]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'medium',
	'Embassy portals displayed false communiques and were taken down or had online publication suspended while cybersecurity was restored.'
)
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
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
VALUES (
	'QuzKZquBrCgGtzx2rzXUJ',
	true,
	'https://efectococuyo.com/politica/denuncian-hackeo-de-paginas-web-de-al-menos-diez-embajadas-de-venezuela/',
	'["confirmed actor identity", "exact hostname confirmation for each named country"]'::jsonb,
	'["Sources name countries more consistently than exact domains; AP also reported eeuu.embajada.gob.ve down but not defaced, so it is not counted as a confirmed defacement target."]'::jsonb,
	'["Kept as one MPPRE/Cancilleria infrastructure incident after source review; splitting by embassy would overcount one shared compromise.", "Sources name eleven countries with wording ranging from at least ten to more than ten."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
	('audit-src-QuzKZquBrCgGtzx2rzXUJ-4', 'QuzKZquBrCgGtzx2rzXUJ', 4, 'https://espaciopublico.ong/hackean-mas-de-10-portales-de-embajadas-venezolanas-en-el-mundo/', 'Hackean mas de 10 portales de embajadas venezolanas', 'Espacio Publico', '2019-02-08', 'media_report', 'corroborating', 'high', '["2019-02-07", "mas de diez portales", "once embajadas afectadas"]'::jsonb, 'es', NULL, 'Corroborates the country list and affected-portal count.'),
	('audit-src-QuzKZquBrCgGtzx2rzXUJ-5', 'QuzKZquBrCgGtzx2rzXUJ', 5, 'https://www.ksl.com/article/news/world/the-latest-puerto-rico-says-aid-en-route-to-venezuela/46485618', 'AP live update on Venezuelan embassy websites', 'Associated Press / KSL', '2019-02-07', 'media_report', 'corroborating', 'high', '["Foreign ministry statement", "Argentina", "Mexico", "websites hacked in several countries", "online content paused"]'::jsonb, 'en', NULL, 'English-language corroboration including official foreign ministry response.'),
	('audit-src-QuzKZquBrCgGtzx2rzXUJ-6', 'QuzKZquBrCgGtzx2rzXUJ', 6, 'https://freedomhouse.org/country/venezuela/freedom-net/2019', 'Venezuela Freedom on the Net 2019', 'Freedom House', '2019-01-01', 'security_research', 'context', 'high', '["February 7 2019", "at least ten Venezuelan embassies", "pro-Guaido messages"]'::jsonb, 'en', NULL, 'Annual context for the embassy web compromise.')
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incidents
SET
	title = 'TeamHDP/System Failure filtra registros de la DGCIM; SEBIN queda como mencion secundaria',
	description = 'En septiembre y octubre de 2021, TeamHDP/System Failure divulgo o entrego a medios registros vinculados principalmente a la Direccion General de Contrainteligencia Militar (DGCIM), incluyendo perfiles, ubicaciones, tareas y planes de trabajo de agentes de contrainteligencia. Una fuente de septiembre de 2021 menciona tambien al SEBIN, pero la evidencia publica detallada se concentra en DGCIM y contrainteligencia militar. Por eso el SEBIN se conserva como mencion contextual en notas y fuentes, no como victima confirmada separada de este incidente.',
	incident_type = 'data_breach',
	impact_level = 'high',
	incident_status = 'resolved',
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = '5xd-GbXZCXHIOY7XjyAU0';

DELETE FROM incident_victims
WHERE incident_id = '5xd-GbXZCXHIOY7XjyAU0'
	AND victim_id = 'gycboi5e5gwHrJFP0WLnF';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2021-09-14',
	attacker_claimed_at = '2021-09-13',
	primary_timeline_date = '2021-09-14',
	updated_at = now()
WHERE incident_id = '5xd-GbXZCXHIOY7XjyAU0';

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	victim_risk_rating,
	impact_description
)
VALUES (
	'5xd-GbXZCXHIOY7XjyAU0',
	true,
	false,
	false,
	'["counterintelligence_database", "military_intelligence_records"]'::jsonb,
	'["agent_profiles", "locations", "tasks", "work_plans", "alleged_foreign_operation_records"]'::jsonb,
	'["pdf", "documents"]'::jsonb,
	'high',
	'Public reports describe leaked DGCIM/counterintelligence records, including profiles, locations, tasks and alleged intelligence materials. Independent forensic confirmation was not found.'
)
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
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
VALUES (
	'5xd-GbXZCXHIOY7XjyAU0',
	false,
	'https://www.dataconfirmada.com/archivos-confidenciales-de-la-dgcim-extraidos-por-el-teamhdp-disparan-alarmas-de-autoridades-colombianas/',
	'["official confirmation", "independent forensic confirmation", "separate SEBIN-only dataset evidence"]'::jsonb,
	'["Cyber Shafarat titles the event as DGCIM and SEBIN, but detailed public reporting primarily supports DGCIM/counterintelligence records."]'::jsonb,
	'["Do not split this into a standalone SEBIN incident on current public evidence.", "Do not conflate with the separate June 2022 TeamHDP Ministry of Defense / Armada leak.", "Avoid republishing personal identifiers from leaked files."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
	('audit-src-5xd-GbXZCXHIOY7XjyAU0-5', '5xd-GbXZCXHIOY7XjyAU0', 5, 'https://www.dataconfirmada.com/archivos-confidenciales-de-la-dgcim-extraidos-por-el-teamhdp-disparan-alarmas-de-autoridades-colombianas/', 'Archivos confidenciales de la DGCIM extraidos por TeamHDP', 'DataConfirmada', '2021-09-01', 'media_report', 'primary', 'high', '["DGCIM", "TeamHDP", "archivos confidenciales", "perfiles", "ubicaciones", "planes de trabajo"]'::jsonb, 'es', 'Publication date is month-level in the accessible page context; exact day not required for source relevance.', 'Strongest victim-specific source for DGCIM records.'),
	('audit-src-5xd-GbXZCXHIOY7XjyAU0-6', '5xd-GbXZCXHIOY7XjyAU0', 6, 'https://thefreedompost.com/2021/09/14/grupo-de-hackers-venezolanos-filtran-informacion-sobre-agentes-del-dgcim-haciendo-trabajos-de-inteligencia-en-colombia/', 'Grupo de hackers venezolanos filtran informacion sobre agentes del DGCIM', 'The Freedom Post', '2021-09-14', 'media_report', 'corroborating', 'medium', '["DGCIM", "Colombia", "TeamHDP/System Failure", "agentes"]'::jsonb, 'es', 'Opposition/activist media source; useful as corroboration, not forensic proof.', 'Corroborates DGCIM-specific reporting and date.'),
	('audit-src-5xd-GbXZCXHIOY7XjyAU0-7', '5xd-GbXZCXHIOY7XjyAU0', 7, 'https://www.abcnoticias.net/system-failure-teamhdp-hackea-direccion-naval-de-inteligencia-militar-de-la-fanb/', 'System Failure TeamHDP hackea Direccion Naval de Inteligencia Militar', 'ABC Noticias', '2021-09-13', 'media_report', 'context', 'medium', '["System Failure", "TeamHDP", "Direccion Naval de Inteligencia Militar", "campaign context"]'::jsonb, 'es', 'Related TeamHDP campaign claim; not used to prove a SEBIN breach.', 'Context for the TeamHDP/System Failure activity window.')
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

-- The existing CEV and COFAVIC records are already separate; only normalize the
-- CEV verification notes so it no longer depends on the deleted aggregate wave.
UPDATE incidents
SET
	title = 'Hackeo de la pagina web de la Conferencia Episcopal Venezolana',
	description = 'El 10 de marzo de 2017, la Conferencia Episcopal Venezolana denuncio que su pagina web habia sido hackeada y que su equipo tecnico trabajaba para recuperarla. El hecho ocurrio durante la misma semana de ataques contra medios y organizaciones venezolanas, pero se conserva como incidente separado por victima y fecha.',
	verification_status = 'verified',
	updated_at = now()
WHERE id = 'syaXlJl-MeXqCHWSKKOoI';

UPDATE incident_victims
SET
	name = 'Conferencia Episcopal Venezolana (CEV)',
	updated_at = now()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

-- Split named N33 account-takeover victims while preserving the original row as
-- a campaign summary for the broader 30+ cases reported by Espacio Publico/CPJ.
INSERT INTO attackers (
	id,
	name,
	aliases,
	actor_type,
	profile_summary,
	known_malware_types,
	known_malware_families,
	known_variants,
	known_attack_vectors
)
VALUES (
	'attacker-n33',
	'N33',
	'["N33", "Juan Almeida Morgado (alleged identity)"]'::jsonb,
	'hacktivist',
	'Pro-government hacker identity reported in 2011-2012 account takeovers against Venezuelan journalists, writers and activists. Public claims of state/SEBIN links are treated as allegations or assessments, not confirmed attribution.',
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'["social_media_account_takeover", "phishing", "credential_theft", "keylogging"]'::jsonb
)
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	actor_type = EXCLUDED.actor_type,
	profile_summary = EXCLUDED.profile_summary,
	known_attack_vectors = EXCLUDED.known_attack_vectors,
	updated_at = now();

CREATE TEMP TABLE _n33_child_incidents (
	id text PRIMARY KEY,
	victim_id text NOT NULL,
	victim_name text NOT NULL,
	industry text NOT NULL,
	title text NOT NULL,
	description text NOT NULL,
	primary_timeline_date date NOT NULL,
	publicly_reported_at date NOT NULL,
	impact_description text NOT NULL
) ON COMMIT DROP;

INSERT INTO _n33_child_incidents (
	id,
	victim_id,
	victim_name,
	industry,
	title,
	description,
	primary_timeline_date,
	publicly_reported_at,
	impact_description
)
VALUES
	('n33-ibeyise-pacheco-twitter-2011-09', 'victim-ibeyise-pacheco', 'Ibeyise Pacheco', 'journalist', 'N33 toma la cuenta de Twitter de la periodista Ibeyise Pacheco', 'En 2011, el grupo progubernamental N33 fue reportado entre los responsables de secuestros de cuentas de Twitter contra periodistas y opositores venezolanos. CPJ y Americas Quarterly nombran a Ibeyise Pacheco entre las victimas. El registro individual conserva la victima nombrada; la fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como fecha de referencia.', '2011-09-02', '2012-08-01', 'Cuenta de Twitter secuestrada o usada sin autorizacion para difundir mensajes progubernamentales, insultos o amenazas, segun reportes sobre la campana N33.'),
	('n33-leonardo-padron-twitter-2011-09', 'victim-leonardo-padron', 'Leonardo Padron', 'writer', 'N33 toma la cuenta de Twitter del escritor Leonardo Padron', 'En 2011, el grupo N33 fue reportado en secuestros de cuentas de Twitter contra figuras criticas del chavismo. CPJ, Americas Quarterly y AP/CBS nombran a Leonardo Padron entre las victimas. La fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como referencia.', '2011-09-02', '2011-09-13', 'Cuenta de Twitter secuestrada o usada sin autorizacion dentro de la campana N33.'),
	('n33-nelson-bocaranda-twitter-2011-09', 'victim-nelson-bocaranda', 'Nelson Bocaranda', 'journalist', 'N33 toma la cuenta de Twitter del periodista Nelson Bocaranda', 'En 2011, CPJ y Americas Quarterly nombraron a Nelson Bocaranda entre las victimas de secuestros de cuentas atribuidos al grupo N33. La fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como referencia.', '2011-09-02', '2012-08-01', 'Cuenta de Twitter secuestrada o usada sin autorizacion dentro de la campana N33.'),
	('n33-berenice-gomez-twitter-2011-09', 'victim-berenice-gomez', 'Berenice Gomez', 'journalist', 'N33 toma la cuenta de Twitter de la periodista Berenice Gomez', 'En 2011, CPJ y Americas Quarterly nombraron a Berenice Gomez entre las victimas de secuestros de cuentas atribuidos al grupo N33. La fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como referencia.', '2011-09-02', '2012-08-01', 'Cuenta de Twitter secuestrada o usada sin autorizacion dentro de la campana N33.'),
	('n33-luis-carlos-diaz-twitter-2011-09', 'victim-luis-carlos-diaz', 'Luis Carlos Diaz', 'journalist', 'N33 toma la cuenta de Twitter del periodista Luis Carlos Diaz', 'En 2011-2012, CPJ y Americas Quarterly nombraron a Luis Carlos Diaz entre las victimas de secuestros de cuentas o ataques digitales atribuidos a N33. La fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como referencia.', '2011-09-02', '2012-08-01', 'Cuenta de Twitter secuestrada o usada sin autorizacion dentro de la campana N33.'),
	('n33-rocio-san-miguel-twitter-2011-09', 'victim-rocio-san-miguel', 'Rocio San Miguel', 'human_rights_and_security_research', 'N33 toma la cuenta de Twitter de Rocio San Miguel', 'En 2011, AP/CBS nombro a Rocio San Miguel entre las criticas de Hugo Chavez afectadas por secuestros de cuentas atribuidos al grupo N33. La fecha exacta de toma de la cuenta no fue establecida publicamente y se usa la fecha del comunicado de N33 como referencia.', '2011-09-02', '2011-09-13', 'Cuenta de Twitter secuestrada o usada sin autorizacion dentro de la campana N33.');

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
	victim_id,
	victim_name,
	NULL,
	NULL,
	CASE
		WHEN industry = 'human_rights_and_security_research' THEN 'other'
		ELSE 'communication_services'
	END::victim_sector,
	industry,
	'private'::organization_type,
	'[]'::jsonb
FROM _n33_child_incidents
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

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
	'account_takeover'::incident_type,
	'medium'::impact_level,
	'resolved'::incident_status,
	'verified'::verification_status
FROM _n33_child_incidents
ON CONFLICT (id) DO UPDATE
SET
	title = EXCLUDED.title,
	description = EXCLUDED.description,
	incident_type = EXCLUDED.incident_type,
	impact_level = EXCLUDED.impact_level,
	incident_status = EXCLUDED.incident_status,
	verification_status = EXCLUDED.verification_status,
	updated_at = now();

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	sector,
	industry,
	organization_type
)
SELECT
	id,
	victim_id,
	victim_name,
	CASE
		WHEN industry = 'human_rights_and_security_research' THEN 'other'
		ELSE 'communication_services'
	END::victim_sector,
	industry,
	'private'::organization_type
FROM _n33_child_incidents
ON CONFLICT (incident_id, victim_id) DO UPDATE
SET
	name = EXCLUDED.name,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary
)
SELECT
	id,
	'attacker-n33',
	'N33',
	'["N33"]'::jsonb,
	'claimed_actor'::incident_role,
	'N33 publicly claimed a campaign of account takeovers; public claims of SEBIN/state links are preserved as allegations or source assessments.'
FROM _n33_child_incidents
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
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
	'2011-09-02',
	primary_timeline_date
FROM _n33_child_incidents
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
	updated_at = now();

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	victim_risk_rating,
	impact_description
)
SELECT
	id,
	false,
	false,
	false,
	'["twitter_account", "email_account"]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'medium'::victim_risk_rating,
	impact_description
FROM _n33_child_incidents
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
	victim_risk_rating = EXCLUDED.victim_risk_rating,
	impact_description = EXCLUDED.impact_description,
	updated_at = now();

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
SELECT
	'audit-src-' || id || '-1',
	id,
	1,
	'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	'Pro-government hackers hound Venezuelan journalists',
	'Committee to Protect Journalists',
	'2012-08-01',
	'media_report'::source_category,
	'primary'::evidence_purpose,
	'high'::confidence_level,
	jsonb_build_array('N33', victim_name, 'account takeover campaign', '2011'),
	'en',
	'CPJ documents named victims and campaign scale but not an exact takeover date for every individual.',
	'Primary source for the named N33 victim split.'
FROM _n33_child_incidents
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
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
	false,
	'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	'["exact takeover date for this specific victim", "forensic attribution", "court-confirmed operator identity"]'::jsonb,
	'["Sources allege or assess SEBIN/state links; N33 denied government links and no conviction is available in the incident sources."]'::jsonb,
	jsonb_build_array('Split from the N33 aggregate campaign because this victim is named in public reporting.', 'The original aggregate row remains as campaign context for the broader 30+ reported cases.'),
	now(),
	'data-audit-2026-07-06'
FROM _n33_child_incidents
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

UPDATE incidents
SET
	title = 'Campana N33 de secuestro de cuentas de periodistas y opositores venezolanos (2011-2012)',
	description = 'Desde septiembre de 2011, el grupo progubernamental N33 reivindico secuestros de cuentas de Twitter y correos de periodistas, escritores, activistas y opositores criticos de Hugo Chavez. Espacio Publico documento unos 30 casos en 2011 y al menos 14 adicionales hacia mediados de 2012. Este registro se conserva como resumen de campana porque existen mas victimas que las nombradas con suficiente detalle; las victimas nombradas en fuentes publicas se separaron en registros individuales. La presunta operacion desde sedes del SEBIN o vinculos estatales se conserva como alegacion/evaluacion de fuentes, no como atribucion forense confirmada.',
	updated_at = now()
WHERE id = 'tCJ7XuydwX_ysN_I_Eg8c';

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
VALUES (
	'tCJ7XuydwX_ysN_I_Eg8c',
	false,
	'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	'["complete victim list", "exact per-victim dates", "forensic attribution or court-confirmed operator identity"]'::jsonb,
	'["N33 denied formal government links; sources alleged or assessed SEBIN/state involvement."]'::jsonb,
	'["Keep as campaign summary for the broader 30+ cases.", "Named victims split into individual rows where public sources support them."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

-- Normalize aggregate records that should not be split on current public
-- evidence.
UPDATE incidents
SET
	description = 'En diciembre de 2015 Citizen Lab revelo Packrat, una campana regional de malware, phishing y desinformacion activa desde aproximadamente 2008 contra periodistas independientes, activistas, opositores y figuras politicas en varios paises de America Latina, incluida Venezuela y su diaspora. Citizen Lab identifico infraestructura falsa relacionada con temas venezolanos, como PanCaliente y Chavistas24, pero explico que no encontro evidencia de que esos dos sitios se usaran para phishing o entrega de malware. El registro se conserva como campana regional, no como incidentes venezolanos individuales, porque las fuentes publicas no nombran victimas venezolanas especificas aptas para separacion.',
	updated_at = now()
WHERE id = '_Sv247H41DZLCE3n6F8l6';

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
VALUES (
	'_Sv247H41DZLCE3n6F8l6',
	false,
	'https://citizenlab.ca/2015/12/packrat-report/',
	'["named Venezuelan individual victims suitable for victim-level split", "forensic attribution to a specific government"]'::jsonb,
	'["Citizen Lab identified Venezuela-themed infrastructure but did not find evidence that PanCaliente or Chavistas24 delivered malware or phishing."]'::jsonb,
	'["Do not split this regional campaign into victim incidents without named Venezuelan victims.", "Keep state sponsorship language probabilistic."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

UPDATE incidents
SET
	title = 'GlorySec reclama defacements contra mas de 50 sitios venezolanos (#OpVenezuela)',
	description = 'El 28 de mayo de 2024, GlorySec reivindico haber tomado mas de 50 sitios web venezolanos, principalmente empresas privadas, en una campana #OpVenezuela. Daily Dark Web y publicaciones del actor listan o describen muchos objetivos, pero la revision no encontro dominios, mirrors de defacement o confirmacion independiente suficiente para crear incidentes por victima. Este registro conserva la existencia publica del reclamo/campana; no valida que cada sitio nombrado haya sido comprometido.',
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = 'A01ZZ1ybmAzWdvwCA1GjZ';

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
VALUES (
	'A01ZZ1ybmAzWdvwCA1GjZ',
	false,
	'https://dailydarkweb.net/hacktivist-group-glorysec-targets-venezuelan-websites/',
	'["domains or archives for each claimed victim", "independent victim confirmation", "complete verified target list"]'::jsonb,
	'[]'::jsonb,
	'["No automatic split: use the named list as research leads, not victim-level incidents, until per-target evidence is found.", "Verification applies to the public claim/campaign, not to every claimed compromise."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

UPDATE incidents
SET
	description = 'El 7 de junio de 2024, GlorySec afirmo haber distribuido malware tipo gusano mediante memorias USB en Ciudad Guayana, Venezuela, e infectado supuestamente a mas de 100 empresas. No se publico una lista de victimas; KingBike aparece solo como pista de una maquina o empresa en capturas, insuficiente para un incidente separado. El registro se conserva como reivindicacion agregada no verificada de forma independiente.',
	updated_at = now()
WHERE id = 'LAnRXIoRdrXP4aAWAreyh';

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
VALUES (
	'LAnRXIoRdrXP4aAWAreyh',
	false,
	'https://dailydarkweb.net/glorysec-launches-malware-attack-in-venezuela-and-hints-at-future-operations-in-russia/',
	'["victim list", "independent malware analysis tied to named Venezuelan companies", "official or victim confirmation"]'::jsonb,
	'[]'::jsonb,
	'["No split: the claim lacks named victim organizations.", "Ciudad Guayana refers to the Venezuelan city, not the country Guyana."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

UPDATE incidents
SET
	description = 'El 26 de noviembre de 2025, un hilo atribuido a HvcKMvsoneria33 anuncio supuestas bases de datos de nomina que cubririan 31 instituciones estatales venezolanas, con menciones a PDVSA, SEBIN, Presidencia y CICPC. La evidencia publica describe un solo conjunto multiinstitucional alegado, no intrusiones separadas por agencia. No se encontro validacion oficial ni confirmacion de autenticidad.',
	updated_at = now()
WHERE id = 'bM7j28catjesPY-EESLxi';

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
VALUES (
	'bM7j28catjesPY-EESLxi',
	false,
	'https://dailydarkweb.net/massive-data-breach-exposes-payrolls-of-31-venezuelan-govt-agencies/',
	'["complete institution list", "sample validation", "official confirmation", "separate per-agency intrusion evidence"]'::jsonb,
	'[]'::jsonb,
	'["No split: evidence describes one alleged multi-agency payroll dataset, not separate agency breaches.", "Phrase as actor claim, not authenticated compromise."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

UPDATE incidents
SET
	title = 'malconguerra2 reclama filtracion de datos de plataformas de rifas venezolanas',
	description = 'El 3 de abril de 2026, un actor que usaba el alias malconguerra2 reclamo haber filtrado unos 26 millones de registros atribuidos a plataformas de rifas o loterias venezolanas. La revision encontro menciones publicas debiles a posibles plataformas dentro del ecosistema de rifas, pero no evidencia suficiente para crear incidentes individuales ni para afirmar un compromiso confirmado de CONALOT.',
	updated_at = now()
WHERE id = 'c-pMalXMyanDpySaZtJXj';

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
VALUES (
	'c-pMalXMyanDpySaZtJXj',
	false,
	'https://darkforums.ru/Thread-Document-RAFFLES-VENEZUELA-26-MILLIONS-CONFIDENTIAL-DATA-03-04-2026',
	'["confirmed victim platforms", "sample validation", "official confirmation", "independent source beyond actor claim/social reposts"]'::jsonb,
	'["Weak social-source names are not enough for victim-level incidents."]'::jsonb,
	'["No split yet.", "Do not frame this as confirmed CONALOT compromise.", "Actor alias may appear as malconguerra2 or M4lconGuerra4 in public monitoring."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

UPDATE incidents
SET
	title = 'GordonFreeman reclama filtracion de nominas de un sistema gubernamental que afectaria Educacion, Defensa y Salud',
	description = 'El 11 de junio de 2026, GordonFreeman/L4TAMFUCK3R$ afirmo haber obtenido datos de nomina vinculados a ministerios venezolanos de Educacion, Defensa y Salud a partir de un supuesto compromiso de un sistema gubernamental. La evidencia publica conserva un reclamo unico y bundled, no tres intrusiones independientes por ministerio. Los conteos reportados en capturas publicas son Educacion 392.286, Defensa 22.507 y Salud 9.459, para un total de 424.252 registros. No se encontro confirmacion oficial ni validacion independiente.',
	updated_at = now()
WHERE id = 'tu67M26YKuaan8PUYVc5t';

UPDATE victims
SET
	name = 'Sistema gubernamental de nomina de Venezuela (ministerios de Educacion, Defensa y Salud)',
	updated_at = now()
WHERE id = 'LstybUcx5cbUZlyhI4Dsi';

UPDATE incident_victims
SET
	name = 'Sistema gubernamental de nomina de Venezuela (ministerios de Educacion, Defensa y Salud)',
	sector = 'government',
	industry = 'government_payroll',
	organization_type = 'government',
	updated_at = now()
WHERE incident_id = 'tu67M26YKuaan8PUYVc5t';

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	exposed_record_count,
	victim_risk_rating,
	impact_description
)
VALUES (
	'tu67M26YKuaan8PUYVc5t',
	true,
	false,
	false,
	'["government_payroll_system", "query_api"]'::jsonb,
	'["cedula", "name", "sex", "date_of_birth", "hire_date", "salary"]'::jsonb,
	'["database"]'::jsonb,
	424252,
	'high',
	'Actor claim reports 424,252 payroll records: Education 392,286, Defense 22,507 and Health 9,459. Authenticity is unconfirmed.'
)
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
	exposed_record_count = EXCLUDED.exposed_record_count,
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
VALUES (
	'tu67M26YKuaan8PUYVc5t',
	false,
	'https://x.com/DarkWebInformer/status/2065179010724753674',
	'["official confirmation", "independent sample validation", "separate ministry intrusion evidence", "direct accessible forum page without browser challenge"]'::jsonb,
	'["Public source supports one bundled payroll-system claim, not separate ministry compromises."]'::jsonb,
	'["No split: do not create separate Education, Defense and Health incidents on current evidence.", "Treat GordonFreeman/L4TAMFUCK3R attribution and record counts as alleged.", "Use exact total 424,252 from public screenshots when representing the claim."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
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
	('audit-src-tu67M26YKuaan8PUYVc5t-2', 'tu67M26YKuaan8PUYVc5t', 2, 'https://x.com/DarkWebInformer/status/2065179010724753674', 'Dark Web Informer post on Venezuelan payroll claim', 'Dark Web Informer', '2026-06-11', 'social_media', 'corroborating', 'medium', '["GordonFreeman", "L4TAMFUCK3R", "Education 392286", "Defense 22507", "Health 9459", "total 424252", "payroll fields"]'::jsonb, 'en', 'Social-media OSINT post with screenshots of the forum claim; not independent validation of authenticity.', 'Provides public screenshots and exact counts for the bundled payroll claim.'),
	('audit-src-tu67M26YKuaan8PUYVc5t-3', 'tu67M26YKuaan8PUYVc5t', 3, 'https://idkmanager.com/blog/digercic-gordonfreeman-reciclaje-datos/', 'Analisis sobre reciclaje de datos atribuido a GordonFreeman', 'IDK Manager', '2026-01-01', 'security_research', 'context', 'medium', '["GordonFreeman", "repackaging risk", "data recycling caution"]'::jsonb, 'es', 'Context source about a separate Ecuador case; used only for attribution caution.', 'Supports cautious treatment of GordonFreeman claims.')
ON CONFLICT (incident_id, display_order) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incidents
SET
	description = 'El 21 de junio de 2026 se publico un reclamo atribuido a L4TAMFUCK3R$ sobre una supuesta base de datos del sector minero estatal venezolano, incluyendo el Ministerio de Desarrollo Minero Ecologico, CVG, CVM, SENAFIM, MINERVEN y entidades nombradas por reportes secundarios como MIBITURVEN, CARBOZULIA, INGEOMIN y Mision Piar. La evidencia describe un solo sistema o dataset transversal del sector minero, no brechas separadas confirmadas por entidad. No se encontro confirmacion oficial ni validacion forense independiente.',
	updated_at = now()
WHERE id = 'mining-ministry-l4tamfuck3r-2026-06-21';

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
VALUES (
	'mining-ministry-l4tamfuck3r-2026-06-21',
	false,
	'https://www.gm7.org/archives/116620',
	'["official confirmation", "sample validation", "separate per-entity intrusion evidence", "direct accessible forum source without browser challenge"]'::jsonb,
	'[]'::jsonb,
	'["No split: evidence describes one alleged cross-entity mining-sector dataset/system.", "Entity names should remain context until per-entity evidence is available.", "Use alleged/no official confirmation wording."]'::jsonb,
	now(),
	'data-audit-2026-07-06'
)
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

-- Delete superseded aggregate incidents after their replacements exist.
DELETE FROM incidents
WHERE id IN (
	'-i1POdpDbmjykG0zINGBt',
	'5COq6DBDTCRXEFDupemuC',
	'ONXNE86K6QMrBo2VJBS2N',
	'ho2i8MKZiOwAdb_3YrROi',
	'WHxej5Uv42Wa-iKxG-HZI',
	'7P9_Ga0sfya0U0HSYPmyd'
);

-- Remove aggregate victim shells made obsolete by the split, but only if they
-- are no longer referenced.
DELETE FROM victims v
WHERE v.id IN (
	'fi7Q4SI7ychBkPkUcBvOK',
	'Ekx5Z1Xi93alVVlzibxBX',
	'Al254ZcYbtNe0kmFkTlHs',
	'eZ91pDZYr9HXW9w_M8-OQ',
	'-4yMGTCftCq1F44VWE95T',
	'Dmi4NIKNRNdgZrWVIL-GF'
)
AND NOT EXISTS (
	SELECT 1
	FROM incident_victims iv
	WHERE iv.victim_id = v.id
);

COMMIT;
