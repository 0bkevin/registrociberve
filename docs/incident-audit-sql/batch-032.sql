\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-vtv-2017-07-31') <> 1 THEN RAISE EXCEPTION 'batch-032 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-vtv-2017-07-31') <> 5 THEN RAISE EXCEPTION 'batch-032 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-vtv-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-032 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-vtv-2017-07-31', '73f279e4-a454-44c2-ad6a-c0880bc3102a', 'e9190af6-de71-4e58-b7cf-66a1cac2f6f2',
		'tbguardians-vtv-2017-07-31-event-1', 'tbguardians-vtv-2017-07-31-event-2', 'tbguardians-vtv-2017-07-31-event-3',
		'tbguardians-vtv-2017-07-31-source-1', 'tbguardians-vtv-2017-07-31-source-2', 'tbguardians-vtv-2017-07-31-source-3',
		'tbguardians-vtv-2017-07-31-source-4', 'tbguardians-vtv-2017-07-31-source-5'
	)) <> 59 THEN RAISE EXCEPTION 'batch-032 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Este es el mensaje del grupo que hackeó al CNE en Venezuela',
	publisher_name='WRAL / CNN Español', published_at=DATE '2017-07-31',
	published_at_raw='Publicado 2017-07-31 17:51:12 UTC según metadatos de WRAL',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron y examinaron la página renderizada completa',
	source_category='media_report', evidence_purpose='primary', confidence_level='high', language='es',
	supported_claims='["CNN informó que The Binary Guardians incluyó VTV entre sus objetivos", "CNN comprobó que el portal de VTV seguía fuera de servicio hacia las 11:00 hora local mientras otros sitios funcionaban", "el artículo reproduce la reclamación VTV.GOB.VE DOWN de la cuenta del actor"]'::jsonb,
	traceability='["Republicación de CNN Español en WRAL", "Observación periodística target-specific de disponibilidad", "No ofrece captura del portal VTV, telemetría, método o confirmación de la entidad"]'::jsonb,
	uncertainty_explanation='La observación sostiene indisponibilidad temporal del portal; no demuestra que el actor causara la caída ni permite inferir desfiguración, redirección DNS, intrusión interna o afectación de la señal televisiva.',
	relevance_explanation='Fuente más fuerte: combina la reclamación atribuida al actor con una comprobación independiente de que el portal de VTV estaba fuera de servicio hacia las 11:00.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-source-1';

UPDATE incident_evidence_sources
SET title='Vulneran sitios web del gobierno tras anuncio de participación en la elección de los constituyentistas',
	publisher_name='Espacio Público / Fátima Arévalo', published_at=DATE '2017-07-31',
	published_at_raw='Publicado 2017-07-31 20:54:58 UTC; modificado 2019-09-16 15:32:09 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron el cuerpo y los metadatos de la página renderizada',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["nombra Venezolana de Televisión entre los sitios que la cuenta de The Binary Guardians fue listando como vulnerados", "dice que a las 16:00 solo Comunas y PNB continuaban caídos, por lo que VTV ya no figuraba entre los portales todavía caídos"]'::jsonb,
	traceability='["Monitoreo contemporáneo de una organización venezolana de derechos digitales", "No enlaza una publicación exacta para VTV ni aporta captura o técnica target-specific"]'::jsonb,
	uncertainty_explanation='Corrobora la inclusión pública de VTV y es compatible con recuperación durante el día, pero no prueba el mecanismo ni una intrusión.',
	relevance_explanation='Corrobora la reclamación target-specific y aporta contexto de recuperación sin convertir la lista del actor en evidencia forense.',
	archived_url='http://web.archive.org/web/20170802234753/http://espaciopublico.ong:80/vulneran-web-gobierno-tras-anuncio-eleccion-anc/', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-source-2';

UPDATE incident_evidence_sources
SET title='La resistencia online en Venezuela: hackers bloquean principales sitios web del régimen',
	publisher_name='PanAm Post / Sabrina Martín', published_at=DATE '2017-07-31',
	published_at_raw='2017-07-31 15:51:12 UTC según metadatos recuperados',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna encontró Cloudflare e inspeccionó una copia textual; raíz renderizó el bloqueo HTTP 403 e inspeccionó el cuerpo mediante el espejo textual de Jina',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["nombra expresamente VTV.gob.ve entre portales descritos como hackeados o inaccesibles", "describe de forma general que al entrar a los portales aparecía servidor suspendido", "incrusta el estado de Ghostbar 891996363097026560, actualmente no disponible"]'::jsonb,
	traceability='["Publicación contemporánea", "El texto no distingue qué objetivo exhibía cada condición", "La copia textual es acceso alternativo al mismo artículo y no corroboración independiente"]'::jsonb,
	uncertainty_explanation='Sostiene que la alegación sobre VTV fue publicada, pero no demuestra por sí solo causa, método, duración o contenido alterado.',
	relevance_explanation='Corroboración contemporánea de la mención target-specific, subordinada a la observación de disponibilidad de CNN.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-source-3';

