\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-mppeuct-2017-07-31') <> 1 THEN RAISE EXCEPTION 'batch-031 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-mppeuct-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-031 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-mppeuct-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-031 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-mppeuct-2017-07-31', 'd7a597b2-2e33-422d-81d6-feabc2ddb6d3', 'c68bfd7d-accf-4a8c-87ca-9ef3aedac587',
		'tbguardians-mppeuct-2017-07-31-event-1', 'tbguardians-mppeuct-2017-07-31-event-2', 'tbguardians-mppeuct-2017-07-31-event-3',
		'tbguardians-mppeuct-2017-07-31-source-1', 'tbguardians-mppeuct-2017-07-31-source-2', 'tbguardians-mppeuct-2017-07-31-source-3'
	)) <> 45 THEN RAISE EXCEPTION 'batch-031 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Vulneran sitios web del gobierno tras anuncio de participación en la elección de los constituyentistas',
	publisher_name='Espacio Público / Fátima Arévalo', published_at=DATE '2017-07-31',
	published_at_raw='Publicado 2017-07-31 20:54:58 UTC; modificado 2019-09-16 15:32:09 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna inspeccionó la página renderizada; raíz recuperó e inspeccionó el cuerpo vivo y sus metadatos, y verificó la captura contemporánea de Wayback',
	source_category='security_research', evidence_purpose='primary', confidence_level='medium', language='es',
	supported_claims='["publicación contemporánea que atribuye a The Binary Guardians una lista de sitios vulnerados", "nombra expresamente al Ministerio del Poder Popular para la Educación Universitaria, Ciencia y Tecnología", "dice que a las 16:00 solo Comunas y PNB continuaban caídos"]'::jsonb,
	traceability='["Fuente venezolana de derechos digitales publicada el mismo día", "Presenta la lista como actividad informada por la cuenta del actor, pero no enlaza una publicación exacta para MPPEUCT", "No identifica mppeuct.gob.ve, captura del objetivo, técnica o confirmación ministerial"]'::jsonb,
	uncertainty_explanation='Sostiene que la reclamación pública incluyó al ministerio, pero no permite verificar una intrusión, desfiguración, redirección, indisponibilidad o alcance técnico en ese objetivo concreto.',
	relevance_explanation='Única fuente target-specific localizada; justifica conservar una reclamación histórica cuidadosamente atribuida, no registrar como hecho un compromiso técnico confirmado.',
	archived_url='http://web.archive.org/web/20170802234753/http://espaciopublico.ong:80/vulneran-web-gobierno-tras-anuncio-eleccion-anc/', updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-source-1';

UPDATE incident_evidence_sources
SET title='La resistencia online en Venezuela: hackers bloquean principales sitios web del régimen',
	publisher_name='PanAm Post / Sabrina Martín', published_at=DATE '2017-07-31',
	published_at_raw='2017-07-31 15:51:12 UTC según metadatos recuperados',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna encontró una interposición de Cloudflare e inspeccionó una copia textual; raíz recibió HTTP 403 e inspeccionó el cuerpo mediante el espejo textual de Jina',
	source_category='media_report', evidence_purpose='context', confidence_level='medium', language='es',
	supported_claims='["informa sobre la campaña de The Binary Guardians del 31 de julio", "nombra de forma genérica al Ministerio de Educación entre portales supuestamente hackeados o inaccesibles", "incrusta el estado de Ghostbar 891996363097026560, actualmente no disponible"]'::jsonb,
	traceability='["Publicación contemporánea", "No identifica MPPEUCT ni mppeuct.gob.ve", "La copia textual es acceso alternativo al mismo artículo y no corroboración independiente"]'::jsonb,
	uncertainty_explanation='Ministerio de Educación es ambiguo y no puede transformarse en corroboración target-specific del MPPEUCT; la descripción general de servidor suspendido tampoco identifica qué portal exhibía ese estado.',
	relevance_explanation='Contexto de campaña solamente; no constituye una segunda fuente independiente que nombre el objetivo de esta fila.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-source-2';

