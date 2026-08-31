\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-cantv-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-037 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-cantv-2017-08-07') <> 5 THEN RAISE EXCEPTION 'batch-037 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-cantv-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-037 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-cantv-2017-08-07', '6afaf346-50a8-42b2-9419-0a5312c0cf29', '3db6b054-8113-4de6-8a2a-c5b0d9ecf534',
		'tbguardians-cantv-2017-08-07-event-1', 'tbguardians-cantv-2017-08-07-event-2', 'tbguardians-cantv-2017-08-07-event-3',
		'tbguardians-cantv-2017-08-07-source-1', 'tbguardians-cantv-2017-08-07-source-2', 'tbguardians-cantv-2017-08-07-source-3',
		'tbguardians-cantv-2017-08-07-source-4', 'tbguardians-cantv-2017-08-07-source-5'
	)) <> 76 THEN RAISE EXCEPTION 'batch-037 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo y raíz renderizó sus estados incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incluye CANTV en la lista de al menos 25 páginas consideradas víctimas", "atribuye la campaña general a The Binary Guardians", "distingue entre páginas pirateadas, páginas que no cargaban y páginas recuperadas sin individualizar CANTV"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo con información de EFE", "Los estados exactos incrustados no nombran CANTV", "La disponibilidad target-specific se verifica por separado mediante @fmonroy"]'::jsonb,
	uncertainty_explanation='Nombra CANTV, pero no aporta captura, dominio exacto, método, duración o confirmación del operador.',
	relevance_explanation='Corrobora inclusión en campaña; no se usa para afirmar defacement o DNS target-specific.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: raíz abrió el artículo completo en navegador renderizado y verificó cantv.com.ve en la lista; el propietario documentó la limitación de acceso de su runtime',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://cantv.com.ve en la lista parcial", "afirma recuperación de la mayoría de páginas sin individualizar CANTV"]'::jsonb,
	traceability='["Fuente técnica/editorial secundaria", "Lista target-specific sin captura de CANTV", "Su afirmación de que todos los objetivos eran .com.ve contradice la propia lista"]'::jsonb,
	uncertainty_explanation='La inclusión del dominio apoya el reporte de objetivo, pero no prueba qué efecto sufrió, cómo se produjo o cuánto duró.',
	relevance_explanation='Corrobora el dominio dentro de la campaña, no la modalidad target-specific.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title='“Hackean” webs de poderes públicos en Venezuela y llaman a protestar', publisher_name='EFE / El Economista',
	published_at=DATE '2017-08-07', published_at_raw='Fecha y hora visibles: 7 de agosto de 2017, 13:56 HS; zona horaria no especificada', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["dice que el grupo aseguró haber pirateado CANTV junto con otros objetivos", "EFE constató efectos en la mayoría del conjunto sin identificar el estado de CANTV", "atribuye públicamente la campaña a The Binary Guardians"]'::jsonb,
	traceability='["Cable contemporáneo de EFE republicado por El Economista", "El Pitazo reproduce parcialmente la misma cobertura", "No es una medición target-specific de cantv.com.ve"]'::jsonb,
	uncertainty_explanation='Sustenta el reclamo target-specific, pero no determina defacement, DNS, caída o duración de CANTV.',
	relevance_explanation='Fuente fuerte para la inclusión atribuida, con límites sobre el efecto concreto.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title='Grupo de hackers tumban varias páginas web venezolanas públicas y privadas en protesta', publisher_name='Redacción Runrun.es / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron la página; raíz renderizó los estados exactos incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incrusta el estado de Fran Monroy que enumera CANTV entre páginas caídas", "reproduce mensajes generales de campaña de The Binary Guardians", "no establece duración, causa o alteración de contenido de CANTV"]'::jsonb,
	traceability='["Reporte contemporáneo con información de EFE", "El estado exacto 894596214196404225 fue verificado por separado", "Los estados de actor no nombran CANTV"]'::jsonb,
	uncertainty_explanation='Aporta una observación de indisponibilidad mediante un periodista, no telemetría, diagnóstico o duración.',
	relevance_explanation='Puente hacia evidencia target-specific de caída del portal durante la campaña.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET title='Red de telecomunicaciones del Estado registró tres ataques simultáneos de extrema gravedad', publisher_name='Alba Ciudad / VTV; declaración de Manuel Fernández, presidente de CANTV',
	published_at=DATE '2017-08-10', published_at_raw='Artículo fechado 10 de agosto de 2017; declaraciones emitidas el miércoles 9 de agosto por la noche', accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario inspeccionó la reproducción de NODAL y raíz abrió el texto completo; el URL original de Alba Ciudad no fue recuperable',
	source_category='official_statement', evidence_purpose='context', confidence_level='high', language='es',
	supported_claims='["el presidente de CANTV describió un ataque contra el directorio DNS de NIC.ve que habría redirigido múltiples páginas .ve", "separó ese evento de nueve cortes de fibra y una falla GSM de Movilnet", "dijo que el ataque de NIC.ve ya había sido solventado", "no identificó cantv.com.ve como dominio redirigido"]'::jsonb,
	traceability='["Declaración casi primaria reproducida por un medio estatal y preservada íntegramente por NODAL", "Los cortes de fibra y la falla de Movilnet no son impactos de este registro de portal", "Alba Ciudad, no Fernández en la cita, atribuye el ataque a The Binary Guardians"]'::jsonb,
	uncertainty_explanation='Contextualiza DNS/NIC.ve y restauración general, pero no prueba que el portal de CANTV fuera redirigido ni relaciona su caída reportada con ese mecanismo.',
	relevance_explanation='Contexto oficial de infraestructura de campaña; excluido como prueba de modalidad o impacto target-specific de cantv.com.ve.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-source-5';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation, archived_url, language, created_at, updated_at
)
VALUES (
	'audit-src-cantv-2017-x-894596214196404225', 'tbguardians-cantv-2017-08-07', 6,
	'https://x.com/fmonroy/status/894596214196404225', '@fmonroy incluye CANTV entre páginas caídas durante #Festihackers',
	'Fran Monroy Moret (@fmonroy)', DATE '2017-08-07', 'Publicado 2017-08-07 16:28:52 UTC', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna identificó el estado incrustado y raíz inspeccionó la publicación exacta en navegador renderizado',
	'social_media', 'primary', 'medium',
	'["un periodista especializado enumeró CANTV entre varios sitios caídos durante la campaña", "la publicación es contemporánea y target-specific"]'::jsonb,
	'["Estado exacto visible de @fmonroy", "Observación pública, no telemetría ni diagnóstico técnico", "No establece duración o causa"]'::jsonb,
	'La palabra caídas apoya indisponibilidad puntual reportada, pero no mide duración, diferencia portal de red ni demuestra causalidad del actor.',
	'Evidencia target-specific más fuerte para disponibilidad del portal.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title='Fran Monroy reportó la caída del portal de CANTV durante la campaña atribuida a The Binary Guardians el 7 de agosto de 2017',
	description='El 7 de agosto de 2017, El Pitazo, EFE/El Economista e IT Projects incluyeron CANTV o cantv.com.ve entre los objetivos reportados de la campaña atribuida a The Binary Guardians. Un estado exacto y visible de Fran Monroy enumeró CANTV entre las páginas caídas durante #Festihackers. Esto sostiene una indisponibilidad puntual reportada del portal, pero no demuestra defacement, redirección DNS, método, duración o causalidad. El 9 de agosto, el presidente de CANTV describió por separado un ataque contra NIC.ve/DNS, cortes de fibra y una falla de Movilnet; no identificó cantv.com.ve como dominio redirigido y esos impactos de red no se trasladan a este registro. No se documentan acceso interno, exfiltración, datos o interrupción de la red de telecomunicaciones de CANTV por este evento.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07', ransom_deadline=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07';

UPDATE incident_classifications
SET category='availability', subcategory='website_outage_or_take_down', confidence_level='medium',
	rationale='El estado contemporáneo de Fran Monroy enumera CANTV entre páginas caídas. Las fuentes no demuestran defacement, DNS/redirección ni que la red de telecomunicaciones estuviera afectada por este evento.',
	source_id='audit-src-cantv-2017-x-894596214196404225', updated_at=transaction_timestamp()
WHERE id='6afaf346-50a8-42b2-9419-0a5312c0cf29';

UPDATE incident_vectors
SET vector='unknown', vector_detail='La caída reportada del portal no revela si hubo tráfico malicioso, DNS, acceso web, vulnerabilidad, mantenimiento u otra causa. La declaración posterior sobre NIC.ve no identifica cantv.com.ve.',
	confidence_level='low', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='3db6b054-8113-4de6-8a2a-c5b0d9ecf534';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal web público de CANTV"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='Fran Monroy reportó el portal de CANTV entre páginas caídas. No se documentan duración, recuperación exacta, alteración de contenido, redirección DNS target-specific, red de telecomunicaciones, sistemas internos, datos, personas o pérdidas.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='degraded_non_critical', information_impact='unknown', recoverability='unknown', affected_scope='single_system',
	critical_service_impact='none', public_confidence_impact='limited',
	rationale='Indisponibilidad puntual reportada de un portal público; no se probó impacto en la red de CANTV, servicio de telecomunicaciones, sistemas internos o datos.', confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='@fmonroy, 2017-08-07 16:28:52 UTC', event_type='disclosure',
	description='Fran Monroy enumeró CANTV entre páginas caídas durante #Festihackers; no documentó duración, causa o impacto en la red del operador.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Mensajes de campaña de @TBGuardians del 7 de agosto', event_type='claim',
	description='The Binary Guardians difundió reclamos generales de campaña. Los estados exactos inspeccionados no nombran CANTV.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-10', event_date_raw='Declaraciones del 9 de agosto por la noche; artículo/reproducción del 10 de agosto', event_type='publication',
	description='Una declaración del presidente de CANTV describió por separado NIC.ve/DNS, cortes de fibra y una falla Movilnet; no confirmó un mecanismo para cantv.com.ve.', updated_at=transaction_timestamp()
WHERE id='tbguardians-cantv-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='medium', attribution_basis='actor_claim', claim_source_id='tbguardians-cantv-2017-08-07-source-3',
	observed_summary='EFE y otros medios vincularon CANTV con la campaña atribuida a The Binary Guardians. Los estados exactos inspeccionados del actor no nombran CANTV y no existe atribución forense de la caída reportada.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_victims SET incident_victim_role='direct_victim', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07' AND victim_id='FVGGJNz-QZJ5VuDrtc8p7';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://x.com/fmonroy/status/894596214196404225',
	missing_evidence_items='["captura o medición contemporánea del portal cantv.com.ve", "declaración de CANTV sobre su propio portal", "método y causa técnica de la caída", "duración y recuperación exactas", "evidencia de impacto en red, sistemas internos o datos"]'::jsonb,
	conflicting_evidence_items='["Las fuentes de campaña mezclan páginas alteradas, páginas caídas y páginas recuperadas", "La declaración posterior sobre NIC.ve/DNS no identifica cantv.com.ve y además describe cortes de fibra y Movilnet como eventos distintos"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó individualmente las cinco fuentes; la raíz abrió las cuatro páginas de campaña y el texto completo preservado por NODAL de la nota Alba Ciudad/VTV.", "La raíz renderizó los estados exactos 894602070535307264, 894605236001787905, 894585636493066240, 894596214196404225 y 894569499667685376. Solo @fmonroy nombra CANTV y la reporta caída; los demás son generales o de Asamblea.", "Se añadió el estado de Fran Monroy como evidencia target-specific. No se añadieron los estados no soportantes.", "Los otros nueve incidentes vinculados a la víctima CANTV corresponden a fechas, actores y superficies distintas; no son duplicados."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-043', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-cantv-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-cantv-2017-08-07', '6afaf346-50a8-42b2-9419-0a5312c0cf29', '3db6b054-8113-4de6-8a2a-c5b0d9ecf534',
	'tbguardians-cantv-2017-08-07-event-1', 'tbguardians-cantv-2017-08-07-event-2', 'tbguardians-cantv-2017-08-07-event-3',
	'tbguardians-cantv-2017-08-07-source-1', 'tbguardians-cantv-2017-08-07-source-2', 'tbguardians-cantv-2017-08-07-source-3',
	'tbguardians-cantv-2017-08-07-source-4', 'tbguardians-cantv-2017-08-07-source-5'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-037 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-cantv-2017-08-07') <> 6 THEN RAISE EXCEPTION 'batch-037 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-cantv-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-037 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-cantv-2017-08-07', '6afaf346-50a8-42b2-9419-0a5312c0cf29', '3db6b054-8113-4de6-8a2a-c5b0d9ecf534',
		'tbguardians-cantv-2017-08-07-event-1', 'tbguardians-cantv-2017-08-07-event-2', 'tbguardians-cantv-2017-08-07-event-3',
		'tbguardians-cantv-2017-08-07-source-1', 'tbguardians-cantv-2017-08-07-source-2', 'tbguardians-cantv-2017-08-07-source-3',
		'tbguardians-cantv-2017-08-07-source-4', 'tbguardians-cantv-2017-08-07-source-5'
	)) <> 0 THEN RAISE EXCEPTION 'batch-037 stale translations remain'; END IF;
END $$;

COMMIT;
