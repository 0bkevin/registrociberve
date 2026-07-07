BEGIN;

-- Batch ab audit, pass 001.
-- Applies reviewed findings from the incident-by-incident source audit.
-- This batch favors conservative public-evidence wording:
-- - actor/researcher claims remain claims unless an official/victim statement confirms the compromise;
-- - ransomware leak-site listings are classified as malicious_code/ransomware, but encryption/outage impact is not assumed;
-- - unsupported actor/date assertions are removed or lowered in confidence.

UPDATE incident_impacts
SET
	exposed_record_count = 11929,
	exposed_data_types = '["driver_names", "driver_photos", "contact_information", "geolocation_data", "vehicle_identifiers"]'::jsonb,
	impact_description = 'Actor y prensa local reportan una filtracion reclamada de 11.929 registros de conductores de Ridery; no se encontro confirmacion oficial de Ridery ni verificacion independiente de autenticidad.',
	updated_at = now()
WHERE incident_id = 'xI-WLDZtAkOK6KaI8NQG7';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public actor-claim and local reporting support a claimed exposure of driver records. No official confirmation or independent data validation was found.',
	updated_at = now()
WHERE incident_id = 'xI-WLDZtAkOK6KaI8NQG7';

UPDATE incident_impacts
SET
	exposed_record_count = 1100000,
	exposed_data_types = '["personal_identifiable_information", "customer_records", "contact_information"]'::jsonb,
	impact_description = 'Post en foro y reportes publicos atribuyen a BigBrother la venta reclamada de 1.100.000 filas PII de familybox.store; no se encontro confirmacion oficial o independiente.',
	updated_at = now()
WHERE incident_id = 'kqvO4WH3hsXzWVg3Pf32L';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The public evidence supports a large claimed PII sale affecting FamilyBox.Store users, but remains actor-claim/report based.',
	updated_at = now()
WHERE incident_id = 'kqvO4WH3hsXzWVg3Pf32L';

UPDATE incident_attackers ia
SET
	claim_source_id = s.id,
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'low',
	updated_at = now()
FROM incident_evidence_sources s
WHERE ia.incident_id = '46IsQOWu3K4CIxB9dTSwC'
	AND s.incident_id = ia.incident_id
	AND s.url = 'https://x.com/VECERTRadar/status/2053809620410335454';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Only low-accessibility public reporting/snippets support a claimed 360NET dump. No official confirmation, technical validation, or data-type detail was found.',
	updated_at = now()
WHERE incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_attackers ia
SET
	claim_source_id = s.id,
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	updated_at = now()
FROM incident_evidence_sources s
WHERE ia.incident_id = 'y3gqgb0mfajM5DddGQAF4'
	AND s.incident_id = ia.incident_id
	AND s.url = 'https://darkforums.ru/Thread-DATABASE-Full-SAIME-DB-35-2M-SAREN-Birth-Certificates-13-4M-Carnet-Fronterizo-92K';

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Reclamo de explotacion IDOR contra backend/MongoDB de Movilnet.',
	confidence_level = 'medium',
	source_id = 'fRseAcET7Eon-IelmKGt6',
	updated_at = now()
WHERE incident_id = 'MI2toi6FSKEMLPkCb8NE7'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exposed_record_count = 200000,
	exposed_data_types = '["phone_numbers", "national_id_numbers", "addresses", "billing_records", "personal_information"]'::jsonb,
	impact_description = 'Actor y prensa reportan una filtracion reclamada de mas de 200.000 usuarios de Movilnet via IDOR; no se encontro confirmacion oficial.',
	updated_at = now()
WHERE incident_id = 'MI2toi6FSKEMLPkCb8NE7';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The claim and public reporting describe more than 200,000 telecom user records with identifiers, addresses and billing-related data. No official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'MI2toi6FSKEMLPkCb8NE7';

UPDATE incident_attackers ia
SET
	claim_source_id = s.id,
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'low',
	observed_summary = 'Reporte publico en X atribuye a cantpwn, en colaboracion con GordonFreeman, una filtracion reclamada del IPSFA; fuente primaria no localizada.',
	updated_at = now()
FROM incident_evidence_sources s
WHERE ia.incident_id = 'Yb_FnBUQT8m13YftC7m1L'
	AND s.incident_id = ia.incident_id
	AND s.url = 'https://x.com/Arr3ch0/status/2047938766468206926';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and Breachsense list Meditron under the Payload ransomware actor; public evidence supports a ransomware/leak-site claim rather than a confirmed operational outage.',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz'
	AND is_primary = true;

