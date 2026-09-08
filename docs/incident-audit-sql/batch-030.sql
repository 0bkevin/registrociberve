\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-antv-2017-07-31') <> 1 THEN RAISE EXCEPTION 'batch-030 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-antv-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-030 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-antv-2017-07-31') <> 2 THEN RAISE EXCEPTION 'batch-030 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-antv-2017-07-31', 'a9666e2c-beb7-4bd3-96ad-b186b0733db4', '1a203141-bfc8-46c7-8003-d037f3bfeb2b',
		'tbguardians-antv-2017-07-31-event-1', 'tbguardians-antv-2017-07-31-event-2',
		'tbguardians-antv-2017-07-31-source-1', 'tbguardians-antv-2017-07-31-source-2', 'tbguardians-antv-2017-07-31-source-3'
	)) <> 45 THEN RAISE EXCEPTION 'batch-030 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Vulneran sitios web del gobierno tras anuncio de participación en la elección de los constituyentistas',
	publisher_name='Espacio Público', published_at=DATE '2017-07-31', published_at_raw='Fecha visible: 31 de julio de 2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna inspeccionó la página y un archivo de Arquivo.pt; la herramienta web de raíz rechazó actualmente la URL',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='es',
	supported_claims='["documenta actividad de The Binary Guardians contra CNE, MPPEUCT, VTV, Presidencia, TSJ, TVES, Comunas y PNB el 31 de julio", "no menciona ANTV ni antv.gob.ve"]'::jsonb,
	traceability='["Monitoreo contemporáneo de una organización venezolana de derechos digitales", "El archivo inspeccionado tampoco contiene ANTV", "Es contexto de campaña y una omisión material para la afirmación específica"]'::jsonb,
	uncertainty_explanation='La omisión no demuestra por sí sola que ANTV no fuera objetivo, pero esta fuente no corrobora la fila de PanAm Post.',
	relevance_explanation='Contexto de alta calidad que delimita los objetivos nombrados y contradice la supuesta corroboración de ANTV.', updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31-source-1';

UPDATE incident_evidence_sources
SET title='La resistencia online en Venezuela: hackers bloquean principales sitios web del régimen',
	publisher_name='PanAm Post / Sabrina Martín', published_at=DATE '2017-07-31',
	published_at_raw='31 de julio de 2017; metadata recuperada aproximadamente 15:51 UTC',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna encontró una interposición de Cloudflare y recuperó el cuerpo mediante espejos textuales; la raíz recibió HTTP 403',
	source_category='media_report', evidence_purpose='primary', confidence_level='low', language='es',
	supported_claims='["incluye el nombre corto ANTV en una lista de páginas descritas como hackeadas", "dice de forma general que visitantes encontraron servidor suspendido"]'::jsonb,
	traceability='["Única fuente localizada que nombra ANTV", "No indica antv.gob.ve, aporta captura, enlaza una reclamación exacta o distingue entre desfiguración e indisponibilidad previa", "Los espejos recuperados son copias de la misma fuente, no corroboración independiente"]'::jsonb,
	uncertainty_explanation='Prueba que PanAm publicó la alegación, no que el dominio ANTV fuera atacado ni que el mensaje de servidor suspendido fuera causado por The Binary Guardians.',
	relevance_explanation='Única procedencia target-specific; se conserva como reclamación no verificada y de baja confianza.', updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31-source-2';

