BEGIN;

-- Final consistency cleanup after manual batches 001-038.

-- Unknown actors should not carry claim-source attribution.
UPDATE incident_attackers ia
SET
	attribution_confidence = 'unknown',
	attribution_basis = NULL,
	claim_source_id = NULL,
	updated_at = now()
FROM attackers a
WHERE a.id = ia.attacker_id
	AND a.name = 'Actor desconocido';

-- X Forum Bot is a named automated/claim source, not an unknown actor.
UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd'
	AND claim_source_id IS NOT NULL
	AND attribution_basis IS NULL;

-- People and private media outlets are public-interest victims, not public services.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	organization_type = CASE WHEN victim_kind = 'person' THEN 'unknown'::organization_type ELSE organization_type END,
	updated_at = now()
WHERE id IN (
	'victim-joel-dullroy',
	'victim-laura-clisanchez',
	'victim-melanio-escobar',
	'9gFyPdB_-vlWcDMEbxqSb',
	'victim-alertas24',
	'victim-diario-panorama',
	'victim-el-nacional',
	'victim-rdn-venezuela',
	'RhijADMHc-YmV7SbH7SjI',
	'isbhFbw6f6cNqXc5JIttA',
	'U4ISPza-eKJUJYf20MEbo'
);

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	organization_type = CASE WHEN victim_kind = 'person' THEN 'unknown'::organization_type ELSE organization_type END,
	updated_at = now()
WHERE victim_id IN (
	'victim-joel-dullroy',
	'victim-laura-clisanchez',
	'victim-melanio-escobar',
	'9gFyPdB_-vlWcDMEbxqSb',
	'victim-alertas24',
	'victim-diario-panorama',
	'victim-el-nacional',
	'victim-rdn-venezuela',
	'RhijADMHc-YmV7SbH7SjI',
	'isbhFbw6f6cNqXc5JIttA',
	'U4ISPza-eKJUJYf20MEbo'
);

