BEGIN;

-- Manual audit batch 027.
-- Scope: .tmp/manual-incident-audit/batch-027.json.

-- Correct public-report dates and source metadata for the March 2023 false
-- copyright/impersonation cases.
UPDATE incident_date_summaries
SET publicly_reported_at = '2023-03-20', updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02'
);

UPDATE incident_evidence_sources
SET
	title = 'Portales de El Nacional y Que Pasa En Venezuela fueron limitados tras falsa denuncia por plagio',
	publisher_name = 'Voces del Sur / IPYS Venezuela',
	published_at = '2023-03-20',
	source_category = 'official_statement',
	evidence_purpose = 'primary',
	supported_claims = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN '["Que Pasa En Venezuela was restricted between March 4 and March 5, 2023", "A false copyright/plagiarism complaint was sent from an email impersonating Roberto Deniz", "The outlet removed/restricted access to republished content as a precaution", "No data exfiltration or credential theft was reported"]'::jsonb
		ELSE '["Roberto Deniz was impersonated through the rdeniz.armandoinfo@gmail.com address", "The impersonated address was used to file false copyright/plagiarism complaints against media", "Roberto Deniz and Armando.Info denied sending the complaint", "No compromise of Roberto Deniz accounts was reported"]'::jsonb
	END,
	relevance_explanation = 'Primary civil-society report documenting the impersonated email and false copyright complaint process.',
	uncertainty_explanation = 'The source does not identify the responsible actor or any technical compromise beyond identity impersonation/content-abuse.',
	updated_at = now()
WHERE id IN (
	'audit-src-qpev-false-copyright-restriction-2023-03-04-1',
	'audit-src-roberto-deniz-false-copyright-impersonation-2023-03-02-1'
);

UPDATE incident_classifications
SET
	category = 'fraud',
	subcategory = 'impersonation_or_false_copyright_complaint',
	confidence_level = 'high',
	rationale = 'The verified mechanism was identity impersonation and abuse of copyright/plagiarism complaint processes, not credential phishing.',
	source_id = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'audit-src-qpev-false-copyright-restriction-2023-03-04-1'
		ELSE 'audit-src-roberto-deniz-false-copyright-impersonation-2023-03-02-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'False copyright/plagiarism complaint submitted through an email impersonating Roberto Deniz.'
		ELSE 'Email identity impersonation used to file false copyright/plagiarism complaints against media.'
	END,
	confidence_level = 'high',
	source_id = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'audit-src-qpev-false-copyright-restriction-2023-03-04-1'
		ELSE 'audit-src-roberto-deniz-false-copyright-impersonation-2023-03-02-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02'
) AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN true ELSE false END,
	data_impacted = false,
	systems_impacted = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN true ELSE false END,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN true ELSE false END,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN true ELSE false END,
	affected_system_types = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN '["website_admin_access", "hosting_provider_process", "copyright_complaint_process"]'::jsonb
		ELSE '["identity_impersonation", "copyright_complaint_process"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'QPEV temporarily lost publishing/admin access after an impersonated copyright complaint. The verified impact is content/service availability and integrity abuse, with no reported data exposure.'
		ELSE 'Roberto Deniz was impersonated in false copyright complaints. The verified impact is identity/information integrity abuse; no account compromise or data exposure is reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'medium'::incident_severity_level ELSE 'low'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'degraded_non_critical'::functional_impact ELSE 'none'::functional_impact END,
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = CASE incident_id WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'organization'::affected_scope ELSE 'single_user'::affected_scope END,
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented impersonation/content-abuse incident. No credential theft, data exposure, or confirmed actor identity was reported.',
	updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02'
);

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id IN ('victim-qpev', 'victim-roberto-deniz', 'fM1ULVP7vZ8I04b-OUZ6C');

UPDATE incident_victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE victim_id IN ('victim-qpev', 'victim-roberto-deniz', 'fM1ULVP7vZ8I04b-OUZ6C');