UPDATE incident_impacts
SET
	integrity_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	data_impacted = true,
	systems_impacted = true,
	impact_description = 'Payload lista a Meditron como victima y Breachsense reporta un leak de 102 GB; no se encontro confirmacion publica de cifrado, interrupcion operativa o autenticidad del contenido.',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public ransomware trackers support a Payload leak-site listing for Meditron and a claimed 102 GB leak, but no public source confirms encryption, outage, or authentic leaked contents.',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz';

UPDATE incident_attackers
SET
	claim_source_id = 'gf_xFh4Jp-PasBGZ5FRf-',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exposed_record_count = 10000,
	exposed_data_types = '["employee_records", "national_id_numbers", "tax_ids", "usernames", "emails", "phone_numbers", "password_reset_metadata"]'::jsonb,
	impact_description = 'Medios reportan un reclamo de GordonFreeman sobre unos 10.000 registros de empleados de PDVSA; no se encontro confirmacion oficial.',
	updated_at = now()
WHERE incident_id = '5A9TrA9Q92xro0IHpIgrH';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public media reports describe a claim involving around 10,000 PDVSA employee records and account/security-reset metadata. No official confirmation was found.',
	updated_at = now()
WHERE incident_id = '5A9TrA9Q92xro0IHpIgrH';

UPDATE incident_attackers
SET
	claim_source_id = 'CW24xoUHtuSyifrdevi79',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = '5A9TrA9Q92xro0IHpIgrH';

UPDATE attackers
SET
	actor_form = 'unknown',
	updated_at = now()
WHERE id = 'UFclUDqtixWulbmulGaQ-';

UPDATE incident_attackers
SET
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'U6WPMk6VEh1tRm8iDLgiE';

DELETE FROM incident_evidence_sources
WHERE id = 'Rrlzg3VoFyc8p5Sb6HmIT';

UPDATE incident_attackers ia
SET
	claim_source_id = s.id,
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
FROM incident_evidence_sources s
WHERE ia.incident_id = 'fHn-CfDb6wWFj3ftxdkNJ'
	AND s.incident_id = ia.incident_id
	AND s.url = 'https://x.com/DarkWebInformer/status/2046368282026897463';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2026-04-17',
	publicly_reported_at = '2026-04-17',
	primary_timeline_date = '2026-04-17',
	updated_at = now()
WHERE incident_id = 'W-il9FSVwlPWd8kJoAUUm';

UPDATE incident_evidence_sources
SET
	source_category = 'social_media',
	evidence_purpose = 'context',
	confidence_level = 'low',
	uncertainty_explanation = 'El post de X no fue recuperable completamente durante la auditoria y su fecha no sostiene por si sola la fecha primaria del incidente.',
	updated_at = now()
WHERE id = 'ZqWrougcEtY3TBujL1DIw';

UPDATE incident_evidence_sources
SET
	source_category = 'threat_actor_claim',
	evidence_purpose = 'primary',
	confidence_level = 'high',
	updated_at = now()
WHERE id = 'S0VDVOUFHmOmG-ik1T7Cz';

UPDATE incident_attackers ia
SET
	claim_source_id = s.id,
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	updated_at = now()
FROM incident_evidence_sources s
WHERE ia.incident_id = 'W-il9FSVwlPWd8kJoAUUm'
	AND s.incident_id = ia.incident_id
	AND s.url = 'https://darkforums.ru/Thread-credix-net-Fibextelecom-credit-service-Data-leak-44548-rows-Venezuela';

UPDATE incident_impacts
SET
	exposed_record_count = 44548,
	exposed_data_types = '["customer_records", "identity_documents", "contact_information", "credit_service_records"]'::jsonb,
	impact_description = 'DarkForums atribuye a BaphyHack un reclamo de filtracion de 44.548 filas asociadas a Credix/Fibextelecom credit service; no se encontro confirmacion oficial.',
	updated_at = now()
WHERE incident_id = 'W-il9FSVwlPWd8kJoAUUm';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'The primary public actor-claim source supports a 44,548-row Credix/Fibextelecom credit-service data leak claim, without official confirmation.',
	updated_at = now()
