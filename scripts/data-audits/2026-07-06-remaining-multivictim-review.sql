-- Final pass over remaining multi-victim records after the aggregate incident
-- normalization audit.
--
-- Research result:
-- - Keep Armando.info + El Pitazo as one August 2018 ISP-blocking incident,
--   but move DDoS details to context.
-- - Keep Los Ciberandinos as one phishing/account-takeover operation because
--   BDV and Patria were abused/targeted platforms in the same investigation.
-- - Keep Operation Hecatombe as one bundled identity-data claim affecting
--   SAIME/SAREN/Carnet Fronterizo.
-- - Split the 2024 TeamHDP Bancamiga/TSJ row into two separate claims.

BEGIN;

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
VALUES
	(
		'attacker-venezuelan-isps-blocking',
		'Operadoras venezolanas de Internet',
		'["CANTV", "Movistar Venezuela", "Digitel", "Movilnet"]'::jsonb,
		'other',
		'Telecom operators named in technical and civil-society reporting on selective website blocking in Venezuela. This is not a single threat actor and is used only for blocking attribution context.',
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		'["dns_tampering", "http_blocking", "selective_website_blocking"]'::jsonb
	),
	(
		'attacker-los-ciberandinos',
		'Los Ciberandinos',
		'["Frank Claret Cecatto (alleged fugitive leader)", "Franclaro Cecatto (reported variant)"]'::jsonb,
		'cybercriminal',
		'Criminal phishing group reported by Venezuelan authorities in March 2025 after arrests in Tachira. Sources describe six total detainees, including a minor, and an alleged leader who fled to Colombia.',
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		'["phishing", "credential_theft", "account_takeover", "social_engineering"]'::jsonb
	)
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	actor_type = EXCLUDED.actor_type,
	profile_summary = EXCLUDED.profile_summary,
	known_attack_vectors = EXCLUDED.known_attack_vectors,
	updated_at = now();

-- Normalize the August 2018 Armando.info / El Pitazo row as a shared
-- selective-blocking incident, not a shared DDoS incident.
UPDATE incidents
SET
	title = 'Armando.info y El Pitazo sufren bloqueos selectivos de ISP en Venezuela (agosto 2018)',
	description = 'Durante agosto de 2018, Armando.info y El Pitazo sufrieron bloqueos selectivos por operadoras venezolanas. El Pitazo reporto un nuevo bloqueo desde la noche del 1 de agosto; OONI/IPYS documento manipulacion DNS y HTTP contra sus dominios en CANTV, Digitel, Movistar y Movilnet, con una caida aproximada de 50% en visitas. Para Armando.info, pruebas OONI del 13 de agosto mostraron fallas HTTP intermitentes, especialmente en CANTV; OONI advirtio que el bloqueo no era uniforme ni conclusivo como prueba unica de intencionalidad, aunque problemas del servidor eran poco probables por el uso de Google Shield. Los ataques DDoS contra ambos medios se conservan como contexto historico separado: no hay evidencia publica de un mismo actor, botnet o infraestructura DDoS para este episodio.',
	incident_type = 'service_disruption',
	impact_level = 'medium',
	incident_status = 'resolved',
	verification_status = 'verified',
	updated_at = now()
WHERE id = '3P32wC-JM5wnfqAxAuFJI';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2018-08-22',
	primary_timeline_date = '2018-08-01',
	attacker_claimed_at = NULL,
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI';

UPDATE incident_impacts
SET
	service_disrupted = true,
	affected_system_types = '["public_website", "news_portal", "dns_resolution", "http_access"]'::jsonb,
	impact_description = 'Selective ISP blocking affected access to El Pitazo from 2018-08-01 and Armando.info in OONI/IPYS tests on 2018-08-13. El Pitazo reported about 50% traffic loss; Armando.info had intermittent HTTP failures, especially on CANTV. DDoS incidents around both outlets are contextual and not treated as one shared DDoS event.',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI';