UPDATE incident_evidence_sources
SET title='Venezuela: Freedom on the Net 2018', publisher_name='Freedom House',
	published_at=NULL,
	published_at_raw='Periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; la página actual no ofrece una fecha original inequívoca y sus metadatos visibles son posteriores',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron el informe y el pasaje completo sobre The Binary Guardians',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='en',
	supported_claims='["informa que la campaña de The Binary Guardians afectó al menos 40 sitios gubernamentales", "nombra CNE, TSJ, SAIME, CICPC, PNB, Ejército y Armada", "no menciona MPPEUCT ni mppeuct.gob.ve"]'::jsonb,
	traceability='["Informe institucional retrospectivo", "Cita BBC y La Patilla para la campaña general y CNE", "No aporta evidencia target-specific para esta fila"]'::jsonb,
	uncertainty_explanation='El total de objetivos de una campaña no permite inferir que un ministerio determinado fuera comprometido ni establecer el vector o impacto.',
	relevance_explanation='Corrobora el contexto de campaña, no la reclamación específica contra MPPEUCT.',
	archived_url='http://web.archive.org/web/20200330051634/https://freedomhouse.org/country/venezuela/freedom-net/2018', updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-source-3';

UPDATE incidents
SET title='Espacio Público incluye al MPPEUCT entre los sitios que The Binary Guardians afirmó vulnerar el 31 de julio de 2017',
	description='El 31 de julio de 2017, Espacio Público informó que la cuenta de The Binary Guardians fue enumerando sitios gubernamentales supuestamente vulnerados e incluyó expresamente al Ministerio del Poder Popular para la Educación Universitaria, Ciencia y Tecnología (MPPEUCT). PanAm Post mencionó solo un ambiguo “Ministerio de Educación”, y Freedom House documentó la campaña general sin nombrar al MPPEUCT. No se localizó la publicación exacta del actor sobre este objetivo, una captura o archivo del portal, confirmación del ministerio, indicador técnico o segunda fuente target-specific. Por ello se conserva como reclamación contemporánea no verificada; no se afirma desfiguración, redirección DNS, indisponibilidad, acceso a sistemas internos ni afectación de datos. La evidencia tampoco sostiene un incidente separado contra me.gob.ve.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-07-31', attacker_claimed_at=DATE '2017-07-31',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2017-07-31',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-mppeuct-2017-07-31';

UPDATE incident_classifications
SET category='undetermined', subcategory='unconfirmed_actor_claim', confidence_level='low',
	rationale='Espacio Público informó contemporáneamente que la cuenta del actor incluyó al ministerio en una lista de sitios vulnerados, pero no se recuperó la publicación exacta ni evidencia target-specific que permita clasificar una intrusión, desfiguración, redirección o indisponibilidad.',
	source_id='tbguardians-mppeuct-2017-07-31-source-1', updated_at=transaction_timestamp()
WHERE id='d7a597b2-2e33-422d-81d6-feabc2ddb6d3';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='No se publicó evidencia técnica target-specific. La fuente principal solo comunica que la cuenta del actor enumeró al ministerio entre sitios supuestamente vulnerados.',
	confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='c68bfd7d-accf-4a8c-87ca-9ef3aedac587';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal público del MPPEUCT mencionado en una reclamación no verificada"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se verificó impacto target-specific. Espacio Público incluyó al ministerio en una lista atribuida al actor, pero no identificó dominio, artefacto, cambio de contenido, duración de caída o sistema interno. El valor service_disrupted=false cumple la columna obligatoria y no demuestra disponibilidad normal en la fecha.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-mppeuct-2017-07-31';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No existe evidencia target-specific de impacto funcional, alteración, indisponibilidad, datos o recuperación. La mención de un portal ministerial permite delimitar un objetivo alegado, no medir severidad.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-mppeuct-2017-07-31';

