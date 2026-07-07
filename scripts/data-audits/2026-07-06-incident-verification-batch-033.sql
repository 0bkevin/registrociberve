BEGIN;

-- Manual audit batch 033.
-- Scope: .tmp/manual-incident-audit/batch-033.json.
-- Continuation of The Binary Guardians per-target website campaign audit.

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement_or_dns_redirection',
	confidence_level = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-inces-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Public reporting links the target to The Binary Guardians website defacement/redirection campaign. No source confirms data theft or internal system compromise for this specific target.',
	source_id = CASE incident_id
		WHEN 'tbguardians-ivss-2017-08-07' THEN 'tbguardians-ivss-2017-08-07-source-3'
		WHEN 'tbguardians-saime-2017-08-07' THEN 'tbguardians-saime-2017-08-07-source-4'
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'tbguardians-viceministerio-africa-2017-08-07-source-2'
		WHEN 'tbguardians-pnb-2017-08-07' THEN 'tbguardians-pnb-2017-08-07-source-4'
		WHEN 'tbguardians-asamblea-nacional-2017-08-07' THEN 'tbguardians-asamblea-nacional-2017-08-07-source-6'
		WHEN 'tbguardians-cne-2017-08-07' THEN 'tbguardians-cne-2017-08-07-source-3'
		WHEN 'tbguardians-tsj-2017-08-07' THEN 'tbguardians-tsj-2017-08-07-source-4'
		WHEN 'tbguardians-cantv-2017-08-07' THEN 'tbguardians-cantv-2017-08-07-source-5'
		WHEN 'tbguardians-inces-2017-08-07' THEN 'tbguardians-inces-2017-08-07-source-1'
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'tbguardians-bancaribe-2017-08-07-source-1'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-ivss-2017-08-07',
	'tbguardians-saime-2017-08-07',
	'tbguardians-viceministerio-africa-2017-08-07',
	'tbguardians-pnb-2017-08-07',
	'tbguardians-asamblea-nacional-2017-08-07',
	'tbguardians-cne-2017-08-07',
	'tbguardians-tsj-2017-08-07',
	'tbguardians-cantv-2017-08-07',
	'tbguardians-inces-2017-08-07',
	'tbguardians-bancaribe-2017-08-07'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement/redirection campaign affecting public web portals; exact method varied or is not public.',
	confidence_level = 'medium',
	source_id = CASE incident_id
		WHEN 'tbguardians-ivss-2017-08-07' THEN 'tbguardians-ivss-2017-08-07-source-3'
		WHEN 'tbguardians-saime-2017-08-07' THEN 'tbguardians-saime-2017-08-07-source-4'
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'tbguardians-viceministerio-africa-2017-08-07-source-2'
		WHEN 'tbguardians-pnb-2017-08-07' THEN 'tbguardians-pnb-2017-08-07-source-4'
		WHEN 'tbguardians-asamblea-nacional-2017-08-07' THEN 'tbguardians-asamblea-nacional-2017-08-07-source-6'
		WHEN 'tbguardians-cne-2017-08-07' THEN 'tbguardians-cne-2017-08-07-source-3'
		WHEN 'tbguardians-tsj-2017-08-07' THEN 'tbguardians-tsj-2017-08-07-source-4'
		WHEN 'tbguardians-cantv-2017-08-07' THEN 'tbguardians-cantv-2017-08-07-source-5'
		WHEN 'tbguardians-inces-2017-08-07' THEN 'tbguardians-inces-2017-08-07-source-1'
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'tbguardians-bancaribe-2017-08-07-source-1'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-ivss-2017-08-07',
	'tbguardians-saime-2017-08-07',
	'tbguardians-viceministerio-africa-2017-08-07',
	'tbguardians-pnb-2017-08-07',
	'tbguardians-asamblea-nacional-2017-08-07',
	'tbguardians-cne-2017-08-07',
	'tbguardians-tsj-2017-08-07',
	'tbguardians-cantv-2017-08-07',
	'tbguardians-inces-2017-08-07',
	'tbguardians-bancaribe-2017-08-07'
) AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["public_website", "dns_resolution_or_web_redirection"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'tbguardians-ivss-2017-08-07' THEN 'IVSS/ivss.gob.ve was named by EFE/El Pitazo/IT Projects as affected in The Binary Guardians campaign. No data exposure or internal system compromise was reported.'
		WHEN 'tbguardians-saime-2017-08-07' THEN 'SAIME/saime.gob.ve was named by EFE/BBC/El Pitazo as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'The Viceministerio para Africa portal was listed in the campaign by El Pitazo/IT Projects, without direct victim confirmation or data exposure.'
		WHEN 'tbguardians-pnb-2017-08-07' THEN 'PNB/policianacional.gob.ve was named by EFE/BBC/El Pitazo/Freedom House as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-asamblea-nacional-2017-08-07' THEN 'Asamblea Nacional website was reported defaced/affected in The Binary Guardians campaign. This is separate from the January 2018 social-media account takeover.'
		WHEN 'tbguardians-cne-2017-08-07' THEN 'CNE website was named across EFE/BBC/Freedom House/government-linked reporting as affected in The Binary Guardians campaign. No data exposure was reported.'
		WHEN 'tbguardians-tsj-2017-08-07' THEN 'TSJ website was named by EFE/BBC/IBTimes/Freedom House as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-cantv-2017-08-07' THEN 'CANTV portal/NIC.ve-related DNS redirection was discussed in public and government-linked reporting. This record is limited to the public portal/DNS redirection portion, not later telecom service outage impacts.'
		WHEN 'tbguardians-inces-2017-08-07' THEN 'INCES/INCE was listed by IT Projects/Maduradas as affected in the campaign, without direct victim confirmation or data exposure.'
		ELSE 'Bancaribe was listed by El Pitazo among affected pages in the campaign. Evidence is single-source/campaign-list based and does not confirm data exposure or internal banking-system compromise.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-ivss-2017-08-07',
	'tbguardians-saime-2017-08-07',
	'tbguardians-viceministerio-africa-2017-08-07',
	'tbguardians-pnb-2017-08-07',
	'tbguardians-asamblea-nacional-2017-08-07',
	'tbguardians-cne-2017-08-07',
	'tbguardians-tsj-2017-08-07',
	'tbguardians-cantv-2017-08-07',
	'tbguardians-inces-2017-08-07',
	'tbguardians-bancaribe-2017-08-07'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'low'::incident_severity_level
		WHEN 'tbguardians-inces-2017-08-07' THEN 'low'::incident_severity_level
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'low'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'minimal'::functional_impact
		WHEN 'tbguardians-inces-2017-08-07' THEN 'minimal'::functional_impact
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'minimal'::functional_impact
		ELSE 'degraded_non_critical'::functional_impact
	END,
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = CASE incident_id
		WHEN 'tbguardians-ivss-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-saime-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-pnb-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-asamblea-nacional-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-cne-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-tsj-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-cantv-2017-08-07' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'none'::public_confidence_impact
		WHEN 'tbguardians-inces-2017-08-07' THEN 'none'::public_confidence_impact
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'none'::public_confidence_impact
		ELSE 'limited'::public_confidence_impact
	END,
	confidence_level = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-inces-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Website defacement/redirection in a public campaign; no confirmed data exposure, internal compromise, or lasting service outage for the individual target.',
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-ivss-2017-08-07',
	'tbguardians-saime-2017-08-07',
	'tbguardians-viceministerio-africa-2017-08-07',
	'tbguardians-pnb-2017-08-07',
	'tbguardians-asamblea-nacional-2017-08-07',
	'tbguardians-cne-2017-08-07',
	'tbguardians-tsj-2017-08-07',
	'tbguardians-cantv-2017-08-07',
	'tbguardians-inces-2017-08-07',
	'tbguardians-bancaribe-2017-08-07'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-inces-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'tbguardians-ivss-2017-08-07' THEN 'tbguardians-ivss-2017-08-07-source-3'
		WHEN 'tbguardians-saime-2017-08-07' THEN 'tbguardians-saime-2017-08-07-source-4'
		WHEN 'tbguardians-viceministerio-africa-2017-08-07' THEN 'tbguardians-viceministerio-africa-2017-08-07-source-2'
		WHEN 'tbguardians-pnb-2017-08-07' THEN 'tbguardians-pnb-2017-08-07-source-4'
		WHEN 'tbguardians-asamblea-nacional-2017-08-07' THEN 'tbguardians-asamblea-nacional-2017-08-07-source-5'
		WHEN 'tbguardians-cne-2017-08-07' THEN 'tbguardians-cne-2017-08-07-source-7'
		WHEN 'tbguardians-tsj-2017-08-07' THEN 'tbguardians-tsj-2017-08-07-source-6'
		WHEN 'tbguardians-cantv-2017-08-07' THEN 'tbguardians-cantv-2017-08-07-source-5'
		WHEN 'tbguardians-inces-2017-08-07' THEN 'tbguardians-inces-2017-08-07-source-1'
		WHEN 'tbguardians-bancaribe-2017-08-07' THEN 'tbguardians-bancaribe-2017-08-07-source-1'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-ivss-2017-08-07',
	'tbguardians-saime-2017-08-07',
	'tbguardians-viceministerio-africa-2017-08-07',
	'tbguardians-pnb-2017-08-07',
	'tbguardians-asamblea-nacional-2017-08-07',
	'tbguardians-cne-2017-08-07',
	'tbguardians-tsj-2017-08-07',
	'tbguardians-cantv-2017-08-07',
	'tbguardians-inces-2017-08-07',
	'tbguardians-bancaribe-2017-08-07'
);

COMMIT;
