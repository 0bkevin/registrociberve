\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-cencoex-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-039 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-cencoex-2017-08-07') <> 4 THEN RAISE EXCEPTION 'batch-039 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-cencoex-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-039 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-cencoex-2017-08-07', '68d327a6-1731-4f69-a3eb-c50592e0860e', '27f98ede-fc3d-4a5f-8acb-802b374c3774',
		'tbguardians-cencoex-2017-08-07-event-1', 'tbguardians-cencoex-2017-08-07-event-2', 'tbguardians-cencoex-2017-08-07-event-3',
		'tbguardians-cencoex-2017-08-07-source-1', 'tbguardians-cencoex-2017-08-07-source-2', 'tbguardians-cencoex-2017-08-07-source-3',
		'tbguardians-cencoex-2017-08-07-source-4', 'tbguardians-cencoex-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
	)) <> 64 THEN RAISE EXCEPTION 'batch-039 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo; raíz renderizó sus tres estados exactos incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incluye Cencoex entre al menos 25 páginas consideradas víctimas", "atribuye la campaña general a The Binary Guardians", "distingue entre páginas pirateadas, páginas que no cargaban y páginas recuperadas sin individualizar CENCOEX"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo con información de EFE", "Los estados exactos 894602070535307264, 894605236001787905 y 894585636493066240 fueron renderizados", "Ninguno de los tres estados nombra CENCOEX"]'::jsonb,
	uncertainty_explanation='Nombra Cencoex, pero no aporta captura, medición, método, duración o confirmación del organismo.',
	relevance_explanation='Corrobora inclusión en la campaña; no se usa para afirmar defacement, DNS o duración target-specific.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: raíz abrió el artículo completo en Chromium renderizado y verificó http://cencoex.gob.ve en la lista; el propietario documentó la limitación de acceso de su runtime',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://cencoex.gob.ve en la lista parcial de páginas atacadas", "afirma recuperación de la mayoría de páginas sin individualizar CENCOEX"]'::jsonb,
	traceability='["Fuente técnica/editorial secundaria contemporánea", "Lista target-specific sin captura ni artefacto de CENCOEX", "La página se recuperó mediante navegador renderizado aunque una solicitud HTTP simple activó ModSecurity"]'::jsonb,
	uncertainty_explanation='La lista apoya la vinculación del dominio con la campaña, pero no prueba el efecto, mecanismo o duración en CENCOEX.',
	relevance_explanation='Corrobora el dominio como objetivo reportado; la modalidad general no se traslada automáticamente a este portal.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title='“Hackean” webs de poderes públicos en Venezuela y llaman a protestar', publisher_name='EFE / El Economista',
	published_at=DATE '2017-08-07', published_at_raw='Fecha y hora visibles: 7 de agosto de 2017, 13:56 HS; zona horaria no especificada', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incluye Cencoex entre despachos estratégicos que corrieron la misma suerte", "EFE constató que la mayoría del conjunto fue pirateado o no cargaba", "atribuye públicamente la campaña a The Binary Guardians"]'::jsonb,
	traceability='["Cable contemporáneo de EFE republicado por El Economista", "UOL y Exame preservan republicaciones del mismo cable y no son corroboración independiente", "La constatación de EFE es colectiva y no asigna una modalidad a CENCOEX"]'::jsonb,
	uncertainty_explanation='Sustenta inclusión y afectación reportada, pero no determina qué observó EFE en CENCOEX ni el mecanismo.',
	relevance_explanation='Fuente fuerte para el reporte target-specific, con límites sobre el efecto concreto.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title='Un ciberataque en protesta contra el gobierno de Maduro afecta al menos a 40 instituciones de Venezuela',
	publisher_name='BBC Mundo / Hoy Los Angeles (Los Angeles Times)', published_at=DATE '2017-08-08',
	published_at_raw='Fecha y hora visibles: 8 de agosto de 2017, 6:46 AM PT', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["nombra Cencoex entre sitios atacados el 7 de agosto", "BBC Mundo dice haber comprobado que Cencoex permanecía fuera de línea mientras otros portales ya funcionaban", "no identifica defacement, DNS, causa o duración"]'::jsonb,
	traceability='["Texto de BBC Mundo republicado íntegramente por Hoy Los Angeles/Los Angeles Times", "Semana y Teletica preservan la misma redacción y no son fuentes independientes", "Observación periodística target-specific, no telemetría ni diagnóstico"]'::jsonb,
	uncertainty_explanation='Prueba un reporte directo de indisponibilidad del portal, pero no la causa, duración, alteración de contenido o acceso interno.',
	relevance_explanation='Fuente target-specific más fuerte para disponibilidad de CENCOEX durante la campaña.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-source-4';

UPDATE incidents
SET title='BBC Mundo comprobó que el portal de CENCOEX seguía fuera de línea durante la campaña atribuida a The Binary Guardians el 7 de agosto de 2017',
	description='El 7 de agosto de 2017, El Pitazo, EFE/El Economista e IT Projects incluyeron CENCOEX o cencoex.gob.ve entre los objetivos reportados de la campaña atribuida a The Binary Guardians. BBC Mundo informó que comprobó el estado de los portales y encontró CENCOEX todavía fuera de línea mientras otros ya funcionaban. Esto sostiene una indisponibilidad target-specific del portal público, pero no demuestra defacement, redirección DNS, método, duración ni causalidad técnica. No hay confirmación de CENCOEX ni evidencia de acceso a sistemas internos de control cambiario, exfiltración, datos afectados, personas o pérdidas.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07', ransom_deadline=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cencoex-2017-08-07';