UPDATE incident_attackers
SET incident_role='claimed_actor', attribution_confidence='low', attribution_basis='actor_claim',
	claim_source_id='tbguardians-mppeuct-2017-07-31-source-1',
	observed_summary='Espacio Público informó que la cuenta de The Binary Guardians enumeró al ministerio entre sitios supuestamente vulnerados. No se recuperó una publicación exacta que nombre MPPEUCT, por lo que se conserva como atribución editorial de una reclamación y no como atribución técnica.',
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-mppeuct-2017-07-31';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Actividad atribuida a la cuenta de The Binary Guardians durante el 31 de julio; publicación exacta de MPPEUCT no recuperada',
	event_type='claim',
	description='Espacio Público informó que la cuenta de The Binary Guardians enumeró al ministerio entre varios sitios supuestamente vulnerados.', updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Espacio Público publicó a las 20:54:58 UTC', event_type='publication',
	description='Espacio Público nombró expresamente al Ministerio del Poder Popular para la Educación Universitaria, Ciencia y Tecnología; no aportó artefacto o confirmación target-specific.', updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2026-07-06', event_date_raw='Revisión registral de 2026', event_type='update',
	description='La revisión registral separó la mención de MPPEUCT del ambiguo “Ministerio de Educación” y descartó crear un incidente contra me.gob.ve por falta de evidencia específica.', updated_at=transaction_timestamp()
WHERE id='tbguardians-mppeuct-2017-07-31-event-3';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://espaciopublico.ong/vulneran-web-gobierno-tras-anuncio-eleccion-anc/',
	missing_evidence_items='["publicación exacta del actor que nombre MPPEUCT o mppeuct.gob.ve", "captura o archivo contemporáneo del portal objetivo", "confirmación directa del ministerio", "segunda fuente independiente target-specific", "indicadores técnicos del vector, alteración, disponibilidad o alcance", "evidencia de datos o sistemas internos"]'::jsonb,
	conflicting_evidence_items='["PanAm Post usa el ambiguo nombre Ministerio de Educación y no identifica MPPEUCT", "Freedom House corrobora la campaña pero no nombra MPPEUCT", "Espacio Público dice que a las 16:00 solo Comunas y PNB seguían caídos, por lo que no establece indisponibilidad de MPPEUCT a esa hora"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado las tres fuentes almacenadas; la raíz inspeccionó el cuerpo, identidad, fechas y afirmaciones de cada una.", "Propietario y raíz abrieron en navegador renderizado el estado de Ghostbar 891996363097026560 incrustado por PanAm Post: la publicación exacta renderiza Not found y no se aceptó su URL como prueba de contenido.", "La raíz confirmó una captura Wayback contemporánea de Espacio Público y una captura posterior de Freedom House; no encontró captura Wayback de PanAm Post.", "No existe duplicado MPPEUCT entre los 360 incidentes; los demás registros de la campaña son víctimas distintas."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_037_mppeuct_claim', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-mppeuct-2017-07-31';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-mppeuct-2017-07-31', 'd7a597b2-2e33-422d-81d6-feabc2ddb6d3', 'c68bfd7d-accf-4a8c-87ca-9ef3aedac587',
	'tbguardians-mppeuct-2017-07-31-event-1', 'tbguardians-mppeuct-2017-07-31-event-2', 'tbguardians-mppeuct-2017-07-31-event-3',
	'tbguardians-mppeuct-2017-07-31-source-1', 'tbguardians-mppeuct-2017-07-31-source-2', 'tbguardians-mppeuct-2017-07-31-source-3'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-031 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-mppeuct-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-031 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-mppeuct-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-031 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-mppeuct-2017-07-31', 'd7a597b2-2e33-422d-81d6-feabc2ddb6d3', 'c68bfd7d-accf-4a8c-87ca-9ef3aedac587',
		'tbguardians-mppeuct-2017-07-31-event-1', 'tbguardians-mppeuct-2017-07-31-event-2', 'tbguardians-mppeuct-2017-07-31-event-3',
		'tbguardians-mppeuct-2017-07-31-source-1', 'tbguardians-mppeuct-2017-07-31-source-2', 'tbguardians-mppeuct-2017-07-31-source-3'
	)) <> 0 THEN RAISE EXCEPTION 'batch-031 stale translations remain'; END IF;
END $$;

COMMIT;
