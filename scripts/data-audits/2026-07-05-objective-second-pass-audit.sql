-- Second-pass objective/victim audit corrections.
--
-- Focus:
-- - high-risk objective rows: unverified/disputed, aggregate, generic, unknown;
-- - incident-objective mismatches left after the first objective audit;
-- - weak or link-rotted target-specific claims that should not continue to
--   count against a named objective without stable evidence.

BEGIN;

-- INPC is the service-level target in this record; BCV is the administering
-- institution, not the precise objective.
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
VALUES (
	'victim-bcv-inpc-platform',
	'Índice Nacional de Precios al Consumidor (INPC) / Banco Central de Venezuela',
	'https://www.bcv.org.ve/',
	'bcv.org.ve',
	'financials',
	'economic_statistics',
	'government',
	'[]'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

UPDATE incident_victims
SET
	victim_id = 'victim-bcv-inpc-platform',
	name = 'Índice Nacional de Precios al Consumidor (INPC) / Banco Central de Venezuela',
	website_url = 'https://www.bcv.org.ve/',
	domain = 'bcv.org.ve',
	sector = 'financials',
	industry = 'economic_statistics',
	organization_type = 'government',
	updated_at = now()
WHERE incident_id = 'auiyx7h1shYu4_2vVqrYG'
	AND victim_id = '34ohorke1aogMVAZVAM4S';

-- Public corroboration describes payroll databases from 31 Venezuelan state
-- institutions; the prior name sounded limited to four entities.
UPDATE victims
SET
	name = 'Bases de datos de nómina de 31 instituciones estatales venezolanas (incluye PDVSA, SEBIN, Presidencia y CICPC)',
	updated_at = now()
WHERE id = 'NUllvammpt9l5TI4AV-9t';

UPDATE incident_victims
SET
	name = 'Bases de datos de nómina de 31 instituciones estatales venezolanas (incluye PDVSA, SEBIN, Presidencia y CICPC)',
	updated_at = now()
WHERE victim_id = 'NUllvammpt9l5TI4AV-9t';

UPDATE incidents
SET
	title = 'HvcKMvsoneria33 reclama publicación de bases de datos de nómina de 31 instituciones estatales venezolanas',
	description = 'El 26 de noviembre de 2025 se registró un hilo de DarkForums atribuido a HvcKMvsoneria33 que anunciaba supuestas bases de datos completas de nómina asociadas con 31 instituciones estatales venezolanas, incluyendo PDVSA, SEBIN, Presidencia y CICPC. El informe local señala indicadores de contacto ocultos de Telegram y una referencia de intercambio de archivos en limewire.com, pero no proporciona pruebas públicas de que las bases de datos sean auténticas.',
	updated_at = now()
WHERE id = 'bM7j28catjesPY-EESLxi';

-- Digitel September 2024 remains an actor claim with expired/uninspectable
-- file evidence; keep it but remove the stronger "partially verified" status.
UPDATE incidents
SET verification_status = 'unverified', updated_at = now()
WHERE id = 'j-eOcXrnsNpX1UrgGisto';

UPDATE incident_verifications
SET
	missing_evidence_items = missing_evidence_items || '["La segunda revisión no encontró una fuente pública estable que preserve el contenido del reclamo ni los archivos de WeTransfer; se baja de parcialmente verificado a no verificado."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 segunda revisión de objetivos: se conserva la relación con Digitel sólo como reclamo no verificado hasta agregar captura archivada/texto extraído o corroboración independiente."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'j-eOcXrnsNpX1UrgGisto';

-- Normalize Digitel incident snapshot taxonomy.
UPDATE incident_victims
SET industry = 'wireless_communication_services', updated_at = now()
WHERE incident_id = 'FRlHWHDvBLzUZAaLbA3sY'
	AND victim_id = 'R_fi0hE68_yYshYMo0er0';

-- SAMATH/Heres is a municipal tax-administration context. Add an official
-- context source and fix the incident snapshot org type.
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
	relevance_explanation
)
VALUES (
	'ev-samath-heres-context-2026-07-05',
	'8c78HnmxiRUBx5-hUevvP',
	2,
	'https://www.alcaldiadeheres.gob.ve/noticias/samath-heres-dio-inicio-a-la-actualizacion-del-registro-unico-de-contribuyentes',
	'SAMATH Heres dio inicio a la actualización del Registro Único de Contribuyentes',
	'Alcaldía Bolivariana del Municipio Heres',
	'public_record',
	'context',
	'medium',
	'["contexto institucional", "SAMATH Heres", "administracion tributaria municipal"]'::jsonb,
	'es',
	'Fuente oficial usada sólo para contextualizar que SAMATH pertenece a la administración tributaria municipal de Heres; no confirma el incidente cibernético.'
)
ON CONFLICT (id) DO UPDATE SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incident_victims
SET organization_type = 'government', updated_at = now()
WHERE incident_id = '8c78HnmxiRUBx5-hUevvP'
	AND victim_id = 'kLuMvoZaRsmpP77r3UWYL';

