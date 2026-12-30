\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-ciara-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-040 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-ciara-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-040 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-ciara-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-040 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-ciara-2017-08-07', '8194d20d-ff7d-4023-9b4f-0bdc94f4735e', 'f26351f0-6376-472b-afee-86133bec173a',
		'tbguardians-ciara-2017-08-07-event-1', 'tbguardians-ciara-2017-08-07-event-2', 'tbguardians-ciara-2017-08-07-event-3',
		'tbguardians-ciara-2017-08-07-source-1', 'tbguardians-ciara-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
	)) <> 29 THEN RAISE EXCEPTION 'batch-040 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: raíz abrió el artículo completo en Chromium renderizado y verificó http://ciara.gov.ve en la lista; el propietario documentó la limitación de acceso de su runtime',
	source_category='security_research', evidence_purpose='primary', confidence_level='low', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://ciara.gov.ve en una lista parcial de páginas atacadas", "afirma recuperación de la mayoría del conjunto sin individualizar CIARA"]'::jsonb,
	traceability='["Única fuente target-specific localizada", "Fuente técnica/editorial secundaria sin captura o artefacto de CIARA", "El Pitazo, BBC Mundo, EFE y Xataka corroboran la campaña pero no nombran CIARA"]'::jsonb,
	uncertainty_explanation='La lista documenta que IT Projects presentó el dominio como objetivo, pero no prueba alteración, redirección, caída, mecanismo o duración. No existe segunda fuente target-specific.',
	relevance_explanation='Proveniencia única para un reporte de lista de objetivos a baja confianza; no se usa como confirmación técnica del incidente.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-ciara-2017-08-07-source-1';

UPDATE incidents
SET title='IT Projects incluyó ciara.gov.ve en una lista parcial de objetivos atribuidos a The Binary Guardians el 7 de agosto de 2017',
	description='IT Projects incluyó el dominio ciara.gov.ve en una lista parcial de páginas que presentó como atacadas durante la campaña atribuida a The Binary Guardians el 7 de agosto de 2017. La publicación describe la campaña general como defacement, pero no aporta una captura, medición o artefacto de CIARA ni individualiza el estado del dominio. El Pitazo, BBC Mundo, EFE y otras fuentes contemporáneas corroboran la campaña amplia, pero no nombran CIARA. Sin confirmación del organismo o segunda fuente target-specific, se conserva solo como reporte de lista a baja confianza; no se afirma defacement, redirección, indisponibilidad, acceso interno, datos o impacto.', updated_at=transaction_timestamp()
WHERE id='tbguardians-ciara-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07', ransom_deadline=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-ciara-2017-08-07';

UPDATE incident_classifications
SET category='undetermined', subcategory='unconfirmed_target_list_claim', confidence_level='low',
	rationale='Una sola publicación enumera ciara.gov.ve dentro de la campaña. La modalidad general descrita por IT Projects no demuestra un efecto target-specific y las demás fuentes contemporáneas inspeccionadas omiten CIARA.',
	source_id='tbguardians-ciara-2017-08-07-source-1', updated_at=transaction_timestamp()
WHERE id='8194d20d-ff7d-4023-9b4f-0bdc94f4735e';

UPDATE incident_vectors
SET vector='unknown', vector_detail='La lista de objetivos no establece acceso web, DNS, tráfico malicioso, vulnerabilidad ni otro mecanismo para CIARA.',
	confidence_level='low', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='f26351f0-6376-472b-afee-86133bec173a';

UPDATE incident_impacts
SET exfiltration_claimed=NULL, exfiltration_confirmed=NULL, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal ciara.gov.ve, mencionado como objetivo sin efecto confirmado"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='IT Projects incluyó ciara.gov.ve en una lista parcial, pero no se verificó alteración, redirección, caída, duración, recuperación, acceso interno, datos, personas ni pérdidas. service_disrupted=false cumple la columna obligatoria y no significa que se haya demostrado disponibilidad normal; el efecto target-specific permanece desconocido.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-ciara-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown', affected_scope='unknown',
	critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='La única fuente target-specific es una lista secundaria sin artefacto; no se demostró un incidente ni impacto en CIARA.', confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-ciara-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='IT Projects, 07/08/2017', event_type='publication',
	description='IT Projects publicó una lista parcial que incluye http://ciara.gov.ve y describió la campaña general como defacement; no aportó evidencia individual del dominio.', updated_at=transaction_timestamp()