WHERE incident_id = 'W-il9FSVwlPWd8kJoAUUm';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exposed_data_types = '["customer_records", "employee_records", "admin_records", "account_data"]'::jsonb,
	impact_description = 'BaphyHack publico un reclamo de filtracion de base de datos completa de smartbuy.online; no se encontro confirmacion oficial o independiente.',
	updated_at = now()
WHERE incident_id = 'L5V1o_pVhQ9HJAgiZQbJp';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'The primary source supports a claimed complete SmartBuy database leak, but no official confirmation or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'L5V1o_pVhQ9HJAgiZQbJp';

UPDATE incident_impacts
SET
	exposed_record_count = 13800000,
	exposed_data_types = '["tax_ids", "national_id_numbers", "names", "emails", "phone_numbers", "fiscal_addresses", "company_registration_data", "legal_representatives"]'::jsonb,
	impact_description = 'GordonFreeman reclama una filtracion de 13,8 millones de registros asociados al SENIAT, incluyendo identificadores fiscales, cedulas, datos de contacto, direcciones fiscales y datos de empresas o representantes legales. No se encontro confirmacion oficial.',
	updated_at = now()
WHERE incident_id = 'IrP50tiPyqlt8YMmHyZoh';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public actor-claim and media reporting support a claimed SENIAT dataset involving 13.8M tax and identity-related records. The scale and tax-authority context justify high severity, while authenticity remains unconfirmed.',
	updated_at = now()
WHERE incident_id = 'IrP50tiPyqlt8YMmHyZoh';

UPDATE incidents
SET
	title = 'Venta reclamada de 349.031 registros de clientes de IVOO Electronics (agosto de 2025)',
	description = 'Fuentes publicas de monitoreo de brechas reportan que el 21 de agosto de 2025 se ofrecieron en venta 349.031 registros de clientes atribuidos a IVOO Electronics. Las fuentes revisadas no sostienen la atribucion previa a anonmoose ni un incidente separado de abril de 2026; el registro se conserva como reclamo de venta de base de datos no confirmado oficialmente.',
	incident_status = 'suspected',
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = '7kusJF8Bj2OB79vQzvp0C';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2025-08-21',
	publicly_reported_at = '2025-08-21',
	primary_timeline_date = '2025-08-21',
	updated_at = now()
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'Reframed after audit: public sources support a claimed sale of IVOO customer records in August 2025, but not the previous April 2026 anonmoose attribution.',
	updated_at = now()
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	service_disrupted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = false,
	money_impacted = false,
	service_availability_impacted = false,
	exposed_record_count = 349031,
	exposed_data_types = '["customer_records", "personal_identifiable_information", "contact_information"]'::jsonb,
	impact_description = 'Brinztech y Privalogy reportan una venta reclamada de 349.031 registros de clientes de IVOO Electronics en agosto de 2025. No se encontro confirmacion oficial ni soporte para la atribucion previa a anonmoose.',
	updated_at = now()
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public breach-monitoring sources support a claimed sale of 349,031 IVOO customer records. No official confirmation or actor-primary source was found.',
	updated_at = now()
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'primary',
	confidence_level = 'medium',
	supported_claims = '["victim_name", "claimed_customer_record_count", "claimed_sale", "2025-08-21_context", "unconfirmed_authenticity"]'::jsonb,
	uncertainty_explanation = 'La fuente apoya el reclamo de venta de registros de IVOO, pero no confirma autenticidad, explotacion ni atribucion a anonmoose.',
	relevance_explanation = 'Fuente principal para reformular este registro como reclamo de venta de registros de IVOO en agosto de 2025.',
	updated_at = now()
WHERE id = 'EPi-vZOyNrl1tbk3VT2Ap';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["victim_name", "claimed_customer_record_count", "2025_context"]'::jsonb,
	uncertainty_explanation = 'Corrobora el contexto publico del caso IVOO, pero no es una confirmacion oficial de la victima.',
	updated_at = now()
WHERE id = '-tn07MmEjcD7UtnfbFZp0';

DELETE FROM incident_attackers
WHERE incident_id = '7kusJF8Bj2OB79vQzvp0C'
	AND attacker_id = 'UxwO4s-Q2WWejmSxwP4D9';

UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'unauthorised_access_to_information_systems',
	confidence_level = 'low',
	rationale = 'The primary claim describes access to SEN/CORPOELEC systems, including SCADA/OT references, rather than a confirmed public data leak.',
	updated_at = now()