UPDATE incident_classifications
SET category='availability', subcategory='website_outage_or_take_down', confidence_level='medium',
	rationale='BBC Mundo reportó que comprobó los portales y encontró CENCOEX fuera de línea. Las fuentes no demuestran defacement, DNS/redirección, causa técnica ni impacto en sistemas internos.',
	source_id='tbguardians-cencoex-2017-08-07-source-4', updated_at=transaction_timestamp()
WHERE id='68d327a6-1731-4f69-a3eb-c50592e0860e';

UPDATE incident_vectors
SET vector='unknown', vector_detail='La indisponibilidad observada no revela si hubo tráfico malicioso, DNS, acceso web, vulnerabilidad, mantenimiento u otra causa.',
	confidence_level='low', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='27f98ede-fc3d-4a5f-8acb-802b374c3774';

UPDATE incident_impacts
SET exfiltration_claimed=NULL, exfiltration_confirmed=NULL, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal web público cencoex.gob.ve"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='BBC Mundo reportó haber comprobado que el portal de CENCOEX seguía fuera de línea mientras otros sitios ya funcionaban. No se documentan duración, recuperación exacta, alteración de contenido, causa, sistemas internos de control cambiario, datos, personas o pérdidas.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cencoex-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='denial_non_critical', information_impact='unknown', recoverability='unknown', affected_scope='single_system',
	critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='Indisponibilidad observada del portal público de CENCOEX; no se probó impacto en funciones internas de control cambiario, datos o otros sistemas.', confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cencoex-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='BBC Mundo, comprobación descrita en artículo del 8 de agosto', event_type='disclosure',
	description='BBC Mundo informó que comprobó los portales y encontró CENCOEX todavía fuera de línea mientras otros sitios ya funcionaban; no estableció causa o duración.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='@TBGuardians: 2017-08-07 16:52:09 y 17:04:43 UTC', event_type='claim',
	description='The Binary Guardians difundió mensajes generales sobre la caída repetida de sitios ya hackeados y #ResistenciaEnLaRed. Los estados exactos visibles no nombran CENCOEX.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='El Pitazo, EFE e IT Projects, 7 de agosto; BBC Mundo, 8 de agosto', event_type='publication',
	description='Fuentes contemporáneas nombraron CENCOEX/cencoex.gob.ve en la campaña; BBC Mundo añadió una observación target-specific de indisponibilidad.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cencoex-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='medium', attribution_basis='actor_claim', claim_source_id='tbguardians-cencoex-2017-08-07-source-3',
	observed_summary='EFE, El Pitazo, BBC Mundo e IT Projects vincularon CENCOEX con la campaña atribuida a The Binary Guardians. Los estados exactos visibles del actor son generales y no nombran CENCOEX; no existe atribución técnica de la indisponibilidad observada.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cencoex-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808',
	missing_evidence_items='["captura o medición contemporánea preservada de cencoex.gob.ve", "declaración de CENCOEX", "método y causa técnica de la indisponibilidad", "duración y recuperación exactas", "evidencia de impacto en sistemas internos, datos o personas"]'::jsonb,
	conflicting_evidence_items='["El Pitazo y EFE mezclan páginas pirateadas, páginas que no cargaban y páginas recuperadas sin asignar una modalidad a CENCOEX", "IT Projects atribuye defacement a la campaña general, mientras BBC Mundo solo individualiza indisponibilidad"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó individualmente las cuatro fuentes; la raíz abrió El Pitazo, EFE/El Economista y BBC/Hoy Los Angeles, y recuperó IT Projects completo en Chromium renderizado.", "La raíz renderizó los estados exactos 894602070535307264, 894605236001787905 y 894585636493066240. Los dos del actor son generales y el tercero es la declaración oficial de otra víctima; ninguno nombra CENCOEX.", "BBC Mundo aporta la evidencia target-specific más fuerte al decir que comprobó el portal todavía fuera de línea; no aporta diagnóstico ni duración.", "CENCOEX aparece en un solo incidente entre los 360. Las URLs compartidas con otros objetivos de la campaña no constituyen duplicados."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-045', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cencoex-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-cencoex-2017-08-07', '68d327a6-1731-4f69-a3eb-c50592e0860e', '27f98ede-fc3d-4a5f-8acb-802b374c3774',
	'tbguardians-cencoex-2017-08-07-event-1', 'tbguardians-cencoex-2017-08-07-event-2', 'tbguardians-cencoex-2017-08-07-event-3',
	'tbguardians-cencoex-2017-08-07-source-1', 'tbguardians-cencoex-2017-08-07-source-2', 'tbguardians-cencoex-2017-08-07-source-3',
	'tbguardians-cencoex-2017-08-07-source-4', 'tbguardians-cencoex-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-039 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-cencoex-2017-08-07') <> 4 THEN RAISE EXCEPTION 'batch-039 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-cencoex-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-039 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-cencoex-2017-08-07', '68d327a6-1731-4f69-a3eb-c50592e0860e', '27f98ede-fc3d-4a5f-8acb-802b374c3774',
		'tbguardians-cencoex-2017-08-07-event-1', 'tbguardians-cencoex-2017-08-07-event-2', 'tbguardians-cencoex-2017-08-07-event-3',
		'tbguardians-cencoex-2017-08-07-source-1', 'tbguardians-cencoex-2017-08-07-source-2', 'tbguardians-cencoex-2017-08-07-source-3',
		'tbguardians-cencoex-2017-08-07-source-4', 'tbguardians-cencoex-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
	)) <> 0 THEN RAISE EXCEPTION 'batch-039 stale translations remain'; END IF;
END $$;

COMMIT;