DELETE FROM incident_attackers
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary
)
VALUES
	(
		'3P32wC-JM5wnfqAxAuFJI',
		'attacker-venezuelan-isps-blocking',
		'Operadoras venezolanas de Internet',
		'["CANTV", "Movistar Venezuela", "Digitel", "Movilnet"]'::jsonb,
		'attributed_actor',
		'Technical and civil-society sources tie the blocking to Venezuelan ISPs. This is blocking-attribution context, not a single cyber actor.'
	),
	(
		'3P32wC-JM5wnfqAxAuFJI',
		'UFclUDqtixWulbmulGaQ-',
		'Actor DDoS desconocido',
		'[]'::jsonb,
		'unknown',
		'DDoS events against these outlets occurred on related dates, but no public source proves a shared DDoS actor or infrastructure for the August 2018 blocking incident.'
	)
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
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
	('audit-src-3P32wC-JM5wnfqAxAuFJI-7', '3P32wC-JM5wnfqAxAuFJI', 7, 'https://ooni.org/post/venezuela-internet-censorship/', 'The State of Internet Censorship in Venezuela', 'OONI', '2019-01-01', 'security_research', 'primary', 'high', '["Armando.info", "El Pitazo", "DNS tampering", "HTTP failures", "CANTV", "Movistar", "Digitel", "Movilnet"]'::jsonb, 'en', 'OONI notes Armando.info blocking was inconsistent and not conclusive by itself, though server-side causes were unlikely.', 'Technical measurement source for the blocking mechanisms.'),
	('audit-src-3P32wC-JM5wnfqAxAuFJI-8', '3P32wC-JM5wnfqAxAuFJI', 8, 'https://elpitazo.net/pitazo-radio/audio-sofisticado-bloqueo-informatico-impide-acceso-a-el-pitazo/', 'Sofisticado bloqueo informatico impide acceso a El Pitazo', 'El Pitazo', '2018-08-02', 'media_report', 'timeline', 'high', '["El Pitazo", "2018-08-01", "bloqueo", "dominios"]'::jsonb, 'es', NULL, 'Victim-side report of the August 1 blocking.'),
	('audit-src-3P32wC-JM5wnfqAxAuFJI-9', '3P32wC-JM5wnfqAxAuFJI', 9, 'https://prodavinci.com/bloqueado-por-tercera-vez-portal1-el-pitazo/', 'Bloqueado por tercera vez portal El Pitazo', 'Prodavinci', '2018-08-03', 'media_report', 'corroborating', 'high', '["El Pitazo", "2018-08-01", "third block"]'::jsonb, 'es', NULL, 'Corroborates the El Pitazo block timing.'),
	('audit-src-3P32wC-JM5wnfqAxAuFJI-10', '3P32wC-JM5wnfqAxAuFJI', 10, 'https://espaciopublico.ong/portal-web-el-pitazo-sufrio-nuevos-ataques-a-sus-servidores/', 'Portal web El Pitazo sufrio nuevos ataques a sus servidores', 'Espacio Publico', '2018-07-02', 'media_report', 'context', 'medium', '["El Pitazo", "2018-06-29", "DDoS", "1800 IPs"]'::jsonb, 'es', 'Context only: this DDoS predates the August blocking and should not be merged as the same technical event.', 'Separates El Pitazo DDoS history from the August blocking record.')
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
VALUES (
	'3P32wC-JM5wnfqAxAuFJI',
	false,
	'https://ooni.org/post/venezuela-internet-censorship/',
	'["shared DDoS actor/infrastructure evidence", "official order for blocking", "full provider-side explanation"]'::jsonb,
	'["DDoS evidence is victim-specific and on different dates; no public source proves a single shared DDoS operation for August 2018."]'::jsonb,
	'["Keep as one multi-victim ISP-blocking incident.", "Use service_disruption as incident_type.", "DDoS details are context or separate related incidents, not the shared technical core."]'::jsonb,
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

-- Normalize Los Ciberandinos as a single criminal operation using/targeting
-- BDV and Patria accounts/platforms, not a confirmed platform breach.
UPDATE incidents
SET
	title = 'Los Ciberandinos usan phishing para vaciar cuentas asociadas al Banco de Venezuela y Sistema Patria',
	description = 'El 28 de marzo de 2025, reportes citando al CICPC y autoridades de Tachira describieron la desarticulacion de Los Ciberandinos, una banda que usaba phishing, pantallas espejo, perfiles falsos y numeros de WhatsApp extranjeros para obtener credenciales y vaciar cuentas asociadas al Banco de Venezuela y al Sistema/Plataforma Patria. Las fuentes describen una sola organizacion criminal, una misma investigacion y un flujo comun de robo de credenciales, transferencias a terceros, conversion a divisas y compra de bienes. Banco de Venezuela y Patria se conservan como plataformas abusadas o suplantadas, no como brechas confirmadas de infraestructura. Se reportaron mas de 200 victimas, incluyendo alcaldias de San Cristobal y Jauregui, seis detenidos en total (incluido un menor) y un presunto lider fugado a Colombia.',
	incident_type = 'account_takeover',
	impact_level = 'high',
	incident_status = 'resolved',
	verification_status = 'verified',
	updated_at = now()
WHERE id = 'T9lpRuxr4raFg57LPuaoA';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2025-03-28',
	primary_timeline_date = '2025-03-28',
	attacker_claimed_at = NULL,
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["user_accounts", "online_banking_accounts", "patria_accounts", "phishing_pages", "whatsapp_profiles"]'::jsonb,
	exposed_data_types = '["credentials", "account_access", "personal_information"]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = 200,
	financial_impact = 10000000,
	financial_impact_currency = 'USD',
	victim_risk_rating = 'high',
	impact_description = 'Estimated theft of about USD 10 million across one criminal operation. Sources report more than 200 affected people and institutions, including the municipalities of San Cristobal and Jauregui. BDV and Patria are treated as abused/targeted platforms, not confirmed breached infrastructure.',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

DELETE FROM incident_attackers
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary
)
VALUES (
	'T9lpRuxr4raFg57LPuaoA',
	'attacker-los-ciberandinos',
	'Los Ciberandinos',
	'["Frank Claret Cecatto (alleged fugitive leader)", "Franclaro Cecatto (reported variant)"]'::jsonb,
	'attributed_actor',
	'Authorities and media reports describe one criminal organization, six total detainees including a minor, and an alleged fugitive leader in Colombia.'
)
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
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
	('audit-src-T9lpRuxr4raFg57LPuaoA-6', 'T9lpRuxr4raFg57LPuaoA', 6, 'https://cactus24.com.ve/2025/03/28/cicpc-tachira-desmantela-banda-los-ciberandinos/', 'CICPC Tachira desmantela banda Los Ciberandinos', 'Cactus24', '2025-03-28', 'media_report', 'timeline', 'high', '["2025-03-28", "Los Ciberandinos", "Tachira", "CICPC", "six detainees"]'::jsonb, 'es', NULL, 'Earliest clear public reporting found for the arrest/disclosure date.'),
	('audit-src-T9lpRuxr4raFg57LPuaoA-7', 'T9lpRuxr4raFg57LPuaoA', 7, 'https://2001online.com/sucesos/usaban-identidades-falsas-para-ingresar-a-sistemas-del-banco-de-venezuela-y-patria-estafadores-vaciaron-cuentas-de-alcaldias-20253281220', 'Usaban identidades falsas para ingresar a sistemas del Banco de Venezuela y Patria', '2001', '2025-03-28', 'media_report', 'impact', 'high', '["200+ victims", "Alcaldia de San Cristobal", "Alcaldia de Jauregui", "BDV", "Patria", "phishing"]'::jsonb, 'es', 'Uses wording such as ingresar a sistemas; registry description normalizes this to account/platform abuse unless stronger platform-compromise evidence appears.', 'Adds named affected institutions and operation details.'),
	('audit-src-T9lpRuxr4raFg57LPuaoA-8', 'T9lpRuxr4raFg57LPuaoA', 8, 'https://www.bancodevenezuela.com/el-bdv-ha-neutralizado-mas-de-19-mil-estafas-en-combate-contra-el-phishing/', 'El BDV ha neutralizado mas de 19 mil estafas en combate contra el phishing', 'Banco de Venezuela', '2025-04-03', 'official_statement', 'context', 'medium', '["BDV", "anti-phishing", "fraud prevention"]'::jsonb, 'es', 'Official statement is broad anti-phishing context and does not specifically name Los Ciberandinos.', 'Useful context for BDV anti-phishing posture without proving platform breach.')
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
VALUES (
	'T9lpRuxr4raFg57LPuaoA',
	true,
	'https://cactus24.com.ve/2025/03/28/cicpc-tachira-desmantela-banda-los-ciberandinos/',
	'["independent forensic reporting", "loss split by platform or municipality", "evidence of BDV or Patria infrastructure breach"]'::jsonb,
	'["Some media wording says systems were infiltrated, but stronger reading supports phishing/account takeover against users and institutions using or imitating BDV/Patria platforms."]'::jsonb,
	'["Keep as one multi-victim criminal operation.", "Six total detainees including a minor; do not count six adults plus a minor.", "USD 10M figure is an aggregated authority/media estimate."]'::jsonb,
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

-- Split the over-merged 2024 TeamHDP Bancamiga/TSJ row.
INSERT INTO incidents (
	id,
	title,
	description,
	incident_type,
	impact_level,
	incident_status,
	verification_status
)
VALUES
	(
		'teamhdp-bancamiga-account-data-claim-2024-08-04',
		'TeamHDP reclama filtracion de datos de cuentas de Bancamiga',
		'El 4 de agosto de 2024, TeamHDP/HdpYes afirmo haber revelado datos de al menos 8.000 cuentas de Bancamiga Banco Universal. La fuente Bancamiga-especifica de DataConfirmada y una nota posterior de Ciudad Gotica preservan la existencia publica del reclamo, pero no hay confirmacion oficial del banco ni validacion independiente de autenticidad o alcance. Se registra como datos de cuenta o credenciales de banca en linea alegados, no como brecha confirmada de infraestructura bancaria.',
		'data_breach',
		'medium',
		'suspected',
		'partially_verified'
	),
	(
		'teamhdp-tsj-access-claim-2024-08-04',
		'TeamHDP publica supuesto acceso o credenciales asociadas al TSJ',
		'El 4 de agosto de 2024, TeamHDP/HdpYes tambien publico videos o capturas con aparentes datos de acceso relacionados con sistemas del Tribunal Supremo de Justicia. La evidencia publica disponible es mas debil que en el caso Bancamiga: Ciudad Gotica lo menciona como un reclamo adicional y el post directo de X enlazado en la nota ya no esta disponible. No se debe describir como brecha confirmada de base de datos judicial.',
		'credential_leak',
		'medium',
		'suspected',
		'partially_verified'
	)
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
VALUES
	('teamhdp-bancamiga-account-data-claim-2024-08-04', 'ZkQvJl7irXnTvIfniKSzn', 'Bancamiga Banco Universal, C.A.', 'https://www.bancamiga.com/', 'bancamiga.com', 'financials', 'banking', 'private'),
	('teamhdp-tsj-access-claim-2024-08-04', 'h0dl0C5sTEgVFGx8-aebJ', 'Tribunal Supremo de Justicia (TSJ)', 'http://www.tsj.gob.ve/', 'tsj.gob.ve', 'government', 'judiciary', 'government')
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
VALUES
	('teamhdp-bancamiga-account-data-claim-2024-08-04', 'vkTBRBHSOzCVdcOhyH66K', 'TeamHDP', '["HdpYes"]'::jsonb, 'claimed_actor', 'TeamHDP/HdpYes public claim; authenticity and scope are not independently confirmed.'),
	('teamhdp-tsj-access-claim-2024-08-04', 'vkTBRBHSOzCVdcOhyH66K', 'TeamHDP', '["HdpYes"]'::jsonb, 'claimed_actor', 'TeamHDP/HdpYes public claim; direct X post is unavailable and scope is not independently confirmed.')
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
VALUES
	('teamhdp-bancamiga-account-data-claim-2024-08-04', '2024-08-04', '2024-08-04', '2024-08-04'),
	('teamhdp-tsj-access-claim-2024-08-04', '2024-08-07', '2024-08-04', '2024-08-04')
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
	exposed_record_count,
	victim_risk_rating,
	impact_description
)
VALUES
	('teamhdp-bancamiga-account-data-claim-2024-08-04', true, false, false, '["online_banking_accounts", "account_data"]'::jsonb, '["account_identifiers", "online_banking_credentials_or_access_data"]'::jsonb, '["screenshots", "unknown"]'::jsonb, 8000, 'high', 'Actor/media claim of at least 8,000 Bancamiga account records or online-banking access data; no official confirmation or independent validation.'),
	('teamhdp-tsj-access-claim-2024-08-04', true, false, false, '["public_website", "web_system_access", "credentials"]'::jsonb, '["access_credentials", "web_system_access_data"]'::jsonb, '["video", "screenshots"]'::jsonb, NULL, 'high', 'Actor/media claim of apparent TSJ web-system access credentials or access data; direct post unavailable and no official confirmation.')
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
	('audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-1', 'teamhdp-bancamiga-account-data-claim-2024-08-04', 1, 'https://www.dataconfirmada.com/team-hdp-filtra-base-de-datos-de-bancamiga-banco-universal/', 'Team HDP filtra base de datos de Bancamiga Banco Universal', 'DataConfirmada', '2024-08-04', 'media_report', 'primary', 'medium', '["TeamHDP", "HdpYes", "Bancamiga", "8000 accounts", "actor claim"]'::jsonb, 'es', 'Source preserves the public claim but does not independently validate authenticity.', 'Bancamiga-specific source for the split record.'),
	('audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-2', 'teamhdp-bancamiga-account-data-claim-2024-08-04', 2, 'https://www.ciudadgoticanews.com/index.php/2024/08/07/hackers-del-team-hdp-filtran-a-las-redes/', 'Hackers del Team HDP filtran a las redes', 'Ciudad Gotica News', '2024-08-07', 'media_report', 'corroborating', 'medium', '["TeamHDP", "Bancamiga", "TSJ", "2024-08-04"]'::jsonb, 'es', 'Bundles Bancamiga and TSJ in one article; used as corroboration and cross-reference.', 'Corroborates public reporting of the claim.'),
	('audit-src-teamhdp-tsj-access-claim-2024-08-04-1', 'teamhdp-tsj-access-claim-2024-08-04', 1, 'https://www.ciudadgoticanews.com/index.php/2024/08/07/hackers-del-team-hdp-filtran-a-las-redes/', 'Hackers del Team HDP filtran a las redes', 'Ciudad Gotica News', '2024-08-07', 'media_report', 'primary', 'low', '["TeamHDP", "TSJ", "apparent access data", "2024-08-04"]'::jsonb, 'es', 'Direct X status linked by the article is unavailable; no official or forensic confirmation found.', 'Only accessible public source found tying the 2024 TeamHDP bundle to apparent TSJ access data.')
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
VALUES
	('teamhdp-bancamiga-account-data-claim-2024-08-04', false, 'https://www.dataconfirmada.com/team-hdp-filtra-base-de-datos-de-bancamiga-banco-universal/', '["official Bancamiga confirmation", "independent sample validation", "forensic confirmation", "clear proof of infrastructure breach"]'::jsonb, '[]'::jsonb, '["Split from the former Bancamiga/TSJ combined row.", "Use alleged account/online-banking credential data wording, not confirmed bank breach.", "8,000 is actor/media-claimed."]'::jsonb, now(), 'data-audit-2026-07-06'),
	('teamhdp-tsj-access-claim-2024-08-04', false, 'https://www.ciudadgoticanews.com/index.php/2024/08/07/hackers-del-team-hdp-filtran-a-las-redes/', '["official TSJ confirmation", "retrievable direct X actor post", "independent forensic confirmation", "proof of database exfiltration"]'::jsonb, '["AlbertoNews URL previously attached to the combined row is a 2021 TSJ TeamHDP story, not corroboration of this 2024 claim."]'::jsonb, '["Split from the former Bancamiga/TSJ combined row.", "Use apparent access credentials/data wording; do not claim confirmed judicial database breach."]'::jsonb, now(), 'data-audit-2026-07-06')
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

