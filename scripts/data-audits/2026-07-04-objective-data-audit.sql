-- Objective/victim data audit corrections.
--
-- Scope:
-- - remove objective rows with no incident relationship;
-- - remove pseudo-objectives that represent marketplaces/catalogs, not victims;
-- - reassign or normalize objective metadata where the linked evidence identifies
--   a different target, domain, sector, or organization type;
-- - keep aggregate victims only when the current schema cannot cleanly split them.

BEGIN;

-- France Education International's GAEL platform was the breached system in the
-- DELF/DALF incident; Alianza Francesa Caracas was not supported as the direct
-- breached objective.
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
	'victim-france-education-international-gael',
	'France Education International / plataforma GAEL DELF-DALF',
	'https://www.france-education-international.fr',
	'france-education-international.fr',
	'education',
	'language_certification',
	'public',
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
	victim_id = 'victim-france-education-international-gael',
	name = 'France Education International / plataforma GAEL DELF-DALF',
	website_url = 'https://www.france-education-international.fr',
	domain = 'france-education-international.fr',
	sector = 'education',
	industry = 'language_certification',
	organization_type = 'public',
	updated_at = now()
WHERE incident_id = 'sjwDw2gZbtpRHkPpHzvTW'
	AND victim_id = 'Xyod0ZMGFzYokhOXC69qA';

-- Add the TSJ objective to the Team HDP Bancamiga/TSJ claim, because the record
-- title and corroborating source name both victims.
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
	'_VHNcWpSIaJ74ie4MKwmd',
	v.id,
	v.name,
	v.website_url,
	v.domain,
	v.entity_sector,
	v.industry,
	v.organization_type
FROM victims v
WHERE v.id = 'h0dl0C5sTEgVFGx8-aebJ'
ON CONFLICT (incident_id, victim_id) DO UPDATE SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

-- The HvcKMvsoneria33 row points to SENIAT/www.seniat.gob.ve, not the generic
-- gob.ve objective.
UPDATE incident_victims
SET
	victim_id = 'wLCNBdRypyGmzPrY-HksY',
	name = 'Servicio Nacional Integrado de Administración Aduanera y Tributaria (SENIAT)',
	website_url = 'http://www.seniat.gob.ve/',
	domain = 'seniat.gob.ve',
	sector = 'government',
	industry = 'tax_administration',
	organization_type = 'government',
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU'
	AND victim_id = 'k4h3j6kJM7vXuzpnexWIq';

-- ABA Ultra is a CANTV service/asset, not a separate organization.
UPDATE incident_victims
SET
	victim_id = 'FVGGJNz-QZJ5VuDrtc8p7',
	name = 'Compañía Anónima Nacional Teléfonos de Venezuela (CANTV) - ABA Ultra',
	website_url = 'https://uisp.cantv.com.ve/',
	domain = 'uisp.cantv.com.ve',
	sector = 'communication_services',
	industry = 'diversified_telecommunication_services',
	organization_type = 'state_owned',
	updated_at = now()
WHERE incident_id = 'p5tNkLSwcRYS-w5hhzwqy'
	AND victim_id = '96nKB1bgqKxOfTDqzS5Nt';

-- Direct incident-objective metadata fixes where the incident snapshot had the
-- wrong affected domain or classification.
UPDATE incident_victims SET domain = 'consuladodevenezuelaenmadrid.com', website_url = 'https://consuladodevenezuelaenmadrid.com/', updated_at = now()
WHERE incident_id = 'jzaglp8RASnBbnh6Cgydp' AND victim_id = 'zxALJq4KbztqLcld3-mES';

UPDATE incident_victims SET organization_type = 'state_owned', updated_at = now()
WHERE victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

UPDATE incident_victims SET sector = 'financials', industry = 'consumer_finance', organization_type = 'private', updated_at = now()
WHERE incident_id = 'Dj2983SV_VggJW0pMwmnR' AND victim_id = 'm6q5rYsF_6bix75Fr6GYo';