-- Ransomware/extortion listings: classify as ransomware, but keep actor claims
-- separate from independently confirmed victim impact.
UPDATE incident_evidence_sources
SET
	supported_claims = CASE id
		WHEN '-qkMNw7iyUoQswdbRH-0O' THEN '["100x100banco.com listed as a LockBit 3.0 ransomware victim", "Victim country Venezuela", "Ransom deadline January 19, 2023", "Actor/tracker claim of miscellaneous documents and all exfiltrated data"]'::jsonb
		WHEN '1UIF0rJ6a9XpJltEXjBjV' THEN '["100x100banco.com listed as LockBit3 victim", "Discovery date January 7, 2023"]'::jsonb
		WHEN '3bjwWziVc8EpuUEQ87plc' THEN '["Amazing Global de Venezuela listed as LockBit victim", "Victim domain amazing-global.com", "Date discovered December 12, 2022", "Leak size not available"]'::jsonb
		WHEN 'WT5KSW9vCe9F29u6InkHp' THEN '["makler.com.ve listed as LockBit3 victim", "Discovery date September 14, 2022"]'::jsonb
		WHEN '0u4z_ppD6YYXdCMnBf6or' THEN '["makler.com.ve listed as LockBit victim", "Date discovered September 15, 2022"]'::jsonb
		WHEN 'btk3AuRJs2n8YYDhLAkEI' THEN '["Cerveceria Regional listed as Play ransomware victim", "Public ransomware tracker entry"]'::jsonb
		ELSE supported_claims
	END,
	uncertainty_explanation = CASE id
		WHEN '-qkMNw7iyUoQswdbRH-0O' THEN 'Hackmanac relies on public dark-web/leak-site data; it is not a victim confirmation.'
		WHEN '1UIF0rJ6a9XpJltEXjBjV' THEN 'Ransomware.live is a tracker of public ransomware listings and does not by itself validate all impact details.'
		WHEN '3bjwWziVc8EpuUEQ87plc' THEN 'Breachsense confirms the listing metadata but reports leak size as N/A.'
		WHEN 'WT5KSW9vCe9F29u6InkHp' THEN 'Tracker listing; no official victim statement found.'
		WHEN '0u4z_ppD6YYXdCMnBf6or' THEN 'Breachsense confirms the listing metadata but reports leak size as N/A.'
		WHEN 'btk3AuRJs2n8YYDhLAkEI' THEN 'Tracker listing; exact data categories and operational impact require corroboration.'
		ELSE uncertainty_explanation
	END,
	updated_at = now()
WHERE id IN (
	'-qkMNw7iyUoQswdbRH-0O',
	'1UIF0rJ6a9XpJltEXjBjV',
	'3bjwWziVc8EpuUEQ87plc',
	'WT5KSW9vCe9F29u6InkHp',
	'0u4z_ppD6YYXdCMnBf6or',
	'btk3AuRJs2n8YYDhLAkEI'
);

UPDATE incident_evidence_sources
SET
	source_category = 'security_research',
	confidence_level = 'medium',
	uncertainty_explanation = 'The accessible page is a threat-report/news page; public search snippets and analyst notes identify the Telares/Bl00dy entry, but the rendered page does not expose the full text to this audit.',
	updated_at = now()
