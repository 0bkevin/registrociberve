BEGIN;

-- Manual audit batch 037.
-- Scope: .tmp/manual-incident-audit/batch-037.json.

-- Source cleanup for #Op15O defacements and the Rocio San Miguel N33 record.
UPDATE incident_evidence_sources
SET
	publisher_name = 'HackRead',
	title = 'Anonymous Venezuela Defaces Venezuelan Police and Military Websites for #Op15O',
	source_category = 'media_report',
	evidence_purpose = 'primary',
	supported_claims = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN
			'["Anonymous Venezuela claimed defacement activity under #Op15O", "Targets included etm.mil.ve and ATMB-related domains", "HackRead linked a Zone-H mirror for etm.mil.ve", "No data theft was reported"]'::jsonb
		ELSE
			'["Anonymous Venezuela claimed defacement activity under #Op15O", "Targets included policiamunicipalvargas.gob.ve", "HackRead reported the site was showing a deface page at publication time", "No data theft was reported"]'::jsonb
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1',
	'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1'
);

UPDATE incident_evidence_sources
SET
	url = 'https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/',
	publisher_name = 'CBS News / Associated Press',
	published_at = '2011-09-27',
	title = 'Chavez critics find themselves under hack attack',
	source_category = 'media_report',
	evidence_purpose = 'primary',
	confidence_level = 'high',
	supported_claims = '["Rocio San Miguel was named as a victim whose Twitter account was taken over", "Personal photos/documents and threats appeared on the N33 Twitter feed", "N33 claimed responsibility for the broader Twitter attacks", "Twitter and Google assessed phishing as the likely method for these account takeovers"]'::jsonb,
	updated_at = now()
WHERE id = 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1';

-- Normalize N33 victims as people/public-interest targets, not public services.
UPDATE victims
SET
	victim_kind = 'person',
	criticality = 'important',
	public_service = false,
	organization_type = 'unknown',
	updated_at = now()
WHERE id IN (
	'zVNJ1N_zqpzEJ6DZga8UR',
	'victim-rocio-san-miguel',
	'victim-berenice-gomez',
	'victim-ibeyise-pacheco',
	'victim-leonardo-padron',
	'victim-luis-carlos-diaz',
	'victim-nelson-bocaranda'
);

UPDATE incident_victims
SET
	victim_kind = 'person',
	criticality = 'important',
	public_service = false,
	organization_type = 'unknown',
	incident_victim_role = CASE victim_id WHEN 'zVNJ1N_zqpzEJ6DZga8UR' THEN 'data_subject_group'::incident_victim_role ELSE 'direct_victim'::incident_victim_role END,
	updated_at = now()
WHERE incident_id IN (
	'tCJ7XuydwX_ysN_I_Eg8c',
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
);

-- Add Movilnet because the SwichSmoke leak explicitly included Movilnet messages.
INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	website_url,
	domain,
	sector,
	industry,
	organization_type,
	victim_kind,
	criticality,
	public_service,
	incident_victim_role
)
SELECT
	'FxsgaGcmW9GkdNHNtYNLa',
	'nsJiYI-lxx-kfwdxrrbMA',
	'Telecomunicaciones Movilnet, C.A.',
	'https://www.movilnet.com.ve/sitio/',
	'movilnet.com.ve',
	'communication_services',
	'mobile_telecommunications',
	'state_owned',
	'organization',
	'essential',
	true,
	'direct_victim'
WHERE NOT EXISTS (
	SELECT 1
	FROM incident_victims
	WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa' AND victim_id = 'nsJiYI-lxx-kfwdxrrbMA'
);

-- Classification and vector normalization.
UPDATE incident_classifications
SET
	subcategory = 'website_defacement',
	rationale = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'HackRead and reposted target lists support a public website defacement of etm.mil.ve/ATMB-related domains during #Op15O. No source supports data theft or critical operational disruption.'
		ELSE 'HackRead and contemporaneous reposts report a public website defacement of Policia Municipal de Vargas during #Op15O. Evidence is weaker than ATMB because no independent mirror was found in this review.'
	END,
	source_id = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1'
		ELSE 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1'
	END,
	confidence_level = CASE incident_id WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	updated_at = now()
WHERE incident_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16'
) AND is_primary = true;

UPDATE incident_classifications
SET
	subcategory = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'social_media_account_takeover_campaign'
		ELSE 'social_media_account_takeover'
	END,
	rationale = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'CPJ, AP/CBS and other sources document a campaign of N33 takeovers against journalists, writers, activists and opposition figures; named victims are represented separately where public sourcing supports them.'
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'CBS/AP directly names Rocio San Miguel as a victim whose Twitter account was taken over and whose personal material appeared on the N33 feed.'
		ELSE 'CPJ directly names the victim or records the broader N33 account-takeover campaign against Venezuelan journalists/opposition figures.'
	END,
	source_id = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'ZTvPA4nxIakv-Eg7nagso'
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1'
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'audit-src-n33-berenice-gomez-twitter-2011-09-1'
		WHEN 'n33-ibeyise-pacheco-twitter-2011-09' THEN 'audit-src-n33-ibeyise-pacheco-twitter-2011-09-1'
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'audit-src-n33-leonardo-padron-twitter-2011-09-1'
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN 'audit-src-n33-luis-carlos-diaz-twitter-2011-09-1'
		ELSE 'audit-src-n33-nelson-bocaranda-twitter-2011-09-1'
	END,
	confidence_level = 'high',
	updated_at = now()