UPDATE incident_victims SET sector = 'energy', industry = 'oil_gas_consumable_fuels', organization_type = 'government', updated_at = now()
WHERE incident_id = 'qkl4sB9dwLXkDRlrWlHfg' AND victim_id = 'xZJjCeJ5S4oB1raUfGPA_';

UPDATE incident_victims SET sector = 'education', industry = 'higher_education', organization_type = 'private', updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr' AND victim_id = '_Wa_Ql1hxa7Vcfqfa2HbX';

UPDATE incident_victims SET sector = 'education', industry = 'higher_education', organization_type = 'government', updated_at = now()
WHERE incident_id = 'vk4PihG4SEcsLET7wuBhN' AND victim_id = 'qUWRkKfgLsW0CgDA8Z5cT';

UPDATE incident_victims SET sector = 'education', industry = 'higher_education', organization_type = 'public', updated_at = now()
WHERE incident_id = 'iokDDdcnSNeqTLe9VmXjx' AND victim_id = 'LUBW9tZcFKqjWL1ctPKwj';

UPDATE incident_victims SET organization_type = 'public', updated_at = now()
WHERE incident_id = 'ej9E2UltcECjRGdlqq_mW' AND victim_id = 'WWUCYyvmc1DAH7fN3pZHD';

UPDATE incident_victims SET organization_type = 'state_owned', updated_at = now()
WHERE incident_id = 'iwmOJ4dBg47DdpZUUZz4K' AND victim_id = 'wyKwnltdPNv_oRCW0x6jz';

UPDATE incident_victims SET industry = 'government_officials', updated_at = now()
WHERE incident_id = 'ZsERpd3VKAHBNI88y0VC5' AND victim_id = '9gFyPdB_-vlWcDMEbxqSb';

UPDATE incident_victims SET sector = 'government', industry = 'hotels_restaurants_leisure', organization_type = 'government', updated_at = now()
WHERE incident_id IN ('-bLXoTByx_gaHGBqBLvL-', '-4-TxxGJejKYA34DiKXSu')
	AND victim_id IN ('Gu1pv8pXVmPwkTgkr3Rrg', 'Lv4ZIwGgUYuxwRyoy4iT5');

-- Canonical objective profile corrections.
UPDATE victims SET industry = 'military_defense', updated_at = now()
WHERE id IN ('pbgNtlCHzJ-qBdB_PvPN5', 'sHo1VD9GgH7238g7OTk3M', 'otkya2SH9pzm4quxp6WzN');

UPDATE victims SET entity_sector = 'other', industry = 'political_party', updated_at = now()
WHERE id = 'v8PM_seOC_Uydk1wWwRhA';

UPDATE incident_victims SET sector = 'other', industry = 'political_party', updated_at = now()
WHERE victim_id = 'v8PM_seOC_Uydk1wWwRhA';

UPDATE victims SET industry = 'media', updated_at = now()
WHERE id = '23UkYWqYEozqgxt_UT_xR';

UPDATE incident_victims SET industry = 'media', updated_at = now()
WHERE victim_id = '23UkYWqYEozqgxt_UT_xR';

UPDATE victims
SET entity_sector = 'health_care', industry = 'pharmaceutical_distribution', updated_at = now()
WHERE id = '-Xp37HpaKLYm6LgyNIJHg';

UPDATE incident_victims
SET sector = 'health_care', industry = 'pharmaceutical_distribution', updated_at = now()
WHERE victim_id = '-Xp37HpaKLYm6LgyNIJHg';

UPDATE victims
SET entity_sector = 'health_care', industry = 'pharmacy_distribution', organization_type = 'state_owned', updated_at = now()
WHERE id = 'UzC4oOKTMjwor5Y6EF5jI';

UPDATE incident_victims
SET sector = 'health_care', industry = 'pharmacy_distribution', organization_type = 'state_owned', updated_at = now()
WHERE victim_id = 'UzC4oOKTMjwor5Y6EF5jI';