WHERE id = 'jdrrNOLSEpIoCxlrdBzLf';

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
	relevance_explanation,
	uncertainty_explanation
) VALUES (
	'audit-src-telares-hacknotice-20260706',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	2,
	'https://www.facebook.com/hacknoticefeed/posts/bl00dy-ransomware-gang-encrypted-the-network-servers-of-company-allegedly-hacked/751986189813747/',
	'Bl00dy Ransomware Gang encrypted the network servers of telarespg.com',
	'HackNotice Feed',
	'social_media',
	'corroborating',
	'medium',
	'["Bl00dy ransomware claim against telarespg.com", "Claimed encryption of network servers"]'::jsonb,
	'en',
	'Public HackNotice feed item matching the victim domain and Bl00dy ransomware claim.',
	'Social-media mirror/alert; not a victim statement or independent forensic report.'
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
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	updated_at = now();

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public ransomware/leak-site listings or ransomware trackers identify the incident as ransomware/extortion. Victim-side confirmation remains unavailable.',
	source_id = CASE incident_id
		WHEN '28LbMQE3yABdXPc7r5qma' THEN '-qkMNw7iyUoQswdbRH-0O'
		WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN 'audit-src-telares-hacknotice-20260706'
		WHEN 'TZLSHWHEQ5tCsjaPsO5yv' THEN 'audit-src-cerveceria-databreaches-20260705'
		WHEN 'FCX7Qi7Qkl7nFghFkr96v' THEN '3bjwWziVc8EpuUEQ87plc'
		WHEN 'LgLyuj0rXfmED2tutNLiZ' THEN 'WT5KSW9vCe9F29u6InkHp'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'28LbMQE3yABdXPc7r5qma',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	'TZLSHWHEQ5tCsjaPsO5yv',
	'FCX7Qi7Qkl7nFghFkr96v',
	'LgLyuj0rXfmED2tutNLiZ'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion claim; initial access vector is not public.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = now()
WHERE incident_id IN (
	'28LbMQE3yABdXPc7r5qma',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	'TZLSHWHEQ5tCsjaPsO5yv',
	'FCX7Qi7Qkl7nFghFkr96v',
	'LgLyuj0rXfmED2tutNLiZ'
) AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	confidentiality_impacted = true,
	integrity_impacted = NULL,
	availability_impacted = CASE incident_id WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN true ELSE NULL END,
	data_impacted = true,
	systems_impacted = CASE incident_id WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN true ELSE NULL END,
	people_impacted = NULL,
	money_impacted = NULL,
	service_availability_impacted = false,
	service_disrupted = false,
	affected_system_types = CASE incident_id
		WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN '["network_servers_claimed", "active_directory_claimed"]'::jsonb
		ELSE '[]'::jsonb
	END,
	exposed_data_types = CASE incident_id
		WHEN '28LbMQE3yABdXPc7r5qma' THEN '["miscellaneous_documents_claimed", "corporate_data_claimed"]'::jsonb
		WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN '["active_directory_user_list_claimed", "active_directory_computer_list_claimed"]'::jsonb
		ELSE '["corporate_data_claimed"]'::jsonb
	END,
	exposed_file_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN '28LbMQE3yABdXPc7r5qma' THEN 'LockBit/Hackmanac listings claim exfiltrated miscellaneous documents from 100%Banco and a January 19, 2023 deadline. No official victim confirmation or operational disruption evidence was found.'
		WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN 'Bl00dy claimed encrypted network servers for Telares de Palo Grande and public alerts mention proof files such as AD computer/user CSVs. No victim statement or independent forensic confirmation was found.'
		WHEN 'TZLSHWHEQ5tCsjaPsO5yv' THEN 'Play listed Cerveceria Regional on December 18, 2022 and DataBreaches reported a claimed data dump on December 26. The brewery did not publish a notice or confirm the data categories.'
		WHEN 'FCX7Qi7Qkl7nFghFkr96v' THEN 'Breachsense/Ransomware.live list Amazing Global as a LockBit/Dispossessor ransomware victim. Public sources do not validate leak volume, data categories, or service impact.'
		ELSE 'Ransomware trackers list makler.com.ve as a LockBit victim. Public sources do not validate leak volume, data categories, or service impact.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'28LbMQE3yABdXPc7r5qma',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	'TZLSHWHEQ5tCsjaPsO5yv',
	'FCX7Qi7Qkl7nFghFkr96v',
	'LgLyuj0rXfmED2tutNLiZ'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'proprietary_data',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id WHEN '28LbMQE3yABdXPc7r5qma' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Ransomware/extortion claim corroborated by public trackers or reporting, but without victim confirmation or validated operational impact.',
	updated_at = now()
WHERE incident_id IN (
	'28LbMQE3yABdXPc7r5qma',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	'TZLSHWHEQ5tCsjaPsO5yv',
	'FCX7Qi7Qkl7nFghFkr96v',
	'LgLyuj0rXfmED2tutNLiZ'
);

UPDATE incidents
SET
	description = CASE id
		WHEN 'FCX7Qi7Qkl7nFghFkr96v' THEN 'En diciembre de 2022, Amazing Global, una organizacion privada de TI con sede en Venezuela, fue listada por LockBit como presunta victima de ransomware. El registro publico de Breachsense ubica el descubrimiento el 12 de diciembre de 2022; Ransomware.live conserva una entrada posterior asociada a Dispossessor como republicacion/duplicado. No hay confirmacion oficial de la empresa ni validacion publica del volumen, categorias de datos o impacto operativo.'
		WHEN 'LgLyuj0rXfmED2tutNLiZ' THEN 'En septiembre de 2022, makler.com.ve / Grupo MAKLER fue listado por LockBit como presunta victima de ransomware. Ransomware.live y Breachsense preservan la metadata del reclamo entre el 14 y el 15 de septiembre de 2022. No hay confirmacion oficial de la empresa ni validacion publica del volumen, categorias de datos o impacto operativo.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN ('FCX7Qi7Qkl7nFghFkr96v', 'LgLyuj0rXfmED2tutNLiZ');

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN '28LbMQE3yABdXPc7r5qma' THEN 'THLoi6FcmNmXqvy6hrPCo'
		WHEN 'Rv_JPQ7HZUVFUjgnpmGZZ' THEN 'audit-src-telares-hacknotice-20260706'
		WHEN 'TZLSHWHEQ5tCsjaPsO5yv' THEN 'btk3AuRJs2n8YYDhLAkEI'
		WHEN 'FCX7Qi7Qkl7nFghFkr96v' THEN '3bjwWziVc8EpuUEQ87plc'
		WHEN 'LgLyuj0rXfmED2tutNLiZ' THEN 'WT5KSW9vCe9F29u6InkHp'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'28LbMQE3yABdXPc7r5qma',
	'Rv_JPQ7HZUVFUjgnpmGZZ',
	'TZLSHWHEQ5tCsjaPsO5yv',
	'FCX7Qi7Qkl7nFghFkr96v',
	'LgLyuj0rXfmED2tutNLiZ'
);