UPDATE incident_evidence_sources
SET title='Hackean sitio del órgano electoral de Venezuela tras Constituyente', publisher_name='HispanTV',
	published_at=DATE '2017-07-31', published_at_raw='Página visible: lunes 31 de julio de 2017 16:21; zona horaria no declarada',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron y examinaron la página renderizada completa',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["dice, citando a Cuba Debate, que The Binary Guardians informó un ataque exitoso al portal de VTV", "informa que CNE y VTV habían vuelto a funcionar con normalidad"]'::jsonb,
	traceability='["Fuente secundaria derivada de Cuba Debate", "No enlaza un estado exacto ni aporta captura de VTV", "La normalización es compatible con el límite temporal informado por Espacio Público"]'::jsonb,
	uncertainty_explanation='Corrobora que la reclamación y la posterior recuperación fueron reportadas, no que la causa o el método fueran verificados.',
	relevance_explanation='Corroboración secundaria de la reclamación contra VTV y de su restauración el mismo día.',
	archived_url='http://web.archive.org/web/20170802234303/http://www.hispantv.com:80/noticias/venezuela/349076/hackean-consejo-electoral-asamblea-constituyente', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-source-4';

UPDATE incident_evidence_sources
SET title='Venezuela: Freedom on the Net 2018', publisher_name='Freedom House',
	published_at=NULL,
	published_at_raw='Periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; la página actual no ofrece una fecha original inequívoca',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron el informe y el pasaje completo sobre The Binary Guardians',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='en',
	supported_claims='["informa que la campaña de The Binary Guardians afectó al menos 40 sitios gubernamentales", "nombra CNE, TSJ, SAIME, CICPC, PNB, Ejército y Armada", "no menciona VTV ni vtv.gob.ve"]'::jsonb,
	traceability='["Informe institucional retrospectivo", "Cita fuentes de campaña y CNE", "No aporta evidencia target-specific para VTV"]'::jsonb,
	uncertainty_explanation='El total y los ejemplos de una campaña no prueban por sí mismos un incidente contra VTV.',
	relevance_explanation='Contexto de alta calidad para la campaña general; no corroboración target-specific.',
	archived_url='http://web.archive.org/web/20200330051634/https://freedomhouse.org/country/venezuela/freedom-net/2018', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-source-5';

UPDATE incidents
SET title='CNN comprobó que el portal de VTV estaba fuera de servicio durante una campaña reclamada por The Binary Guardians (31 de julio de 2017)',
	description='El 31 de julio de 2017, The Binary Guardians publicó que VTV.GOB.VE estaba caído y medios incluyeron al canal estatal entre los objetivos de una campaña contra portales gubernamentales. CNN informó que comprobó que el portal de VTV seguía fuera de servicio hacia las 11:00 hora local, mientras otros sitios ya funcionaban. Espacio Público indicó que a las 16:00 solo otros dos portales continuaban caídos, e HispanTV informó que VTV había vuelto a funcionar. No se halló una captura directa del portal, telemetría o evidencia técnica que establezca que el actor causó la caída, ni prueba de desfiguración, redirección DNS, acceso interno, afectación a la señal televisiva o exposición de datos. Se conserva como una indisponibilidad temporal observada en el contexto de una reclamación del actor.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-07-31', attacker_claimed_at=DATE '2017-07-31',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2017-07-31',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31';

UPDATE incident_victims
SET criticality='important', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31' AND victim_id='hN2tZGXVItQW4XikNPQ9d';

UPDATE incident_classifications
SET category='availability', subcategory='website_outage_or_take_down', confidence_level='high',
	rationale='CNN comprobó que el portal de VTV seguía fuera de servicio hacia las 11:00 hora local y otras fuentes informaron su recuperación posterior. No existe evidencia target-specific para clasificar una desfiguración, redirección DNS o DDoS.',
	source_id='tbguardians-vtv-2017-07-31-source-1', updated_at=transaction_timestamp()
WHERE id='73f279e4-a454-44c2-ad6a-c0880bc3102a';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='Se observó indisponibilidad del portal público, pero no se publicaron indicadores que permitan distinguir entre desfiguración, redirección, denegación de servicio, fallo operativo u otra causa.',
	confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='e9190af6-de71-4e58-b7cf-66a1cac2f6f2';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal web público vtv.gob.ve"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='CNN observó indisponibilidad temporal del portal web público de VTV y fuentes posteriores informaron recuperación el mismo día. No se estableció duración continua, causa, alteración de contenido, redirección DNS, acceso interno, afectación de la señal televisiva ni impacto en datos.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true, data_impacted=NULL,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31';

