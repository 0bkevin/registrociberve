-- STAGED ONLY: Root-reconciled row 184 correction; not executed against production.
-- Verdict: retain a target-specific Cyber Hunters availability claim; DDoS and actual impact remain unverified.
-- Both stored sources, the exact/nested X content and a Polish government diplomatic directory were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
	THEN RAISE EXCEPTION 'Staged row 184 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='Qnj6u3vQ3OjZQuMJ_pcsd'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
		OR (record_id LIKE 'Qnj6u3vQ3OjZQuMJ_pcsd:%' AND record_type<>'incident_victim'))<>20
	THEN RAISE EXCEPTION 'Staged row 184 expected 20 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='Qnj6u3vQ3OjZQuMJ_pcsd'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')
	OR (record_id LIKE 'Qnj6u3vQ3OjZQuMJ_pcsd:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='Cyber Hunters afirmó haber desactivado venez.pl, portal de la Embajada de Venezuela en Polonia',
	description='El 10 de agosto de 2024 por la noche en Venezuela, @White_Hunters/Cyber Hunters publicó que «el portal venez.pl ha sido desactivado por nuestras fuerzas». La tarjeta exacta y su única captura de error fueron visibles; la captura muestra «Could not process this request», pero no permite verificar por sí sola el dominio, la duración o la causa. Un directorio diplomático oficial de Polonia vigente el 24 de julio identifica www.venez.pl como sitio de la Embajada de la República Bolivariana de Venezuela. El Estímulo documentó la campaña general, pero no nombró la embajada. Se conserva el reclamo específico con confianza baja; no se confirmó DDoS, intrusión, impacto o autoría más allá de la autoatribución.',
	updated_at=transaction_timestamp()
WHERE id='Qnj6u3vQ3OjZQuMJ_pcsd';

UPDATE incident_evidence_sources SET
	title='@White_Hunters afirmó haber desactivado venez.pl; captura muestra un error sin prueba técnica',
	publisher_name='Cyber Hunters / @White_Hunters', published_at=DATE '2024-08-10',
	published_at_raw='Datetime 2024-08-11T00:33:25Z; visible 8:33 PM 10 Aug 2024 VET',
	accessed_at=transaction_timestamp(), accessed_at_raw='Post oficial exacto renderizado en T3; cuenta verificada, texto, fecha, captura y post citado inspeccionados',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["@White_Hunters publicó que el portal venez.pl había sido desactivado por sus fuerzas", "la publicación usa #CyberHuntersOp y #Anonymous", "la captura visible muestra Error / Could not process this request", "el post no menciona DDoS ni aporta telemetría, duración o prueba independiente"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official embed 1822431089232675108 visibly rendered in T3"},{"identity":"Cyber Hunters / verified @White_Hunters; 2024-08-11T00:33:25Z"},{"media":"single visible browser-error capture inspected; address bar/domain is truncated and controlled by claimant"},{"quoted_post":"1822385632368590887 by @eduardomenoni is broad political campaign context and does not name venez.pl or the embassy"},{"browser":"actual rendered card used; HTTP status alone was not accepted"}]$j$::jsonb,
	uncertainty_explanation='La captura es controlada por el reclamante, no identifica con claridad el host y no tiene medición, cadena de custodia o corroboración. El texto prueba una reivindicación, no que el sitio estuviera caído por acción del grupo.',
	relevance_explanation='Fuente primaria para el reclamo específico y su fecha; no para confirmar método, impacto o causalidad.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='ij8JYQ-yeOkU7to1OjAZS';

UPDATE incident_evidence_sources SET display_order=3,
	title='El Estímulo documentó la campaña general sin mencionar venez.pl ni la embajada en Polonia', publisher_name='El Estímulo',
	published_at=DATE '2024-08-02', published_at_raw='Metadata 2024-08-02T05:29:18-04:00; modified 05:37:45-04:00',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página completa y extracción Firecrawl autenticada existente de 8698 caracteres inspeccionadas; cero menciones venez.pl/Polonia/embajada',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo documenta reclamos generales de Anonymous y Cyber Hunters contra 325 sitios", "no nombra venez.pl, Polonia ni la Embajada de Venezuela en Polonia"]$j$::jsonb,
	traceability=$j$[{"inspection":"full exact article and complete prior authenticated extraction inspected"},{"identity":"El Estímulo; 2024-08-02T05:29:18-04:00"},{"target_limit":"no venez.pl, Poland/Polonia or embassy occurrence"},{"quality":"secondary campaign context only"}]$j$::jsonb,
	uncertainty_explanation='La cobertura general es anterior al post y no corrobora el objetivo específico.',
	relevance_explanation='Conservar únicamente como contexto de campaña; no contar como confirmación del supuesto evento.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='TVrjbIOdGHFXMMfx12Nl6';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language)
VALUES
('audit-row184-govpl-directory-20240724','Qnj6u3vQ3OjZQuMJ_pcsd',2,
'https://www.gov.pl/attachment/e07b3ee7-0f96-48ce-afa8-165089b4a68c',
'Directorio diplomático oficial de Polonia identifica www.venez.pl como sitio de la Embajada de Venezuela','Ministerio de Asuntos Exteriores de Polonia / gov.pl',DATE '2024-07-24',
'Directory state date: 24 Jul 2024',transaction_timestamp(),
'Documento oficial exacto y extracción Firecrawl autenticada completa inspeccionados; status 200, cache miss, 225099 caracteres; líneas de Venezuela muestran www.venez.pl y embajada@venez.pl',
'public_record','context','high','International',
$j$["el directorio oficial vigente antes del reclamo identifica www.venez.pl como sitio web de la Embajada de la República Bolivariana de Venezuela en Polonia", "la fuente prueba la relación dominio-víctima, no una interrupción o ataque"]$j$::jsonb,
$j$[{"inspection":"exact gov.pl diplomatic directory and complete 225099-character authenticated Firecrawl extraction inspected"},{"identity":"official Polish government domain; directory state 24 July 2024"},{"target":"Venezuela entry lists embajada@venez.pl and Web site: www.venez.pl"},{"firecrawl":"authenticated v2 scrape with newly supplied key; status 200; cache miss"},{"limitation":"identity/context only; no incident statement"}]$j$::jsonb,
'El directorio confirma la titularidad funcional del dominio, pero no observa su disponibilidad el 10 de agosto.',
'Fuente autoritativa para validar la entidad afectada y la relevancia del dominio.',
transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-10', attacker_claimed_at=DATE '2024-08-10',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-10',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-10', event_date_raw='2024-08-11T00:33:25Z; visible 8:33 PM 10 Aug 2024 VET',
	event_type='claim',
	description='Cyber Hunters/@White_Hunters afirmó haber desactivado venez.pl. La publicación incluye una captura de error controlada por el actor, sin método, duración, medición o confirmación independiente.',
	updated_at=transaction_timestamp()
WHERE id='rUAr9MIyPmaRzp_wzOF92';

UPDATE incident_attackers SET
	attacker_id='pcUsH_IKGdLyiovuK9clD', name='Cyber Hunters', aliases=$j$["@White_Hunters","ASTRA","#CyberHuntersOp"]$j$::jsonb,
	incident_role='claimed_actor', observed_summary='La cuenta verificada @White_Hunters publicó en primera persona que sus fuerzas desactivaron venez.pl. La identidad de grupo, ejecución y causalidad no fueron verificadas fuera de su propia publicación.',
	attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='ij8JYQ-yeOkU7to1OjAZS', updated_at=transaction_timestamp()
WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='unverified_target_specific_availability_claim', is_primary=true, confidence_level='low',
	rationale='Existe una reivindicación específica y una captura de error, pero no una observación independiente suficiente para confirmar interrupción, DDoS u otro ciberincidente.',
	source_id='ij8JYQ-yeOkU7to1OjAZS', updated_at=transaction_timestamp()
WHERE id='fe9cfa1e-9113-4d6a-9dfe-1022a2b22ffe';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='El post afirma haber desactivado el portal, pero no menciona DDoS ni aporta tráfico, vulnerabilidad, acceso, herramienta, registro o mitigación.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='6bccd7ab-fae7-4162-9c17-aaf73692cbd8';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["portal público venez.pl mencionado en el reclamo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La publicación afirma que el portal fue desactivado y muestra una captura de error, pero no hay medición independiente, duración, recuperación, funciones consulares afectadas, acceso, datos, personas o costo confirmados.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='Sólo se verificó la existencia de una reivindicación específica; no se documentó impacto real.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/White_Hunters/status/1822431089232675108',
	missing_evidence_items=$j$["declaración de la embajada o del MPPRE", "medición independiente contemporánea de venez.pl", "método, duración y recuperación", "evidencia de DDoS, acceso o modificación", "impacto en funciones consulares o sistemas internos", "corroboración de la identidad y causalidad del actor"]$j$::jsonb,
	conflicting_evidence_items=$j$["El Estímulo no menciona la embajada ni venez.pl", "la captura controlada por el actor muestra un error genérico y no prueba por sí sola el host, la causa o la duración", "el post citado de @eduardomenoni es contexto político general y no nombra el objetivo"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente cada fuente.", "El embed oficial exacto renderizó la cuenta verificada, texto, fecha, captura y post citado. El texto nombra venez.pl y dice desactivado por nuestras fuerzas, pero no dice DDoS.", "La extracción completa existente de El Estímulo no contiene venez.pl, Polonia o la embajada.", "El directorio diplomático oficial polaco fue extraído con la nueva clave Firecrawl: status 200, cache miss, 225099 caracteres; confirma que www.venez.pl era el sitio de la embajada el 24 de julio de 2024.", "No existe otra fila para esta embajada/dominio; las demás embajadas y consulados son objetivos distintos.", "Candidato de eliminación bajo una política de incidentes verificados: sí; se conserva como reclamo específico pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_target_specific_cyber_hunters_claim; deletion_candidate_if_verified_incidents_only; DDoS and impact unconfirmed',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd' AND attacker_id='pcUsH_IKGdLyiovuK9clD')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd' AND attacker_id='Y6U2rKAq9xx95wyOVClM8')<>0
	THEN RAISE EXCEPTION 'Staged row 184 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='Qnj6u3vQ3OjZQuMJ_pcsd' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='Qnj6u3vQ3OjZQuMJ_pcsd') OR (record_id LIKE 'Qnj6u3vQ3OjZQuMJ_pcsd:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 184 expected zero changed translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.incident_id='Qnj6u3vQ3OjZQuMJ_pcsd' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 184 dangling classification source'; END IF;
END $$;

COMMIT;