WHERE id='tbguardians-ciara-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='@TBGuardians, estados del 7 de agosto de 2017', event_type='claim',
	description='The Binary Guardians difundió mensajes generales y reclamos de otros objetivos. Los estados exactos inspeccionados no nombran CIARA.', updated_at=transaction_timestamp()
WHERE id='tbguardians-ciara-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-08', event_date_raw='Cobertura de campaña del 7–8 de agosto', event_type='publication',
	description='El Pitazo, BBC Mundo, EFE, Xataka y otros medios corroboraron la campaña amplia, pero las versiones inspeccionadas no nombran CIARA.', updated_at=transaction_timestamp()
WHERE id='tbguardians-ciara-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='low', attribution_basis='media_report', claim_source_id='tbguardians-ciara-2017-08-07-source-1',
	observed_summary='IT Projects vinculó ciara.gov.ve con la campaña atribuida a The Binary Guardians. Los estados exactos del actor inspeccionados no nombran CIARA y no existe atribución técnica target-specific.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-ciara-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web',
	missing_evidence_items='["segunda fuente pública independiente que nombre CIARA o ciara.gov.ve", "captura o medición contemporánea del dominio", "declaración de CIARA", "efecto target-specific", "método y causa técnica"]'::jsonb,
	conflicting_evidence_items='["IT Projects atribuye defacement a la campaña general sin documentar individualmente CIARA", "El Pitazo, BBC Mundo, EFE y Xataka corroboran la campaña, pero sus versiones inspeccionadas no nombran CIARA"]'::jsonb,
	analyst_notes='["El propietario Luna inspeccionó individualmente la fuente dentro de las limitaciones de su runtime; la raíz recuperó el artículo completo en Chromium renderizado y verificó http://ciara.gov.ve en la lista.", "La raíz renderizó los estados exactos 894602070535307264, 894605236001787905, 894585636493066240 y 894571514783248384. Son generales o corresponden a Asamblea/CICPC; ninguno nombra CIARA.", "CIARA aparece en un solo incidente entre los 360 y la URL compartida documenta una lista de múltiples objetivos, no un duplicado.", "Se retiene a baja confianza. Sería candidato condicional de eliminación solo si la política exige corroboración target-specific independiente; no se efectuó eliminación."]'::jsonb,
	review_recommendation='retain_as_low_confidence_target_list_claim', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-046', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-ciara-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-ciara-2017-08-07', '8194d20d-ff7d-4023-9b4f-0bdc94f4735e', 'f26351f0-6376-472b-afee-86133bec173a',
	'tbguardians-ciara-2017-08-07-event-1', 'tbguardians-ciara-2017-08-07-event-2', 'tbguardians-ciara-2017-08-07-event-3',
	'tbguardians-ciara-2017-08-07-source-1', 'tbguardians-ciara-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-040 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-ciara-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-040 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-ciara-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-040 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-ciara-2017-08-07', '8194d20d-ff7d-4023-9b4f-0bdc94f4735e', 'f26351f0-6376-472b-afee-86133bec173a',
		'tbguardians-ciara-2017-08-07-event-1', 'tbguardians-ciara-2017-08-07-event-2', 'tbguardians-ciara-2017-08-07-event-3',
		'tbguardians-ciara-2017-08-07-source-1', 'tbguardians-ciara-2017-08-07:NHQeqoeN1h8ZQbNbr1rew'
	)) <> 0 THEN RAISE EXCEPTION 'batch-040 stale translations remain'; END IF;
END $$;

COMMIT;