-- Guacamaya/Oryx: confirmed public leak, but not a public-service victim.
UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id = 'zNcYOTLvlkqzzUzifZZ0a';

UPDATE incident_victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE incident_id = 'h-as78_M4ksA25eSk-9pk' AND victim_id = 'zNcYOTLvlkqzzUzifZZ0a';

UPDATE incident_evidence_sources
SET
	supported_claims = CASE id
		WHEN 'f0g3OuKD8CqXUn5QRj52b' THEN '["ExtractivistLeaks release by Guacamaya", "Oryx Resources of Venezuela included", "133 GB of hacked emails", "Emails dated up to May 3, 2022", "Oil spill of 175000 liters documented"]'::jsonb
		WHEN '235y5e2cQWXvYcJ-vfVVQ' THEN '["Guacamaya published more than 2 TB of files/emails", "Oryx, an oil company in Venezuela, was among the affected entities", "DDoSecrets published a simultaneous release"]'::jsonb
		ELSE supported_claims
	END,
	relevance_explanation = CASE id
		WHEN 'f0g3OuKD8CqXUn5QRj52b' THEN 'Primary DDoSecrets release for ExtractivistLeaks and Oryx Resources.'
		WHEN '235y5e2cQWXvYcJ-vfVVQ' THEN 'Clearnet media corroboration of the Guacamaya/DDoSecrets ExtractivistLeaks release.'
		ELSE relevance_explanation
	END,
	updated_at = now()
WHERE id IN ('f0g3OuKD8CqXUn5QRj52b', '235y5e2cQWXvYcJ-vfVVQ');

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	systems_impacted = false,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	service_disrupted = false,
	exposed_data_types = '["corporate_email", "internal_communications", "financial_documents", "environmental_incident_records"]'::jsonb,
	impact_description = 'Guacamaya/DDoSecrets publicly released approximately 133 GB of hacked Oryx Resources emails. DDoSecrets and CyberScoop corroborate the dataset, including emails dated up to May 3, 2022 and references to an unreported oil spill.',
	updated_at = now()