WHERE incident_id IN (
	'tCJ7XuydwX_ysN_I_Eg8c',
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
) AND is_primary = true;

UPDATE incident_classifications
SET
	rationale = 'Pastebin actor claim and DataBreaches coverage support a public leak of CANTV customer data, CANTV proxy material, and Movilnet messages by SwichSmoke. No official CANTV confirmation was found.',
	source_id = 'IeIlLCtjQxexPpCXTYb2K',
	confidence_level = 'high',
	updated_at = now()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE
		WHEN incident_id IN ('anonvz-atmb-op15o-defacement-2013-10-16', 'anonvz-policia-vargas-op15o-defacement-2013-10-16') THEN 'web'::incident_vector
		WHEN incident_id IN ('tCJ7XuydwX_ysN_I_Eg8c', 'n33-rocio-san-miguel-twitter-2011-09', 'n33-berenice-gomez-twitter-2011-09', 'n33-ibeyise-pacheco-twitter-2011-09', 'n33-leonardo-padron-twitter-2011-09', 'n33-luis-carlos-diaz-twitter-2011-09', 'n33-nelson-bocaranda-twitter-2011-09') THEN 'email_phishing'::incident_vector
		ELSE 'unknown'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'Public website defacement of etm.mil.ve/ATMB-related domains; exact exploit path is not public.'
		WHEN 'anonvz-policia-vargas-op15o-defacement-2013-10-16' THEN 'Reported public website defacement of policiamunicipalvargas.gob.ve; exact exploit path is not public.'
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'AP/CBS reports Twitter and Google assessed phishing as the likely method behind the N33 account-takeover campaign.'
		WHEN 'FxsgaGcmW9GkdNHNtYNLa' THEN 'Initial access path into CANTV/Movilnet material is not public; evidence is a public Pastebin leak and breach-reporting coverage.'
		ELSE 'N33 social-media account takeover; public campaign reporting says phishing was the likely method, but the exact victim-specific lure is not public.'
	END,
	confidence_level = CASE
		WHEN incident_id = 'FxsgaGcmW9GkdNHNtYNLa' THEN 'unknown'::confidence_level
		WHEN incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	source_id = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1'
		WHEN 'anonvz-policia-vargas-op15o-defacement-2013-10-16' THEN 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1'
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'jI6xHvT-XWO4XUyabFu6g'
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1'
		WHEN 'FxsgaGcmW9GkdNHNtYNLa' THEN 'IeIlLCtjQxexPpCXTYb2K'
		ELSE 'ZTvPA4nxIakv-Eg7nagso'
	END,
	updated_at = now()
WHERE incident_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16',
	'tCJ7XuydwX_ysN_I_Eg8c',
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09',
	'FxsgaGcmW9GkdNHNtYNLa'
) AND is_primary = true;

-- Impacts.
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
	affected_system_types = '["public_website"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'Public website defacement of etm.mil.ve/ATMB-related domains during #Op15O. No public source reports data theft, internal military-system compromise, or critical-service disruption.'
		ELSE 'Reported public website defacement of Policia Municipal de Vargas during #Op15O. Evidence is primarily HackRead/repost-based, and no public source reports data theft or public-safety service disruption.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16'
);

UPDATE incident_impacts
SET
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN '["twitter_accounts", "email_accounts", "private_messages"]'::jsonb
		ELSE '["twitter_account", "email_account_or_recovery_channel"]'::jsonb
	END,
	exposed_data_types = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN '["account_profiles", "email_addresses", "private_direct_messages", "contacts", "personal_information"]'::jsonb
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN '["personal_photos", "personal_documents", "private_account_content"]'::jsonb
		ELSE '["account_profile", "private_direct_messages_potentially_accessible"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'N33 took over Twitter and, in some cases, email accounts of journalists, writers, activists, and opposition figures. Sources report about 30 cases in 2011 and at least 14 more in 2012, with insults, threats, pro-government messaging, and access risk to direct messages/personal data.'
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'Rocio San Miguel''s Twitter account was taken over; CBS/AP reports personal photos/documents and threats appeared on the N33 feed. Exact date is represented by the campaign reference date because the public source does not give a precise takeover timestamp.'
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'Berenice Gomez was named by CPJ as a N33 account-takeover victim and as receiving threatening calls from people identifying as N33. Victim-specific technical details are not public.'
		WHEN 'n33-ibeyise-pacheco-twitter-2011-09' THEN 'Ibeyise Pacheco was named by CPJ/Knight Center as a N33 account-takeover victim. Victim-specific technical details are not public.'
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'Leonardo Padron was named by CPJ/AP as a N33 account-takeover victim, with unauthorized posts and lockout from his Twitter account. Victim-specific technical details are limited.'
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN 'Luis Carlos Diaz told CPJ that N33 had hacked his Twitter account several times over the prior year. Victim-specific technical details are limited.'
		ELSE 'Nelson Bocaranda was named by CPJ as a N33 account-takeover victim; the incident exposed his account and direct-message risk but public sources do not provide separate technical details.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tCJ7XuydwX_ysN_I_Eg8c',
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
);