WHERE incident_id = '4nlch1dTjv2LHI_Pb_srO'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	affected_system_types = '["electric_grid_control_systems", "scada_or_ot_systems"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'GordonFreeman reclama acceso a sistemas SEN/CORPOELEC, incluyendo componentes SCADA/OT; no se encontro confirmacion oficial ni evidencia independiente de control real, exfiltracion o interrupcion.',
	updated_at = now()
WHERE incident_id = '4nlch1dTjv2LHI_Pb_srO';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'A claimed access path to electric-grid/SCADA-related systems would be high severity if authentic, but public evidence remains actor-claim based and unconfirmed.',
	updated_at = now()
WHERE incident_id = '4nlch1dTjv2LHI_Pb_srO';

UPDATE incident_impacts
SET
	exposed_record_count = 7600000,
	exposed_data_types = '["customer_records", "shipping_history", "logistics_records", "contact_information"]'::jsonb,
	impact_description = 'malconguerra2 reclama una filtracion de mas de 7,6 millones de registros de MRW Venezuela; no se encontro confirmacion oficial.',
	updated_at = now()
WHERE incident_id = 'VXbVQQ0ZLMSuH-O4VfyAl';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The primary actor-claim source supports a claimed 7.6M-record MRW Venezuela leak involving logistics/customer data. No official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'VXbVQQ0ZLMSuH-O4VfyAl';

UPDATE attackers
SET
	actor_type = 'unknown',
	motivation = 'unknown',
	updated_at = now()
WHERE id = 'ezEMQqr4H6OKpploHQqxi';

UPDATE incident_attackers
SET
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'navzYsYJHxV_TTY4S-w4H';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and DeXpose support a LockBit 5.0 leak-site/ransomware claim against FONDONORMA; public sources do not confirm encryption or operational disruption.',
	updated_at = now()
WHERE incident_id = 'RtWkIdDOBivtUrZ-bt8g9'
	AND is_primary = true;

UPDATE incident_impacts
SET
	integrity_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	data_impacted = true,
	systems_impacted = true,
	impact_description = 'LockBit 5.0 lista a FONDONORMA como victima y amenaza filtracion; no se encontro confirmacion publica de cifrado, interrupcion o autenticidad de datos.',
	updated_at = now()
WHERE incident_id = 'RtWkIdDOBivtUrZ-bt8g9';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public ransomware tracking and media sources support a LockBit 5.0 claim against FONDONORMA, but not confirmed encryption, outage, or validated leaked data.',
	updated_at = now()
WHERE incident_id = 'RtWkIdDOBivtUrZ-bt8g9';

UPDATE incident_attackers
SET
	claim_source_id = 'n6p6WRCE5hnEZPJagKVcF',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'RtWkIdDOBivtUrZ-bt8g9';

UPDATE victims
SET
	domain = 'bnc.com.ve',
	website_url = 'https://www.bnc.com.ve',
	updated_at = now()
WHERE id = 'tEzRI--bEUdX9QTyWYwDF';

UPDATE incident_victims
SET
	domain = 'bnc.com.ve',
	website_url = 'https://www.bnc.com.ve',
	updated_at = now()
WHERE victim_id = 'tEzRI--bEUdX9QTyWYwDF';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public ransomware reporting supports a Qilin leak-site claim against BNC. No source reviewed confirms encryption or operational disruption.',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s'
	AND is_primary = true;

UPDATE incident_impacts
SET
	integrity_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	exfiltration_claimed = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["names", "passport_numbers", "emails", "bank_account_numbers", "dates_of_birth", "identity_card_numbers"]'::jsonb,
	impact_description = 'Fuentes publicas reportan reclamo de Qilin contra BNC y muestras alegadas con datos personales y bancarios; no hay confirmacion oficial de exfiltracion, cifrado o interrupcion material.',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Qilin ransomware reporting against a bank and alleged samples with sensitive personal/banking data justify high severity as a claim. Public evidence does not confirm encryption, outage, or official acknowledgement.',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s';

UPDATE incident_attackers
SET
	claim_source_id = '8c5EGsKF2ljGgDuL6ZKyP',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s';

UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'unauthorised_access_to_information_systems',
	confidence_level = 'medium',
	rationale = 'Fibex publicly acknowledged unauthorized access to third-party customer-management/monitoring software. This is better classified as unauthorized system access than as a confirmed data leak.',
	updated_at = now()
