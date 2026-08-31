\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-caracas-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-038 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-caracas-2017-08-07') <> 2 THEN RAISE EXCEPTION 'batch-038 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-caracas-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-038 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-caracas-2017-08-07', '75dd561e-1563-4d03-9a6c-22c585148d21', '170cd3bd-2ca8-4e04-9205-ed3f91ac5629',
		'tbguardians-caracas-2017-08-07-event-1', 'tbguardians-caracas-2017-08-07-event-2', 'tbguardians-caracas-2017-08-07-event-3',
		'tbguardians-caracas-2017-08-07-source-1', 'tbguardians-caracas-2017-08-07-source-2'
	)) <> 35 THEN RAISE EXCEPTION 'batch-038 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo; raíz renderizó los estados exactos incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incluye Gobierno de Caracas entre al menos 25 páginas consideradas víctimas", "atribuye la campaña general a The Binary Guardians", "distingue entre páginas pirateadas, páginas que no cargaban y páginas recuperadas sin individualizar el efecto sobre Caracas"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo con información de EFE", "Los estados exactos 894602070535307264 y 894605236001787905 se renderizaron y no nombran Caracas", "El estado 894619733967261696 de Asamblea no se renderizó, pero su texto se conserva en el artículo y en cobertura contemporánea; tampoco corresponde a Caracas"]'::jsonb,
	uncertainty_explanation='Nombra Gobierno de Caracas, pero no aporta captura, dominio, medición, método, duración o confirmación de la alcaldía para ese objetivo.',
	relevance_explanation='Fuente target-specific para inclusión en la campaña, no para confirmar defacement, redirección o indisponibilidad de caracas.gob.ve.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: raíz abrió el artículo completo en Chromium renderizado y verificó http://caracas.gob.ve en la lista parcial; el propietario documentó la limitación de acceso de su runtime',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://caracas.gob.ve en la lista parcial de páginas atacadas", "afirma recuperación de la mayoría de páginas sin individualizar Caracas"]'::jsonb,
	traceability='["Fuente técnica/editorial secundaria contemporánea", "Lista target-specific sin captura ni artefacto de caracas.gob.ve", "La página se recuperó mediante navegador renderizado aunque una solicitud HTTP simple activó ModSecurity"]'::jsonb,
	uncertainty_explanation='La lista apoya que el dominio fue reportado como objetivo, pero no prueba qué efecto sufrió, cómo se produjo o cuánto duró.',
	relevance_explanation='Segunda fuente target-specific que nombra el dominio; no se usa como confirmación técnica independiente del tipo o impacto.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07-source-2';

UPDATE incidents
SET title='Gobierno de Caracas fue incluido entre objetivos reportados de The Binary Guardians el 7 de agosto de 2017',
	description='El 7 de agosto de 2017, El Pitazo incluyó «Gobierno de Caracas» entre al menos 25 páginas consideradas víctimas de la campaña atribuida a The Binary Guardians, e IT Projects incluyó el dominio caracas.gob.ve en una lista parcial de páginas atacadas y describió la campaña general como defacement. Las dos publicaciones son contemporáneas y target-specific, pero ninguna aporta una captura, medición, confirmación de la alcaldía o artefacto del portal de Caracas. Tampoco individualizan si ese dominio fue alterado, redirigido, estuvo indisponible o ya se había recuperado. Se conserva como reporte de objetivo de campaña con confianza baja; el compromiso, método e impacto específicos no están confirmados.', updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07', ransom_deadline=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-caracas-2017-08-07';

UPDATE incident_classifications
SET category='undetermined', subcategory='unconfirmed_target_list_claim', confidence_level='low',
	rationale='El Pitazo nombra Gobierno de Caracas e IT Projects enumera caracas.gob.ve dentro de la campaña. Aunque IT Projects describe defacement a nivel general, ninguna fuente individualiza alteración, redirección, caída u otro efecto para este portal.',
	source_id='tbguardians-caracas-2017-08-07-source-2', updated_at=transaction_timestamp()
WHERE id='75dd561e-1563-4d03-9a6c-22c585148d21';

UPDATE incident_vectors
SET vector='unknown', vector_detail='Las fuentes solo incluyen el dominio en una campaña reportada; no establecen acceso web, DNS, tráfico malicioso, vulnerabilidad ni otro mecanismo target-specific.',
	confidence_level='low', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='170cd3bd-2ca8-4e04-9205-ed3f91ac5629';