-- The HvcKMvsoneria33 evidence supports a generic gob.ve/SEBIN claim, not the
-- SENIAT-specific target assigned in the first pass.
UPDATE incident_victims
SET
	victim_id = 'k4h3j6kJM7vXuzpnexWIq',
	name = 'Gobierno de Venezuela (gob.ve / SEBIN, reclamo no corroborado)',
	website_url = NULL,
	domain = NULL,
	sector = 'government',
	industry = 'public_administration',
	organization_type = 'government',
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU'
	AND victim_id = 'wLCNBdRypyGmzPrY-HksY';

UPDATE incidents
SET
	title = 'HvcKMvsoneria33 reclama ataque contra Gobierno de Venezuela (gob.ve / SEBIN)',
	description = 'El 22 de noviembre de 2025, un actor de amenazas conocido como HvcKMvsoneria33, asociado con BlackHex Brotherhood, afirmó haber eliminado o afectado recursos del Gobierno de Venezuela vinculados a gob.ve y mostró una referencia visual a SEBIN. No se encontró confirmación independiente del impacto, y la evidencia no permite atribuir el reclamo a sistemas internos de SENIAT.',
	updated_at = now()
WHERE id = '92TxZfxke6BpxkvSSCdnU';

UPDATE incident_verifications
SET
	conflicting_evidence_items = conflicting_evidence_items || '["La revisión de objetivos del 2026-07-05 retiró la asignación SENIAT: la evidencia preservada apunta de forma ambigua a gob.ve/SEBIN, no a sistemas internos de SENIAT."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05: objetivo corregido a Gobierno de Venezuela genérico; mantener como reclamo no verificado."]'::jsonb,
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU';

-- Generic gob.ve is not a resolvable/specific objective domain in these records.
UPDATE victims
SET website_url = NULL, domain = NULL, updated_at = now()
WHERE id = 'k4h3j6kJM7vXuzpnexWIq';

UPDATE incident_victims
SET website_url = NULL, domain = NULL, updated_at = now()
WHERE victim_id = 'k4h3j6kJM7vXuzpnexWIq';

-- SmartBuy is an electronics retailer/e-commerce business, not an unknown
-- broadline-retail objective.
UPDATE victims
SET industry = 'specialty_retail', organization_type = 'private', updated_at = now()
WHERE id = 'v_gQRUJ8UVbayV5FPkUbx';

UPDATE incident_victims
SET industry = 'specialty_retail', organization_type = 'private', updated_at = now()
WHERE victim_id = 'v_gQRUJ8UVbayV5FPkUbx';

-- TSJ actor evidence used tsj.gov.ve, while the canonical official target is
-- tsj.gob.ve. Preserve uncertainty instead of asserting a resolved .gov.ve site.
UPDATE incident_victims
SET industry = 'justice_system', updated_at = now()
WHERE incident_id = 'ztT5VUv3wIZMP1LfBXDkV'
	AND victim_id = 'h0dl0C5sTEgVFGx8-aebJ';

UPDATE incidents
SET
	description = 'El 1 de agosto de 2024, el colectivo hacktivista Anonymous afirmó haber lanzado un ataque distribuido de denegación de servicio (DDoS) contra el Tribunal Supremo de Justicia (TSJ) de Venezuela como parte de la campaña #VenezuelaLibre. La evidencia controlada por el actor hace referencia a tsj.gov.ve, mientras que el dominio oficial/canónico del TSJ es tsj.gob.ve; por ello se conserva incertidumbre sobre el dominio exacto afectado. No se encontró evidencia de violación de datos ni compromiso de sistemas judiciales internos más allá de la disponibilidad del sitio público.',
	updated_at = now()