-- Replace import placeholders in source metadata while preserving existing URLs
-- and supported claims.
UPDATE incident_evidence_sources
SET
	publisher_name = CASE id
		WHEN 'audit-src-alertas24-whatsapp-impersonation-2023-04-20-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-aporrea-ddos-2023-05-07-1' THEN 'Espacio Público'
		WHEN 'audit-src-cazadores-fake-news-ddos-2023-09-14-1' THEN 'Espacio Público'
		WHEN 'audit-src-correo-caroni-webattack-2017-03-10-1' THEN 'Efecto Cocuyo'
		WHEN 'audit-src-correo-caroni-whatsapp-phishing-2023-08-14-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-diario-panorama-domain-impersonation-2023-05-03-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-el-nacional-false-copyright-restriction-2023-03-06-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-el-nacional-whatsapp-phishing-2023-06-12-1' THEN 'El Nacional'
		WHEN 'audit-src-el-pitazo-ddos-2017-03-09-1' THEN 'El Pitazo'
		WHEN 'audit-src-el-pitazo-whatsapp-phishing-2023-05-26-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-joel-dullroy-impersonation-2023-05-15-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-la-gran-aldea-ddos-2023-11-23-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-laura-clisanchez-impersonation-2023-05-15-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-laura-clisanchez-impersonation-2023-06-19-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-melanio-escobar-manipulated-video-2023-11-28-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-qpev-whatsapp-phishing-2023-08-16-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-radio-fe-alegria-whatsapp-phishing-2023-08-14-1' THEN 'Voces del Sur Unidas'
		WHEN 'audit-src-rdn-whatsapp-phishing-2023-07-21-1' THEN 'Voces del Sur Unidas'
		ELSE publisher_name
	END,
	title = CASE id
		WHEN 'audit-src-alertas24-whatsapp-impersonation-2023-04-20-1' THEN 'Suplantan identidad de medio digital para difundir informacion falsa'
		WHEN 'audit-src-aporrea-ddos-2023-05-07-1' THEN 'Portal de Aporrea sufrio un ataque DDoS'
		WHEN 'audit-src-cazadores-fake-news-ddos-2023-09-14-1' THEN 'Atacan portal de Cazadores de Fake News por segunda vez en una semana'
		WHEN 'audit-src-correo-caroni-webattack-2017-03-10-1' THEN 'Correo del Caroni saca su portal web tras un nuevo ataque cibernetico'
		WHEN 'audit-src-correo-caroni-whatsapp-phishing-2023-08-14-1' THEN 'Medios de comunicacion fueron victimas de suplantacion de identidad a traves de WhatsApp'
		WHEN 'audit-src-diario-panorama-domain-impersonation-2023-05-03-1' THEN 'Diario Panorama denuncio suplantacion de identidad en su dominio web'
		WHEN 'audit-src-el-nacional-false-copyright-restriction-2023-03-06-1' THEN 'Portales de El Nacional y Que Pasa en Venezuela fueron limitados tras falsa denuncia por plagio'
		WHEN 'audit-src-el-nacional-whatsapp-phishing-2023-06-12-1' THEN 'El Nacional no llama a nadie para pedir que activen un codigo en WhatsApp: alerta con los estafadores'
		WHEN 'audit-src-el-pitazo-ddos-2017-03-09-1' THEN 'Audio | El Pitazo contuvo ataque cibernetico'
		WHEN 'audit-src-el-pitazo-whatsapp-phishing-2023-05-26-1' THEN 'Desconocidos suplantaron la identidad de El Pitazo para pedir informacion a lectores'
		WHEN 'audit-src-joel-dullroy-impersonation-2023-05-15-1' THEN 'Dos periodistas fueron objeto de suplantacion de identidad en plataformas digitales'
		WHEN 'audit-src-la-gran-aldea-ddos-2023-11-23-1' THEN 'Portal de La Gran Aldea sufrio un ciberataque'
		WHEN 'audit-src-laura-clisanchez-impersonation-2023-05-15-1' THEN 'Dos periodistas fueron objeto de suplantacion de identidad en plataformas digitales'
		WHEN 'audit-src-laura-clisanchez-impersonation-2023-06-19-1' THEN 'Nuevamente cuenta en Instagram desacredita a periodista de Bolivar'
		WHEN 'audit-src-melanio-escobar-manipulated-video-2023-11-28-1' THEN 'Simpatizantes oficialistas manipularon video del periodista Melanio Escobar'
		WHEN 'audit-src-qpev-whatsapp-phishing-2023-08-16-1' THEN 'Medios de comunicacion fueron victimas de suplantacion de identidad a traves de WhatsApp'
		WHEN 'audit-src-radio-fe-alegria-whatsapp-phishing-2023-08-14-1' THEN 'Medios de comunicacion fueron victimas de suplantacion de identidad a traves de WhatsApp'
		WHEN 'audit-src-rdn-whatsapp-phishing-2023-07-21-1' THEN 'Medios de comunicacion fueron victimas de suplantacion de identidad a traves de WhatsApp'
		ELSE title
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-alertas24-whatsapp-impersonation-2023-04-20-1',
	'audit-src-aporrea-ddos-2023-05-07-1',
	'audit-src-cazadores-fake-news-ddos-2023-09-14-1',
	'audit-src-correo-caroni-webattack-2017-03-10-1',
	'audit-src-correo-caroni-whatsapp-phishing-2023-08-14-1',
	'audit-src-diario-panorama-domain-impersonation-2023-05-03-1',
	'audit-src-el-nacional-false-copyright-restriction-2023-03-06-1',
	'audit-src-el-nacional-whatsapp-phishing-2023-06-12-1',
	'audit-src-el-pitazo-ddos-2017-03-09-1',
	'audit-src-el-pitazo-whatsapp-phishing-2023-05-26-1',
	'audit-src-joel-dullroy-impersonation-2023-05-15-1',
	'audit-src-la-gran-aldea-ddos-2023-11-23-1',
	'audit-src-laura-clisanchez-impersonation-2023-05-15-1',
	'audit-src-laura-clisanchez-impersonation-2023-06-19-1',
	'audit-src-melanio-escobar-manipulated-video-2023-11-28-1',
	'audit-src-qpev-whatsapp-phishing-2023-08-16-1',
	'audit-src-radio-fe-alegria-whatsapp-phishing-2023-08-14-1',
	'audit-src-rdn-whatsapp-phishing-2023-07-21-1'
);

COMMIT;