UPDATE victims
SET domain = 'farmatodo.com.ve', website_url = 'https://www.farmatodo.com.ve/', industry = 'pharmacy_retail', updated_at = now()
WHERE id = '0JYt4Yq-9KU2WwtE6TjMu';

UPDATE incident_victims
SET industry = 'pharmacy_retail', updated_at = now()
WHERE victim_id = '0JYt4Yq-9KU2WwtE6TjMu';

UPDATE victims
SET domain = NULL, website_url = NULL, organization_type = 'unknown', updated_at = now()
WHERE id IN ('-4yMGTCftCq1F44VWE95T', 'victim-mining-ministry-ve', 'fi7Q4SI7ychBkPkUcBvOK', 'Ekx5Z1Xi93alVVlzibxBX');

UPDATE incident_victims
SET domain = NULL, website_url = NULL, organization_type = 'unknown', updated_at = now()
WHERE victim_id IN ('-4yMGTCftCq1F44VWE95T', 'victim-mining-ministry-ve', 'fi7Q4SI7ychBkPkUcBvOK', 'Ekx5Z1Xi93alVVlzibxBX');

UPDATE victims
SET name = 'Más de 50 sitios web venezolanos, principalmente empresas privadas',
	entity_sector = 'other',
	industry = 'multiple_private_enterprises',
	organization_type = 'private',
	updated_at = now()
WHERE id = 'SHm5cbW9-lAhgu-xvI8zq';

UPDATE incident_victims
SET name = 'Más de 50 sitios web venezolanos, principalmente empresas privadas',
	sector = 'other',
	industry = 'multiple_private_enterprises',
	organization_type = 'private',
	updated_at = now()
WHERE victim_id = 'SHm5cbW9-lAhgu-xvI8zq';

UPDATE victims
SET domain = NULL, website_url = NULL, updated_at = now()
WHERE id = 'TYEZvFd0G87EsDUj7Alwc';

UPDATE incident_victims
SET domain = NULL, website_url = NULL, updated_at = now()
WHERE victim_id = 'TYEZvFd0G87EsDUj7Alwc';

UPDATE victims
SET industry = 'public_health_assistance_program', organization_type = 'government', updated_at = now()
WHERE id = 'vRaGs9DJfgTb4aVvagPvQ';

UPDATE incident_victims
SET industry = 'public_health_assistance_program', organization_type = 'government', updated_at = now()
WHERE victim_id = 'vRaGs9DJfgTb4aVvagPvQ';

UPDATE victims
SET name = 'Plataformas de rifas en Venezuela', industry = 'online_raffle_platforms', organization_type = 'unknown', updated_at = now()
WHERE id = 'DjrGtO_pbwBxTpNdEyngL';

UPDATE incident_victims
SET name = 'Plataformas de rifas en Venezuela', industry = 'online_raffle_platforms', organization_type = 'unknown', updated_at = now()
WHERE victim_id = 'DjrGtO_pbwBxTpNdEyngL';

UPDATE victims
SET entity_sector = 'unknown', industry = 'multiple_corporate_networks', organization_type = 'unknown', updated_at = now()
WHERE id = 'CBuijq9Vgz1LNmuOOUfgI';

UPDATE incident_victims
SET sector = 'unknown', industry = 'multiple_corporate_networks', organization_type = 'unknown', updated_at = now()
WHERE victim_id = 'CBuijq9Vgz1LNmuOOUfgI';

UPDATE victims
SET name = 'Sistema de Gestión Integrado para las Cooperativas (SINCOOP)',
	domain = 'sincoop.sunacoop.gob.ve',
	website_url = 'https://sincoop.sunacoop.gob.ve/',
	industry = 'cooperative_regulation',
	updated_at = now()
WHERE id = 'ZVTNRVbamvaOmBNeSqNpO';

UPDATE incident_victims
SET name = 'Sistema de Gestión Integrado para las Cooperativas (SINCOOP)',
	domain = 'sincoop.sunacoop.gob.ve',
	website_url = 'https://sincoop.sunacoop.gob.ve/',
	industry = 'cooperative_regulation',
	updated_at = now()