WHERE id = 'ztT5VUv3wIZMP1LfBXDkV';

-- Records with no stable target-specific public evidence should not keep
-- counting against named objectives.
UPDATE incidents
SET
	title = 'Reclamo de Anonymous Venezuela previamente atribuido a la UBA (evidencia pública insuficiente)',
	description = 'El registro se conserva como reclamo no confirmado de la campaña #OpVenezuela de agosto de 2024. La evidencia pública recuperable no nombra a la Universidad Bicentenaria de Aragua ni a secretariauba.net.ve; la atribución a UBA dependía de una captura local/no publicada. Hasta agregar un artefacto verificable que nombre a la UBA, el incidente se marca como retraído para evitar atribuirlo a ese objetivo.',
	verification_status = 'retracted',
	updated_at = now()
WHERE id = '5Ep37g35MsaL7DZvaKYZr';

UPDATE incidents
SET
	title = 'Reclamo GhostSec sobre XV Censo Nacional de Población y Vivienda (fuente pública no recuperable)',
	description = 'El registro se conserva como reclamo retirado: la única fuente pública identificada fue una publicación de X ahora no recuperable y no se encontró fuente independiente, oficial, CERT ni archivo público que nombre a xvcenso.gob.ve como objetivo de GhostSec/W0nd3rGhost. Hasta agregar evidencia estable, no debe contarse como incidente atribuido al XV Censo Nacional de Población y Vivienda.',
	verification_status = 'retracted',
	updated_at = now()
WHERE id = '13zvXyiACOcQAHEBm5hxu';

UPDATE incidents
SET
	title = 'Reclamo no verificable sobre base de datos de distribuidor venezolano de telecomunicaciones no identificado',
	description = 'El registro se conserva como reclamo retirado: la única fuente conocida era un hilo de DarkForums no accesible sobre una supuesta base de datos de 250.000 registros de un distribuidor venezolano de telecomunicaciones no identificado. No se encontró copia pública, fuente secundaria confiable ni víctima identificable que permita verificar el objetivo.',
	verification_status = 'retracted',
	updated_at = now()
WHERE id = 'MDJ3cX7YaBioP7EzmEs-3';

DELETE FROM incident_victims
WHERE incident_id IN ('5Ep37g35MsaL7DZvaKYZr', '13zvXyiACOcQAHEBm5hxu', 'MDJ3cX7YaBioP7EzmEs-3');

DELETE FROM victims v
WHERE v.id IN ('_Wa_Ql1hxa7Vcfqfa2HbX', 'XJHgjjNITa3gDkD7YTU0R', 'iygkJi5GGqqz4fTIQ2YvF')
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims iv
		WHERE iv.victim_id = v.id
	);

UPDATE incident_verifications
SET
	missing_evidence_items = missing_evidence_items || '["2026-07-05 segunda revisión: se retiró la relación con el objetivo nombrado porque no existe evidencia pública estable que lo identifique."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 segunda revisión de objetivos: marcado como retracted y desvinculado del objetivo para evitar conteo público contra una víctima no verificable."]'::jsonb,
	updated_at = now()
WHERE incident_id IN ('5Ep37g35MsaL7DZvaKYZr', '13zvXyiACOcQAHEBm5hxu', 'MDJ3cX7YaBioP7EzmEs-3');

-- Observed PNB evidence points to this historical/observed domain, while the
-- canonical CPNB profile can keep its current site separately.
UPDATE incident_victims
SET
	website_url = 'https://policianacionalbolivariana.org/',
	domain = 'policianacionalbolivariana.org',
	updated_at = now()
WHERE incident_id = 'yC9mE1ejGFUg0IC43kjrQ'
	AND victim_id = 'mqmuzIMH8fKamBU270Y8X';

UPDATE incident_victims
SET industry = 'military_defense', updated_at = now()
WHERE incident_id = '0kku5JSXz6cQz0XuoRoAD'
	AND victim_id = 'c2QM7sWXwHm4e3ZSzeeMW';

UPDATE victims
SET organization_type = 'government', updated_at = now()
WHERE id IN ('Ekx5Z1Xi93alVVlzibxBX', 'victim-mining-ministry-ve', 'fi7Q4SI7ychBkPkUcBvOK');