UPDATE incident_severity_assessments
SET severity_level='medium', functional_impact='degraded_non_critical', information_impact='none', recoverability='regular',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='Un portal estatal de medios estuvo temporalmente fuera de servicio en un contexto electoral y volvió a funcionar el mismo día. No se probó afectación de la señal, servicio crítico, datos, sistemas internos o impacto prolongado.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31';

UPDATE incident_attackers
SET incident_role='claimed_actor', attribution_confidence='medium', attribution_basis='actor_claim',
	claim_source_id='tbguardians-vtv-2017-07-31-source-1',
	observed_summary='The Binary Guardians publicó una reclamación VTV.GOB.VE DOWN reproducida por CNN/WRAL. La coincidencia temporal con la indisponibilidad observada respalda una atribución reclamada de confianza media, no una atribución forense de causalidad.',
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Estado 891974719053983745 publicado 10:51:59 UTC; CNN sitúa actividad previa durante la madrugada local',
	event_type='claim',
	description='La cuenta de The Binary Guardians publicó que VTV.GOB.VE estaba caído; la reclamación no demuestra por sí sola la causa.', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='CNN comprobó el estado hacia las 11:00 hora de Venezuela', event_type='discovery',
	description='CNN comprobó que el portal de VTV seguía fuera de servicio mientras otros sitios gubernamentales ya funcionaban.', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Espacio Público observó recuperación antes de las 16:00; HispanTV también informó normalización', event_type='remediation',
	description='Fuentes contemporáneas informaron que VTV había vuelto a funcionar el mismo día; no se estableció una duración continua exacta.', updated_at=transaction_timestamp()
WHERE id='tbguardians-vtv-2017-07-31-event-3';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://www.wral.com/archive/16851590/',
	missing_evidence_items='["captura o archivo contemporáneo del portal VTV durante la indisponibilidad", "confirmación directa de VTV", "telemetría o indicadores que establezcan causa y vector", "mediciones suficientes para calcular duración continua", "evidencia de desfiguración, redirección DNS, acceso interno, señal televisiva o datos"]'::jsonb,
	conflicting_evidence_items='["Espacio Público e HispanTV indican que el portal se recuperó el mismo día, por lo que no debe inferirse una interrupción prolongada", "Freedom House corrobora la campaña general pero no menciona VTV"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado las cinco fuentes almacenadas; la raíz renderizó e inspeccionó cada página y sus afirmaciones target-specific.", "La raíz abrió en navegador renderizado el estado target-specific 891974719053983745: mostró @TBGuardians, el texto VTV.GOB.VE DOWN, y 31 de julio de 2017 a las 10:51 UTC. Se verificó como reclamación, no como prueba de causalidad, y no se añadió como fila porque no fue una fuente adjunta revisada separadamente por el propietario.", "Propietario y raíz abrieron el estado de Ghostbar 891996363097026560 incrustado por PanAm Post: el post exacto renderiza Not found.", "La raíz renderizó además los estados 891965775463841792, 891959507391098880 y 891995297479405568 como contexto de campaña; 891964460239335426 renderizó Not found y 891970579972149249 se refiere solo al CNE.", "No existe duplicado: QiWTnt3SIbbREle1aoa5r es una reclamación distinta de 2024 contra la misma entidad."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_038_vtv_july31', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-vtv-2017-07-31';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-vtv-2017-07-31', '73f279e4-a454-44c2-ad6a-c0880bc3102a', 'e9190af6-de71-4e58-b7cf-66a1cac2f6f2',
	'tbguardians-vtv-2017-07-31-event-1', 'tbguardians-vtv-2017-07-31-event-2', 'tbguardians-vtv-2017-07-31-event-3',
	'tbguardians-vtv-2017-07-31-source-1', 'tbguardians-vtv-2017-07-31-source-2', 'tbguardians-vtv-2017-07-31-source-3',
	'tbguardians-vtv-2017-07-31-source-4', 'tbguardians-vtv-2017-07-31-source-5'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-032 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-vtv-2017-07-31') <> 5 THEN RAISE EXCEPTION 'batch-032 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-vtv-2017-07-31') <> 3 THEN RAISE EXCEPTION 'batch-032 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-vtv-2017-07-31', '73f279e4-a454-44c2-ad6a-c0880bc3102a', 'e9190af6-de71-4e58-b7cf-66a1cac2f6f2',
		'tbguardians-vtv-2017-07-31-event-1', 'tbguardians-vtv-2017-07-31-event-2', 'tbguardians-vtv-2017-07-31-event-3',
		'tbguardians-vtv-2017-07-31-source-1', 'tbguardians-vtv-2017-07-31-source-2', 'tbguardians-vtv-2017-07-31-source-3',
		'tbguardians-vtv-2017-07-31-source-4', 'tbguardians-vtv-2017-07-31-source-5'
	)) <> 0 THEN RAISE EXCEPTION 'batch-032 stale translations remain'; END IF;
END $$;

COMMIT;