WHERE incident_id = '6T_CEZzPTyxVobEqPg5kS'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Acceso no autorizado a plataforma web SmartOLT de tercero, segun version publica de Fibex; no se confirmo explotacion del core de red.',
	confidence_level = 'high',
	source_id = 'VbUFRQ6GLvFhLUD3bR5jS',
	updated_at = now()
WHERE incident_id = '6T_CEZzPTyxVobEqPg5kS'
	AND is_primary = true;

UPDATE incident_impacts
SET
	systems_impacted = true,
	service_disrupted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	affected_system_types = '["third_party_smartolt_platform", "customer_management_panel", "gpon_olt_management"]'::jsonb,
	exposed_data_types = '["customer_names", "service_details", "addresses", "usernames"]'::jsonb,
	impact_description = 'Fibex reconocio acceso no autorizado a software de gestion/monitoreo de clientes de tercero, con datos visibles de clientes, pero nego control administrativo para apagar servicios o afectacion del core de red.',
	updated_at = now()
WHERE incident_id = '6T_CEZzPTyxVobEqPg5kS';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Fibex confirmed unauthorized access to a third-party management/monitoring platform with customer data visibility, while denying service-control or core-network compromise. The telecom/customer-data context justifies high severity with high confidence for unauthorized access.',
	updated_at = now()
WHERE incident_id = '6T_CEZzPTyxVobEqPg5kS';

UPDATE incident_attackers
SET
	claim_source_id = 'If7_2wM8glPSuN7AXtW1N',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = '6T_CEZzPTyxVobEqPg5kS';

WITH touched_incidents(id) AS (
	VALUES
		('xI-WLDZtAkOK6KaI8NQG7'),
		('kqvO4WH3hsXzWVg3Pf32L'),
		('46IsQOWu3K4CIxB9dTSwC'),
		('y3gqgb0mfajM5DddGQAF4'),
		('MI2toi6FSKEMLPkCb8NE7'),
		('Yb_FnBUQT8m13YftC7m1L'),
		('0c_9p24sq6-JtiM-Rxjqz'),
		('5A9TrA9Q92xro0IHpIgrH'),
		('U6WPMk6VEh1tRm8iDLgiE'),
		('fHn-CfDb6wWFj3ftxdkNJ'),
		('W-il9FSVwlPWd8kJoAUUm'),
		('L5V1o_pVhQ9HJAgiZQbJp'),
		('IrP50tiPyqlt8YMmHyZoh'),
		('7kusJF8Bj2OB79vQzvp0C'),
		('4nlch1dTjv2LHI_Pb_srO'),
		('VXbVQQ0ZLMSuH-O4VfyAl'),
		('navzYsYJHxV_TTY4S-w4H'),
		('RtWkIdDOBivtUrZ-bt8g9'),
		('ZIJpwH6ybmc9xcCj7aE3s'),
		('6T_CEZzPTyxVobEqPg5kS')
),
explicit_translation_ids(record_type, record_id) AS (
	VALUES
		('attacker', 'UFclUDqtixWulbmulGaQ-'),
		('attacker', 'ezEMQqr4H6OKpploHQqxi'),
		('attacker', 'UxwO4s-Q2WWejmSxwP4D9'),
		('victim', 'tEzRI--bEUdX9QTyWYwDF'),
		('incident_attacker', '7kusJF8Bj2OB79vQzvp0C:UxwO4s-Q2WWejmSxwP4D9'),
		('incident_evidence_source', 'Rrlzg3VoFyc8p5Sb6HmIT')
)
DELETE FROM record_translations rt
WHERE (rt.record_type = 'incident' AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type IN ('incident_impact', 'incident_severity_assessment', 'incident_verification') AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type = 'incident_classification' AND rt.record_id IN (SELECT id FROM incident_classifications WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_vector' AND rt.record_id IN (SELECT id FROM incident_vectors WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_evidence_source' AND rt.record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_attacker' AND rt.record_id IN (SELECT incident_id || ':' || attacker_id FROM incident_attackers WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_victim' AND rt.record_id IN (SELECT incident_id || ':' || victim_id FROM incident_victims WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR EXISTS (
		SELECT 1
		FROM explicit_translation_ids eti
		WHERE eti.record_type = rt.record_type
			AND eti.record_id = rt.record_id
	);

DELETE FROM attackers a
WHERE a.id = 'UxwO4s-Q2WWejmSxwP4D9'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_attackers ia
		WHERE ia.attacker_id = a.id
	);

COMMIT;