WHERE incident_id = 'h-as78_M4ksA25eSk-9pk';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'proprietary_data',
	recoverability = 'not_recoverable',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed large public release of corporate emails from a private oil company; no public evidence of service disruption.',
	updated_at = now()
WHERE incident_id = 'h-as78_M4ksA25eSk-9pk';

-- Palpitar Trujillano / Noticia y Punto: keep account takeover primary and
-- add the DNS-blocking portion as a secondary classification/vector.
INSERT INTO victims (
	id,
	name,
	domain,
	entity_sector,
	industry,
	organization_type,
	victim_kind,
	criticality,
	public_service
) VALUES (
	'victim-noticia-y-punto',
	'Noticia y Punto',
	'noticiaypunto.com',
	'communication_services',
	'digital_media',
	'private',
	'organization',
	'important',
	false
)
ON CONFLICT (id) DO UPDATE SET
	name = EXCLUDED.name,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	victim_kind = EXCLUDED.victim_kind,
	criticality = EXCLUDED.criticality,
	public_service = EXCLUDED.public_service,
	updated_at = now();

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	domain,
	sector,
	industry,
	organization_type,
	victim_kind,
	criticality,
	public_service,
	incident_victim_role
) VALUES (
	'zyDNUoQJEOExpIjuG2rSY',
	'victim-noticia-y-punto',
	'Noticia y Punto',
	'noticiaypunto.com',
	'communication_services',
	'digital_media',
	'private',
	'organization',
	'important',
	false,
	'direct_victim'
)
ON CONFLICT (incident_id, victim_id) DO UPDATE SET
	name = EXCLUDED.name,
	domain = EXCLUDED.domain,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	victim_kind = EXCLUDED.victim_kind,
	criticality = EXCLUDED.criticality,
	public_service = EXCLUDED.public_service,
	incident_victim_role = EXCLUDED.incident_victim_role,
	updated_at = now();

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial method for the Instagram account compromise/suspensions is not public.',
	confidence_level = 'unknown',
	source_id = '_pVmJzgTqSFFuQFkgtxvv',
	updated_at = now()
WHERE incident_id = 'zyDNUoQJEOExpIjuG2rSY' AND is_primary = true;

INSERT INTO incident_classifications (
	id,
	incident_id,
	taxonomy,
	taxonomy_version,
	category,
	subcategory,
	is_primary,
	confidence_level,
	rationale,
	source_id
) VALUES (
	'audit-class-zyd-noticia-dns-blocking-20260706',
	'zyDNUoQJEOExpIjuG2rSY',
	'ENISA_RSIT',
	NULL,
	'availability',
	'dns_blocking_or_selective_website_blocking',
	false,
	'high',
	'IPYS documented DNS blocking of Noticia y Punto by Cantv, Digitel and Movistar using OONI methodology.',
	'yBtkswIQ__YONf8FByYS0'
)
ON CONFLICT (id) DO UPDATE SET
	category = EXCLUDED.category,
	subcategory = EXCLUDED.subcategory,
	is_primary = EXCLUDED.is_primary,
	confidence_level = EXCLUDED.confidence_level,
	rationale = EXCLUDED.rationale,
	source_id = EXCLUDED.source_id,
	updated_at = now();

INSERT INTO incident_vectors (
	id,
	incident_id,
	vector,
	vector_detail,
	is_primary,
	confidence_level,
	source_id
) VALUES (
	'audit-vector-zyd-noticia-dns-blocking-20260706',
	'zyDNUoQJEOExpIjuG2rSY',
	'web',
	'DNS blocking of the Noticia y Punto website by Venezuelan internet providers, verified via OONI/IPYS reporting.',
	false,
	'high',
	'yBtkswIQ__YONf8FByYS0'
)
ON CONFLICT (id) DO UPDATE SET
	vector = EXCLUDED.vector,
	vector_detail = EXCLUDED.vector_detail,
	is_primary = EXCLUDED.is_primary,
	confidence_level = EXCLUDED.confidence_level,
	source_id = EXCLUDED.source_id,
	updated_at = now();

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented media account takeover/suspensions and a related DNS blocking of Noticia y Punto; no data exfiltration reported.',
	updated_at = now()
