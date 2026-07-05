-- Restore the UBA objective claim after a broader English/Spanish search.
--
-- This record should not be treated as verified or partially verified, but the
-- expanded review found enough public target-specific provenance to keep it as
-- an unverified actor claim. Do not store credentials from the actor post.

BEGIN;

-- UBA / secretariauba.net.ve: restore as an unverified actor claim.
UPDATE incidents
SET
	title = 'Anonymous Venezuela reclama exposición de acceso a secretariauba.net.ve / UBA',
	description = 'El 17 de agosto de 2024, una publicación pública atribuida a Anonymous Venezuela nombró el portal secretariauba.net.ve, asociado a la Universidad Bicentenaria de Aragua (UBA), y mostró indicios de acceso/credenciales. Por seguridad, este registro no almacena ni reproduce credenciales. No se encontró confirmación oficial, reporte técnico independiente ni validación forense; se conserva como reclamo de actor no verificado.',
	incident_type = 'credential_leak',
	verification_status = 'unverified',
	updated_at = now()
WHERE id = '5Ep37g35MsaL7DZvaKYZr';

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
	'5Ep37g35MsaL7DZvaKYZr',
	v.id,
	v.name,
	v.website_url,
	v.domain,
	v.entity_sector,
	v.industry,
	v.organization_type
FROM victims v
WHERE v.id = '_Wa_Ql1hxa7Vcfqfa2HbX'
ON CONFLICT (incident_id, victim_id) DO UPDATE SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

UPDATE incident_evidence_sources
SET
	title = 'Anonymous Venezuela X post naming secretariauba.net.ve / UBA',
	source_category = 'threat_actor_claim',
	evidence_purpose = 'primary',
	confidence_level = 'low',
	supported_claims = '["victim domain", "threat actor claim", "claim date", "credential-like proof withheld"]'::jsonb,
	relevance_explanation = 'Public X/search metadata for the actor post names secretariauba.net.ve, a UBA student portal. The post appears to include credential-like proof; credentials are intentionally not copied or stored in this registry.',
	uncertainty_explanation = 'No official confirmation, independent technical report, or forensic validation confirms that the access was valid or that systems/data were compromised.',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr'
	AND display_order = 1;

UPDATE incident_verifications
SET
	missing_evidence_items = missing_evidence_items || '["2026-07-05 expanded search: public actor-post metadata names secretariauba.net.ve, but no official or independent confirmation was found."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 expanded EN/ES search: restored UBA relationship as unverified actor claim; credentials from public post are not stored."]'::jsonb,
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr';

COMMIT;