UPDATE incident_impacts
SET exfiltration_claimed=NULL, exfiltration_confirmed=NULL, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal público caracas.gob.ve, mencionado como objetivo sin efecto confirmado"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El Pitazo e IT Projects mencionaron Gobierno de Caracas o caracas.gob.ve en listas de la campaña. No se verificó alteración, redirección, caída, duración, recuperación, acceso interno, datos, personas ni pérdidas. service_disrupted=false cumple la columna obligatoria y no significa que se haya demostrado disponibilidad normal; el efecto target-specific permanece desconocido.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-caracas-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown', affected_scope='unknown',
	critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='Dos publicaciones contemporáneas nombran el objetivo, pero no demuestran un incidente ni impacto target-specific.', confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-caracas-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='El Pitazo, 7 de agosto de 2017', event_type='publication',
	description='El Pitazo incluyó Gobierno de Caracas entre al menos 25 páginas consideradas víctimas, sin individualizar el efecto sobre ese objetivo.', updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='@TBGuardians: 2017-08-07 16:52:09 y 17:04:43 UTC', event_type='claim',
	description='The Binary Guardians difundió mensajes generales sobre la caída repetida de sitios ya hackeados y #ResistenciaEnLaRed. Los estados exactos visibles no nombran Gobierno de Caracas ni caracas.gob.ve.', updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='IT Projects, 07/08/2017', event_type='publication',
	description='IT Projects publicó una lista parcial que incluye http://caracas.gob.ve y describió la campaña general como defacement; no aportó un artefacto o efecto individualizado para el dominio.', updated_at=transaction_timestamp()
WHERE id='tbguardians-caracas-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='tbguardians-caracas-2017-08-07-source-2',
	observed_summary='El Pitazo e IT Projects atribuyeron la campaña que incluyó Gobierno de Caracas/caracas.gob.ve a The Binary Guardians. Los estados exactos visibles del actor son generales y no nombran este objetivo; no existe atribución técnica target-specific.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-caracas-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web',
	missing_evidence_items='["captura o medición contemporánea de caracas.gob.ve", "declaración de la Alcaldía de Caracas", "efecto target-specific: alteración, redirección o indisponibilidad", "método y causa técnica", "duración y recuperación"]'::jsonb,
	conflicting_evidence_items='["El Pitazo mezcla páginas pirateadas, páginas que no cargaban y páginas recuperadas sin asignar una modalidad a Caracas", "IT Projects atribuye defacement a la campaña general, pero su lista no documenta individualmente el estado de cada dominio"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó individualmente las dos fuentes; la raíz abrió El Pitazo y recuperó el artículo completo de IT Projects en Chromium renderizado, verificando Gobierno de Caracas y http://caracas.gob.ve respectivamente.", "La raíz renderizó los estados exactos 894602070535307264 y 894605236001787905: ambos son generales y no nombran Caracas. El estado 894619733967261696 de Asamblea quedó vacío en el embed, pero su texto se conserva en El Pitazo y otra cobertura contemporánea; corresponde a Asamblea, no a este objetivo.", "Reuters, EFE y BBC corroboran la campaña amplia, pero no individualizan Gobierno de Caracas; se conservaron como contexto y no como prueba target-specific.", "El único otro incidente de la misma víctima, Q7uresNMeJZxrUY5Re6gR de 2024, tiene fecha, actor, técnica y fuentes distintas; no es duplicado.", "Las dos fuentes target-specific justifican retener el reporte con calificación material; no se recomienda eliminación."]'::jsonb,
	review_recommendation='retain_with_material_qualification', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-044', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-caracas-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-caracas-2017-08-07', '75dd561e-1563-4d03-9a6c-22c585148d21', '170cd3bd-2ca8-4e04-9205-ed3f91ac5629',
	'tbguardians-caracas-2017-08-07-event-1', 'tbguardians-caracas-2017-08-07-event-2', 'tbguardians-caracas-2017-08-07-event-3',
	'tbguardians-caracas-2017-08-07-source-1', 'tbguardians-caracas-2017-08-07-source-2'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-038 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-caracas-2017-08-07') <> 2 THEN RAISE EXCEPTION 'batch-038 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-caracas-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-038 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-caracas-2017-08-07', '75dd561e-1563-4d03-9a6c-22c585148d21', '170cd3bd-2ca8-4e04-9205-ed3f91ac5629',
		'tbguardians-caracas-2017-08-07-event-1', 'tbguardians-caracas-2017-08-07-event-2', 'tbguardians-caracas-2017-08-07-event-3',
		'tbguardians-caracas-2017-08-07-source-1', 'tbguardians-caracas-2017-08-07-source-2'
	)) <> 0 THEN RAISE EXCEPTION 'batch-038 stale translations remain'; END IF;
END $$;

COMMIT;