UPDATE incident_victims
SET organization_type = 'government', updated_at = now()
WHERE victim_id IN ('Ekx5Z1Xi93alVVlzibxBX', 'victim-mining-ministry-ve', 'fi7Q4SI7ychBkPkUcBvOK');

UPDATE incident_victims
SET organization_type = 'private', updated_at = now()
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C'
	AND victim_id = 'uByX4PfAYoHq04aeJ2SxW';

-- Mining-sector claim: public sources in this row support L4TAMFUCK3R$, not a
-- GordonFreeman alias for this specific claim.
DELETE FROM incident_attackers
WHERE incident_id = 'mining-ministry-l4tamfuck3r-2026-06-21'
	AND name = 'GordonFreeman';

UPDATE incidents
SET
	title = 'L4TAMFUCK3R$ reclama filtración de base de datos del sector minero estatal venezolano',
	description = 'El 21 de junio de 2026 se publicó un reclamo atribuido a L4TAMFUCK3R$ sobre una supuesta base de datos completa del Ministerio de Minería de Venezuela y entidades vinculadas como CVG, CVM, SENAFIM y MINERVEN. Reportes públicos de inteligencia de dark web describen aproximadamente 10 mil registros de empleados o contratistas y datos administrativos, laborales, de contacto, ubicación, traslado y vehículos. La página directa de DarkForums está protegida por desafío de navegador, pero el título y el reclamo están replicados en fuentes públicas. No se encontró confirmación oficial ni validación forense independiente.',
	updated_at = now()
WHERE id = 'mining-ministry-l4tamfuck3r-2026-06-21';

-- PSUV Nueva Esparta: archived defacement evidence is dated 2024-08-01; the
-- previous 2024-08-20 date relied on a weaker/social claim.
UPDATE victims
SET industry = 'political_party', organization_type = 'unknown', updated_at = now()
WHERE id = 'jwA0RZ0I9nE8meyQqDwtt';

UPDATE incident_victims
SET industry = 'political_party', organization_type = 'unknown', updated_at = now()
WHERE victim_id = 'jwA0RZ0I9nE8meyQqDwtt';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2024-08-01',
	attacker_claimed_at = NULL,
	primary_timeline_date = '2024-08-01',
	updated_at = now()
WHERE incident_id = 'IiDeIady9lVZZtnERT6f8';

UPDATE incident_chronology_events
SET
	occurred_at = '2024-08-01',
	description = 'La captura archivada muestra el sitio del PSUV Nueva Esparta defaceado para el 1 de agosto de 2024; la fecha previa del 20 de agosto dependía de una fuente social más débil.',
	updated_at = now()
WHERE incident_id = 'IiDeIady9lVZZtnERT6f8'
	AND sequence = 1;

UPDATE incidents
SET
	description = 'Para el 1 de agosto de 2024, una captura archivada del sitio nuevaesparta.psuv.org.ve mostraba una desfiguración asociada a la ola #OpVenezuela contra sitios vinculados al gobierno venezolano después de las elecciones de 2024. La fecha principal se cambió a la evidencia archivada; no hay evidencia confirmada de filtración de datos o pérdidas materiales significativas.',
	updated_at = now()
WHERE id = 'IiDeIady9lVZZtnERT6f8';

-- Mixed person/civil-society target classes are not private companies.
UPDATE incident_victims
SET organization_type = 'unknown', updated_at = now()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c'
	AND victim_id = 'zVNJ1N_zqpzEJ6DZga8UR';

UPDATE victims
SET entity_sector = 'other', updated_at = now()
WHERE id = 'xloPUeA3UEeNPG5Qo8pQ7';

UPDATE incident_victims
SET sector = 'other', updated_at = now()
WHERE victim_id = 'xloPUeA3UEeNPG5Qo8pQ7';

-- VenApp is a government public-service platform in this context.
UPDATE victims
SET entity_sector = 'government', industry = 'government_digital_services', organization_type = 'government', updated_at = now()
WHERE id = '8MkdQJmK_-FQpYGCKKs_k';

UPDATE incident_victims
SET sector = 'government', industry = 'government_digital_services', organization_type = 'government', updated_at = now()
WHERE victim_id = '8MkdQJmK_-FQpYGCKKs_k';

COMMIT;
