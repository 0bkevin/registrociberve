\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-bancaribe-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-036 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-bancaribe-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-036 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-bancaribe-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-036 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-bancaribe-2017-08-07', 'b3cd3047-aa17-4a18-9d2b-40d0b736a597', '1c2e882f-dd79-473c-bc31-b8c9b6f7b3b1',
		'tbguardians-bancaribe-2017-08-07-event-1', 'tbguardians-bancaribe-2017-08-07-event-2', 'tbguardians-bancaribe-2017-08-07-event-3',
		'tbguardians-bancaribe-2017-08-07-source-1'
	)) <> 28 THEN RAISE EXCEPTION 'batch-036 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo y raíz renderizó sus tres estados incrustados',
	source_category='media_report', evidence_purpose='primary', confidence_level='medium', language='es',
	supported_claims='["El Pitazo incluyó a Bancaribe en su lista de al menos 25 páginas víctimas de la campaña", "la nota atribuye la campaña general a The Binary Guardians", "la nota mezcla páginas pirateadas, páginas que no cargaban y páginas ya recuperadas sin precisar cuál condición correspondió a Bancaribe"]'::jsonb,
	traceability='["Única fuente pública localizada que nombra Bancaribe", "Reporte venezolano contemporáneo con información de EFE", "Los estados exactos incrustados de @TBGuardians y @AsambleaVE no nombran Bancaribe"]'::jsonb,
	uncertainty_explanation='No aporta dominio, captura, archivo target-specific, declaración del banco, segunda fuente o evidencia técnica; no permite determinar defacement, DNS, caída o cualquier impacto.',
	relevance_explanation='Sustenta únicamente que El Pitazo incluyó a Bancaribe en una lista de campaña.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-bancaribe-2017-08-07-source-1';

UPDATE incidents
SET title='El Pitazo incluyó a Bancaribe en una lista de objetivos de la campaña atribuida a The Binary Guardians el 7 de agosto de 2017',
	description='El 7 de agosto de 2017, El Pitazo incluyó a Bancaribe en una lista de al menos 25 páginas que consideró víctimas de la campaña atribuida a The Binary Guardians. La propia nota indica que dentro del conjunto algunas páginas fueron pirateadas, otras no cargaban y otras ya funcionaban, sin precisar cuál condición correspondió a Bancaribe. No se encontró declaración del banco, una segunda fuente que lo nombre, captura o archivo target-specific, dominio afectado o evidencia técnica. Los tres estados de X incrustados e inspeccionados no nombran Bancaribe. El registro conserva una inclusión periodística de baja confianza, no un compromiso, defacement, DNS/redirección, indisponibilidad bancaria, acceso interno, exposición de datos o impacto financiero confirmado.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-bancaribe-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=NULL, ransom_deadline=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-bancaribe-2017-08-07';

UPDATE incident_classifications
SET category='undetermined', subcategory='unconfirmed_actor_claim', confidence_level='low',
	rationale='Una sola nota incluye a Bancaribe en una lista, pero no individualiza el efecto y ningún estado exacto del actor nombra al banco. No se puede determinar modalidad o incluso una afectación técnica target-specific.',
	source_id='tbguardians-bancaribe-2017-08-07-source-1', updated_at=transaction_timestamp()
WHERE id='b3cd3047-aa17-4a18-9d2b-40d0b736a597';