UPDATE incident_evidence_sources
SET title='Venezuela: Freedom on the Net 2018', publisher_name='Freedom House',
	published_at=NULL, published_at_raw='Periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; página actualmente marcada como publicada/modificada en 2020, sin fecha original inequívoca',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa y buscaron ANTV en el cuerpo',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='en',
	supported_claims='["informa que The Binary Guardians afectó al menos 40 sitios gubernamentales", "nombra CNE, TSJ, SAIME, CICPC, PNB, Ejército y Armada", "no menciona ANTV ni antv.gob.ve"]'::jsonb,
	traceability='["Informe institucional retrospectivo", "Sus referencias subyacentes son fuentes de campaña/CNE y no prueba específica de ANTV"]'::jsonb,
	uncertainty_explanation='El total de campaña no permite inferir que toda institución listada por otro medio fuera realmente comprometida.',
	relevance_explanation='Contexto de campaña que no corrobora el objetivo ANTV.', updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31-source-3';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
)
VALUES (
	'audit-src-antv-preexisting-maintenance-2016', 'tbguardians-antv-2017-07-31', 4,
	'https://elpitazo.net/sucesos/videos-sindicatos-desarme-liquidacion-la-cronologia-del-ocaso-antv/',
	'VIDEOS | Sindicatos, desarme y liquidación: la cronología del ocaso de Antv', 'El Pitazo / Oriana Vielma', DATE '2016-12-11',
	'Fecha visible: 11 de diciembre de 2016', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo; el propietario inspeccionó la captura incrustada que mostraba el dominio y Sitio en mantenimiento',
	'media_report', 'contradiction', 'high',
	'["más de siete meses antes de la alegación, El Pitazo informó que la página web de ANTV no estaba operativa", "la captura incrustada identificaba antv.gob.ve y mostraba Sitio en mantenimiento"]'::jsonb,
	'["Evidencia contemporánea preexistente a la fecha reclamada", "No prueba el estado exacto del 31 de julio de 2017, pero impide atribuir servidor suspendido al ataque sin una observación nueva"]'::jsonb,
	'No existe una medición continua entre diciembre de 2016 y julio de 2017; la evidencia demuestra una explicación alternativa fuerte, no indisponibilidad ininterrumpida.',
	'Contradicción target-specific que muestra que la condición interpretada como impacto ya existía meses antes.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title='PanAm Post menciona ANTV entre portales supuestamente afectados por The Binary Guardians el 31 de julio de 2017',
	description='El 31 de julio de 2017, un artículo de PanAm Post incluyó “ANTV” —sin indicar el dominio ni aportar una captura— en una lista de portales que describió como hackeados o inaccesibles durante la actividad de The Binary Guardians. Espacio Público, Freedom House, BBC y VICE documentan la campaña general y otros objetivos, pero no mencionan ANTV. Además, El Pitazo informó el 11 de diciembre de 2016 que la página de ANTV no estaba operativa y mostró antv.gob.ve con “Sitio en mantenimiento”; por ello, un mensaje posterior de servidor suspendido no demuestra impacto de ataque. No se encontró confirmación de ANTV, una reclamación exacta del actor, registro técnico, archivo contemporáneo o segunda fuente independiente que pruebe alteración o indisponibilidad causada por una intrusión. Se conserva como reclamación de objetivo no verificada y candidata a eliminación, pendiente de aprobación explícita.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-07-31', attacker_claimed_at=NULL,
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2017-07-31',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-antv-2017-07-31';

UPDATE incident_classifications
SET category='undetermined', subcategory='unconfirmed_target_list_claim', confidence_level='low',
	rationale='PanAm Post es la única fuente que nombra ANTV y no identifica dominio, artefacto o efecto target-specific. Fuentes amplias omiten ANTV y existe evidencia de que antv.gob.ve ya estaba en mantenimiento en diciembre de 2016.',
	source_id='tbguardians-antv-2017-07-31-source-2', updated_at=transaction_timestamp()
WHERE id='a9666e2c-beb7-4bd3-96ad-b186b0733db4';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='No se estableció que antv.gob.ve fuera atacado ni, por tanto, un vector. PanAm Post solo incluyó ANTV en una lista general y describió servidor suspendido sin detalle técnico.',
	confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='1a203141-bfc8-46c7-8003-d037f3bfeb2b';

UPDATE incident_impacts
SET exfiltration_claimed=NULL, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["ANTV o su portal, mencionados de forma no verificada por PanAm Post"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se verificó impacto. PanAm Post nombró ANTV dentro de una lista y describió de forma general servidor suspendido, pero antv.gob.ve ya había sido documentado como no operativo y en mantenimiento en diciembre de 2016. El valor service_disrupted=false cumple la columna obligatoria y no significa que se haya demostrado disponibilidad normal; el estado del 31 de julio permanece desconocido.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-antv-2017-07-31';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No se demostró un incidente ni impacto target-specific. La única mención es una lista de PanAm Post y existe una explicación preexistente para la indisponibilidad del portal.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-antv-2017-07-31';

UPDATE incident_attackers
SET incident_role='claimed_actor', attribution_confidence='low', attribution_basis='actor_claim',
	claim_source_id='tbguardians-antv-2017-07-31-source-2',
	observed_summary='PanAm Post incluyó ANTV dentro de actividad atribuida a The Binary Guardians. No se localizó una publicación del grupo que nombre ANTV, por lo que la relación es una atribución editorial indirecta y no una autoatribución target-specific o prueba técnica.',
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-antv-2017-07-31';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Actividad pública de The Binary Guardians el 31 de julio; estados exactos revisados no nombran ANTV',
	event_type='claim',
	description='The Binary Guardians publicó reclamaciones contra otros portales gubernamentales; no se recuperó una reclamación directa del grupo que nombre ANTV.', updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Fecha del artículo de PanAm Post', event_type='publication',
	description='PanAm Post incluyó “ANTV” sin dominio ni artefacto en una lista de portales supuestamente hackeados; ninguna segunda fuente target-specific confirmó la alegación.', updated_at=transaction_timestamp()
WHERE id='tbguardians-antv-2017-07-31-event-2';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://panampost.com/sabrina-martin/2017/07/31/la-resistencia-online-en-venezuela/',
	missing_evidence_items='["reclamación exacta del actor que nombre ANTV o antv.gob.ve", "segunda fuente independiente target-specific", "captura o archivo contemporáneo del 31 de julio", "confirmación de ANTV", "registro técnico, vector, cambio de contenido o medición de disponibilidad", "prueba de recuperación o impacto"]'::jsonb,
	conflicting_evidence_items='["Espacio Público y Freedom House documentan múltiples objetivos, pero no mencionan ANTV", "El Pitazo ya documentaba antv.gob.ve no operativo y en mantenimiento el 11 de diciembre de 2016", "PanAm Post no indica dominio y puede mezclar portales desfigurados con sitios previamente suspendidos", "ninguno de los estados exactos revisados de The Binary Guardians nombra ANTV"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado las tres fuentes almacenadas; la raíz inspeccionó Freedom House y El Pitazo y documentó sus limitaciones actuales con Espacio Público y PanAm Post.", "Propietario y raíz abrieron en navegador renderizado los estados 891995297479405568, 891937065792831488 y 891996363097026560: el primero contiene una broma sin objetivo, el segundo reclama únicamente CNE, y el tercero renderiza Not found.", "El propietario abrió el perfil x.com/antv y vio una cuenta suspendida; no se pudo establecer que fuera la cuenta organizacional relevante ni cuándo se suspendió.", "No existe duplicado entre los 360 incidentes; los otros registros del 31 de julio son objetivos distintos.", "Este incidente es candidato fuerte a eliminación por falta de evidencia target-specific, pero no fue eliminado y requiere aprobación explícita del usuario."]'::jsonb,
	review_recommendation='deletion_candidate_pending_user_approval', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_036_antv_claim', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-antv-2017-07-31';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-antv-2017-07-31', 'a9666e2c-beb7-4bd3-96ad-b186b0733db4', '1a203141-bfc8-46c7-8003-d037f3bfeb2b',
	'tbguardians-antv-2017-07-31-event-1', 'tbguardians-antv-2017-07-31-event-2',
	'tbguardians-antv-2017-07-31-source-1', 'tbguardians-antv-2017-07-31-source-2', 'tbguardians-antv-2017-07-31-source-3'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-030 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-antv-2017-07-31') <> 4 THEN RAISE EXCEPTION 'batch-030 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-antv-2017-07-31') <> 2 THEN RAISE EXCEPTION 'batch-030 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-antv-2017-07-31', 'a9666e2c-beb7-4bd3-96ad-b186b0733db4', '1a203141-bfc8-46c7-8003-d037f3bfeb2b',
		'tbguardians-antv-2017-07-31-event-1', 'tbguardians-antv-2017-07-31-event-2',
		'tbguardians-antv-2017-07-31-source-1', 'tbguardians-antv-2017-07-31-source-2', 'tbguardians-antv-2017-07-31-source-3'
	)) <> 0 THEN RAISE EXCEPTION 'batch-030 stale translations remain'; END IF;
END $$;

COMMIT;