WHERE incident_id = 'zyDNUoQJEOExpIjuG2rSY';

-- IVSS Twitter account takeover: initial access unknown; impact is account
-- integrity and user exposure to a scam, not a confirmed institutional breach.
UPDATE incident_evidence_sources
SET
	supported_claims = CASE id
		WHEN 'Gh1AjpU7j0Bt6EYIspSsM' THEN '["IVSS Twitter account was hacked on July 5, 2022", "Fake GlobinTowm/GoblinTown NFT links were posted", "IVSS warned users not to click links", "Account had approximately 284000 followers"]'::jsonb
		WHEN 'AxILj1eGXkJjX9EQ6POFg' THEN '["IVSS stated @ivssoficial was hacked", "The links sought to steal account information, access keys and Twitter identity", "IVSS moved users to @Somosivss"]'::jsonb
		WHEN 'zaOQYa3HGc8VbdLtkSlED' THEN '["IVSS Twitter account hacked to promote fake NFT collection", "The scam copied the real Goblin.Town collection", "The account had about 283000 followers"]'::jsonb
		ELSE supported_claims
	END,
	relevance_explanation = CASE id
		WHEN 'Gh1AjpU7j0Bt6EYIspSsM' THEN 'Primary media report documenting the IVSS account takeover and fake NFT scam.'
		WHEN 'AxILj1eGXkJjX9EQ6POFg' THEN 'Corroborates IVSS warning and migration to a new account.'
		WHEN 'zaOQYa3HGc8VbdLtkSlED' THEN 'Corroborates the timeline, follower count and fake NFT scam mechanics.'
		ELSE relevance_explanation
	END,
	updated_at = now()
WHERE id IN ('Gh1AjpU7j0Bt6EYIspSsM', 'AxILj1eGXkJjX9EQ6POFg', 'zaOQYa3HGc8VbdLtkSlED');

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access method for the Twitter account takeover is not public; post-compromise activity used fake NFT scam links.',
	confidence_level = 'unknown',
	source_id = 'Gh1AjpU7j0Bt6EYIspSsM',
	updated_at = now()
WHERE incident_id = 'iikS7zH4GPKkaboDeIr3i' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = NULL,
	service_availability_impacted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["twitter_account", "social_media_presence"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'The official IVSS Twitter account was taken over and used to promote fake NFT links. Public reporting documents risk to followers and IVSS warnings, but not confirmed institutional data exfiltration or monetary losses.',
	updated_at = now()
WHERE incident_id = 'iikS7zH4GPKkaboDeIr3i';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Confirmed official-account takeover and scam exposure to followers, without confirmed institutional data breach or service disruption.',
	updated_at = now()
WHERE incident_id = 'iikS7zH4GPKkaboDeIr3i';

-- Unknown actors should not be represented as aliases.
UPDATE attackers
SET actor_form = 'unknown', updated_at = now()
WHERE id = '_IFDca8PxHjCsqQLMGiKw';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	claim_source_id = CASE incident_id
		WHEN 'qpev-false-copyright-restriction-2023-03-04' THEN 'audit-src-qpev-false-copyright-restriction-2023-03-04-1'
		WHEN 'roberto-deniz-false-copyright-impersonation-2023-03-02' THEN 'audit-src-roberto-deniz-false-copyright-impersonation-2023-03-02-1'
		WHEN 'iikS7zH4GPKkaboDeIr3i' THEN 'Gh1AjpU7j0Bt6EYIspSsM'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'qpev-false-copyright-restriction-2023-03-04',
	'roberto-deniz-false-copyright-impersonation-2023-03-02',
	'iikS7zH4GPKkaboDeIr3i'
);

COMMIT;