UPDATE incident_vectors
SET vector='unknown', vector_detail='La única evidencia es una inclusión en una lista periodística; no se identifica dominio afectado, método de acceso, DNS, vulnerabilidad, credenciales o tráfico malicioso.',
	confidence_level='low', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='1c2e882f-dd79-473c-bc31-b8c9b6f7b3b1';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["Bancaribe o su presencia web, sin efecto target-specific determinado"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El Pitazo nombró Bancaribe en una lista de campaña, pero no precisó si su página fue alterada, no cargaba o ya funcionaba. No se documentan dominio, indisponibilidad bancaria, sistemas internos, exposición o extracción de datos, personas o pérdida financiera.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-bancaribe-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No existe efecto target-specific verificable para Bancaribe; la naturaleza financiera de la entidad no demuestra afectación de servicios, sistemas o datos.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-bancaribe-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Fecha de publicación de El Pitazo; fecha técnica del supuesto efecto desconocida', event_type='claim',
	description='El Pitazo incluyó a Bancaribe en una lista de páginas consideradas víctimas; no individualizó dominio, modalidad o impacto.', updated_at=transaction_timestamp()
WHERE id='tbguardians-bancaribe-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Estados de campaña 894602070535307264 y 894605236001787905', event_type='claim',
	description='The Binary Guardians publicó mensajes sobre la campaña general. Los estados exactos inspeccionados no nombran Bancaribe.', updated_at=transaction_timestamp()
WHERE id='tbguardians-bancaribe-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='El Pitazo, 7 de agosto de 2017', event_type='publication',
	description='El Pitazo publicó su lista de al menos 25 páginas, única fuente localizada que incluye a Bancaribe.', updated_at=transaction_timestamp()
WHERE id='tbguardians-bancaribe-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='tbguardians-bancaribe-2017-08-07-source-1',
	observed_summary='El Pitazo atribuyó la campaña general a The Binary Guardians e incluyó Bancaribe en su lista. No se encontró un estado exacto del actor que nombre al banco ni evidencia forense de responsabilidad target-specific.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-bancaribe-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/',
	missing_evidence_items='["segunda fuente independiente que nombre Bancaribe", "declaración oficial del banco", "dominio o superficie exacta afectada", "captura o archivo target-specific", "indicadores, modalidad, duración y recuperación", "evidencia de impacto bancario, interno o de datos"]'::jsonb,
	conflicting_evidence_items='["El Pitazo mezcla páginas pirateadas, páginas que no cargaban por volumen de tráfico y páginas ya recuperadas sin asignar una condición a Bancaribe", "Los recuentos públicos de la campaña varían y las fuentes más fuertes no nombran al banco"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado la única fuente almacenada; la raíz había abierto independientemente el artículo completo y sus tres estados exactos durante los Batches 34–35.", "Los estados 894602070535307264 y 894605236001787905 son mensajes generales de @TBGuardians; 894585636493066240 corresponde a la Asamblea Nacional. Ninguno sostiene Bancaribe.", "La búsqueda global no encontró otro incidente de Bancaribe ni una segunda fuente target-specific; la reutilización de El Pitazo entre 25 víctimas de campaña no es duplicación.", "Conservar como inclusión periodística explícitamente incierta. Es candidato condicional a eliminación solo si la política exige segundo corroborador target-specific; no se elimina sin aprobación del usuario."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-042', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-bancaribe-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-bancaribe-2017-08-07', 'b3cd3047-aa17-4a18-9d2b-40d0b736a597', '1c2e882f-dd79-473c-bc31-b8c9b6f7b3b1',
	'tbguardians-bancaribe-2017-08-07-event-1', 'tbguardians-bancaribe-2017-08-07-event-2', 'tbguardians-bancaribe-2017-08-07-event-3',
	'tbguardians-bancaribe-2017-08-07-source-1'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-036 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-bancaribe-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-036 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-bancaribe-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-036 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-bancaribe-2017-08-07', 'b3cd3047-aa17-4a18-9d2b-40d0b736a597', '1c2e882f-dd79-473c-bc31-b8c9b6f7b3b1',
		'tbguardians-bancaribe-2017-08-07-event-1', 'tbguardians-bancaribe-2017-08-07-event-2', 'tbguardians-bancaribe-2017-08-07-event-3',
		'tbguardians-bancaribe-2017-08-07-source-1'
	)) <> 0 THEN RAISE EXCEPTION 'batch-036 stale translations remain'; END IF;
END $$;

COMMIT;