DELETE FROM incidents
WHERE id = '_VHNcWpSIaJ74ie4MKwmd';

-- Normalize Operation Hecatombe as one bundled identity-system claim.
UPDATE incidents
SET
	title = 'Operacion Hecatombe: reclamo de filtracion de SAIME, SAREN y Carnet Fronterizo',
	description = 'El 8 de mayo de 2026, L4TAMFUCKERS/GordonFreeman reclamo en fuentes de dark web y monitoreo OSINT una supuesta Operacion Hecatombe Venezuela contra sistemas de identidad del Estado venezolano. El paquete alegado combina una base biografica del SAIME de unos 35,2 millones de registros, documentos civiles del SAREN en volumen de varios terabytes y unos 92.000 registros de Carnet Fronterizo. La evidencia publica sostiene un solo reclamo/operacion bundled, no intrusiones separadas por organismo. No se encontro confirmacion oficial ni verificacion independiente de autenticidad. Cashea se excluye de este registro porque aparece en coberturas periodisticas cercanas como reclamo separado.',
	incident_type = 'data_breach',
	impact_level = 'critical',
	incident_status = 'suspected',
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = 'y3gqgb0mfajM5DddGQAF4';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-05-08',
	attacker_claimed_at = '2026-05-08',
	primary_timeline_date = '2026-05-08',
	updated_at = now()