WHERE victim_id = 'ZVTNRVbamvaOmBNeSqNpO';

UPDATE incidents
SET title = 'Anónimo reclama ataque contra Sistema de Gestión Integrado para las Cooperativas (SINCOOP)',
	updated_at = now()
WHERE id = 'GMfAVkM-T9cyrjGY_Sf4T'
	AND title ILIKE '%Sistema de Integración y Cooperación Comunal%';

UPDATE victims
SET name = 'Datos electorales venezolanos atribuidos a Smartmatic (reclamo disputado)',
	entity_sector = 'information_technology',
	industry = 'electoral_technology',
	organization_type = 'unknown',
	updated_at = now()
WHERE id = 'Y1gjCvb4G94z6Ped8JxIi';

UPDATE incident_victims
SET name = 'Datos electorales venezolanos atribuidos a Smartmatic (reclamo disputado)',
	sector = 'information_technology',
	industry = 'electoral_technology',
	organization_type = 'unknown',
	updated_at = now()
WHERE victim_id = 'Y1gjCvb4G94z6Ped8JxIi';

UPDATE incidents
SET verification_status = 'disputed', updated_at = now()
WHERE id = 'ZOwEqnbK63nHE7LiUxpR8';

UPDATE victims
SET organization_type = 'state_owned', updated_at = now()
WHERE id = 'fa0EG-oGLpWj8xicIGS2a';

UPDATE incident_victims
SET organization_type = 'state_owned', updated_at = now()
WHERE victim_id = 'fa0EG-oGLpWj8xicIGS2a';

UPDATE victims
SET industry = 'satellite_telecommunications', updated_at = now()
WHERE id = 'dZ5WOwcqRFO7aj4HSrHzs';

UPDATE incident_victims
SET industry = 'satellite_telecommunications', updated_at = now()
WHERE victim_id = 'dZ5WOwcqRFO7aj4HSrHzs';

UPDATE victims
SET entity_sector = 'unknown', industry = 'multiple_unverified_datasets', organization_type = 'unknown', updated_at = now()
WHERE id = 'NUllvammpt9l5TI4AV-9t';

UPDATE incident_victims
SET sector = 'unknown', industry = 'multiple_unverified_datasets', organization_type = 'unknown', updated_at = now()
WHERE victim_id = 'NUllvammpt9l5TI4AV-9t';

UPDATE victims
SET entity_sector = 'other', industry = 'media_and_civil_society', organization_type = 'unknown', updated_at = now()
WHERE id = 'Al254ZcYbtNe0kmFkTlHs';

UPDATE incident_victims
SET sector = 'other', industry = 'media_and_civil_society', organization_type = 'unknown', updated_at = now()
WHERE victim_id = 'Al254ZcYbtNe0kmFkTlHs';

-- Pseudo-objectives that are only catalogs/marketplace listings are not real
-- victim organizations. Keep the incidents, but remove their objective links.
DELETE FROM incident_victims
WHERE victim_id IN ('0E2sHngAS2lZVrZXNpRUj', 'ox-ZWBi2HIoUJkZnaLpFM');

-- Delete orphaned or superseded objectives. Guard every delete so a future link
-- will preserve the row.
DELETE FROM victims v
WHERE v.id IN (
	'Xyod0ZMGFzYokhOXC69qA',
	'96nKB1bgqKxOfTDqzS5Nt',
	'0E2sHngAS2lZVrZXNpRUj',
	'ox-ZWBi2HIoUJkZnaLpFM',
	'z_OQ5u2XdSImnp3er9KMJ',
	'BJ6umw-cWkZ-da4n1p739',
	'6IP4PxgOH9wJsalvLp4Rz',
	'NsHYAnIe0bqATkwhi2y9z',
	'FHtO8MdYxkp_rpxSKnVVw',
	'-P7Oag6EQ2LGMxGc3LKG9'
)
AND NOT EXISTS (
	SELECT 1
	FROM incident_victims iv
	WHERE iv.victim_id = v.id
);

COMMIT;