UPDATE incident_impacts
SET
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	service_disrupted = false,
	affected_system_types = '["cantv_customer_database", "cantv_proxy_material", "movilnet_messages", "pastebin_leak"]'::jsonb,
	exposed_data_types = '["names", "addresses", "phone_numbers", "email_addresses", "passwords", "national_id_numbers", "pins", "credit_card_numbers", "mobile_messages"]'::jsonb,
	impact_description = 'SwichSmoke publicly leaked CANTV customer data and related CANTV/Movilnet material on Pastebin, corroborated by DataBreaches. Exposed fields reportedly included names, addresses, phones, emails, passwords, national IDs, PINs, credit-card numbers, proxy material, and Movilnet messages. No service outage or official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

-- Severity recalibration.
UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'Public website defacement of a military academy domain; no confirmed data theft, internal compromise, or critical-service disruption.'
		ELSE 'Reported public website defacement of a municipal police site; no confirmed data theft or public-safety service disruption, and evidence is weaker than ATMB.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = CASE incident_id WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'sensitive_personal_data'::information_impact ELSE 'suspected'::information_impact END,
	recoverability = 'regular',
	affected_scope = CASE incident_id WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'cross_sector'::affected_scope ELSE 'single_user'::affected_scope END,
	critical_service_impact = 'none',
	public_confidence_impact = CASE incident_id WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'moderate'::public_confidence_impact ELSE 'limited'::public_confidence_impact END,
	confidence_level = CASE incident_id WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = CASE incident_id
		WHEN 'tCJ7XuydwX_ysN_I_Eg8c' THEN 'Campaign-level account takeovers against journalists, activists, writers, and opposition figures, with access to private messages/personal data and intimidation effects; no critical-service disruption.'
		ELSE 'Named victim in the N33 account-takeover campaign; account control and private-message exposure risk are supported, but victim-specific technical details are limited.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tCJ7XuydwX_ysN_I_Eg8c',
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'sensitive_personal_data',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Confirmed public leak claim and breach reporting for CANTV customer data and Movilnet messages, including sensitive identifiers, credentials/PINs, and financial-card data; no service availability impact reported.',
	updated_at = now()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

-- Attribution cleanup, including duplicate N33 attacker consolidation.
UPDATE incident_attackers
SET
	attacker_id = 'attacker-n33',
	attribution_confidence = 'high',
	attribution_basis = 'actor_claim',
	claim_source_id = 'ZTvPA4nxIakv-Eg7nagso',
	updated_at = now()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	claim_source_id = CASE incident_id
		WHEN 'n33-rocio-san-miguel-twitter-2011-09' THEN 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1'
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'audit-src-n33-berenice-gomez-twitter-2011-09-1'
		WHEN 'n33-ibeyise-pacheco-twitter-2011-09' THEN 'audit-src-n33-ibeyise-pacheco-twitter-2011-09-1'
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'audit-src-n33-leonardo-padron-twitter-2011-09-1'
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN 'audit-src-n33-luis-carlos-diaz-twitter-2011-09-1'
		ELSE 'audit-src-n33-nelson-bocaranda-twitter-2011-09-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'n33-rocio-san-miguel-twitter-2011-09',
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id WHEN 'FxsgaGcmW9GkdNHNtYNLa' THEN 'high'::confidence_level ELSE attribution_confidence END,
	attribution_basis = CASE incident_id WHEN 'FxsgaGcmW9GkdNHNtYNLa' THEN 'actor_claim'::attribution_basis ELSE 'actor_claim'::attribution_basis END,
	claim_source_id = CASE incident_id
		WHEN 'anonvz-atmb-op15o-defacement-2013-10-16' THEN 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1'
		WHEN 'anonvz-policia-vargas-op15o-defacement-2013-10-16' THEN 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1'
		WHEN 'FxsgaGcmW9GkdNHNtYNLa' THEN '6yqphLgYJuPjfi4_CEMDU'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16',
	'FxsgaGcmW9GkdNHNtYNLa'
);

DELETE FROM attackers
WHERE id = 'LhRCn6dvX5oni8H96RKkP'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_attackers
		WHERE attacker_id = 'LhRCn6dvX5oni8H96RKkP'
	);

COMMIT;