WHERE incident_id = 'y3gqgb0mfajM5DddGQAF4';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["identity_database", "civil_registry_documents", "border_identity_registry", "government_api_or_interconnected_systems"]'::jsonb,
	exposed_data_types = '["cedula", "full_names", "sex", "date_of_birth", "profession", "registration_dates", "birth_certificates", "civil_registry_documents", "emails", "passwords", "phone_numbers", "border_card_records"]'::jsonb,
	exposed_file_types = '["database", "pdf"]'::jsonb,
	exposed_record_count = 35200000,
	victim_risk_rating = 'critical',
	impact_description = 'Bundled actor claim: SAIME biographical database around 35.2M records; SAREN civil registry/birth-certificate PDFs around 6 TB, with conflicting public counts of 12.5M vs 13.4M documents; Carnet Fronterizo around 92K records. Authenticity and exfiltration are not independently confirmed.',
	updated_at = now()
WHERE incident_id = 'y3gqgb0mfajM5DddGQAF4';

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
	('audit-src-y3gqgb0mfajM5DddGQAF4-13', 'y3gqgb0mfajM5DddGQAF4', 13, 'https://app.hacknotice.com/hack/69ff1b12578c0daf2d81ffa8', 'HackNotice mirror of SAIME/SAREN/Carnet Fronterizo claim', 'HackNotice', '2026-05-08', 'security_research', 'primary', 'medium', '["SAIME", "SAREN", "Carnet Fronterizo", "35.2M", "12.5M birth certificates", "92K border records"]'::jsonb, 'en', 'Mirror of actor/forum claim; not independent validation.', 'Publicly accessible mirror of the bundled claim.'),
	('audit-src-y3gqgb0mfajM5DddGQAF4-14', 'y3gqgb0mfajM5DddGQAF4', 14, 'https://undercodenews.com/35-million-venezuelans-exposed-dark-web-actors-claim-massive-breach-of-saime-saren-and-border-identity-systems/', '35 Million Venezuelans Exposed? Dark Web Actors Claim Massive Breach of SAIME, SAREN and Border Identity Systems', 'UnderCode News', '2026-05-11', 'security_research', 'corroborating', 'medium', '["SAIME", "SAREN", "border identity systems", "Operation Hecatombe"]'::jsonb, 'en', 'Secondary security reporting of an alleged actor claim.', 'English corroboration and scope normalization for SAIME/SAREN/Carnet Fronterizo.')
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
VALUES (
	'y3gqgb0mfajM5DddGQAF4',
	false,
	'https://app.hacknotice.com/hack/69ff1b12578c0daf2d81ffa8',
	'["official SAIME or SAREN confirmation", "independent sample validation", "original forum screenshot review for SAREN count conflict", "separate per-agency intrusion evidence"]'::jsonb,
	'["SAREN document count appears as 13.4M in some OSINT/social posts and 12.5M in some mirrored/report text.", "Cashea appears in some Spanish coverage but is a separate claim and should not be part of this incident scope."]'::jsonb,
	'["No split: evidence supports one bundled Operation Hecatombe claim affecting SAIME, SAREN and Carnet Fronterizo.", "Use May 8, 2026 as first public claim/source date.", "Authenticity and exfiltration remain alleged."]'::jsonb,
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

COMMIT;
