\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-armada-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-034 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-armada-2017-08-07') <> 5 THEN RAISE EXCEPTION 'batch-034 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-armada-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-034 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-armada-2017-08-07', 'f285e2fb-a3f9-4eb0-beb5-75d744c325d5', '0e619f21-be82-4a27-b734-99116caa4f87',
		'tbguardians-armada-2017-08-07-event-1', 'tbguardians-armada-2017-08-07-event-2', 'tbguardians-armada-2017-08-07-event-3',
		'tbguardians-armada-2017-08-07-source-1', 'tbguardians-armada-2017-08-07-source-2', 'tbguardians-armada-2017-08-07-source-3',
		'tbguardians-armada-2017-08-07-source-4', 'tbguardians-armada-2017-08-07-source-5'
	)) <> 75 THEN RAISE EXCEPTION 'batch-034 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo completo y sus tres estados incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["incluye a la Armada en una lista de al menos 25 páginas consideradas víctimas de la campaña", "atribuye la campaña a The Binary Guardians", "distingue entre páginas pirateadas, páginas que no cargaban y páginas ya recuperadas sin precisar el estado de Armada"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo", "Declara información de EFE y también atribuye un recuento a El Pitazo", "Los estados incrustados de @TBGuardians y @AsambleaVE no nombran a Armada"]'::jsonb,
	uncertainty_explanation='Nombra a Armada como víctima, pero no aporta una captura, prueba técnica, confirmación de la Armada ni observación target-specific de contenido o disponibilidad.',
	relevance_explanation='Corrobora que Armada fue incluida públicamente en la campaña; no prueba por sí sola la modalidad o impacto concreto del objetivo.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron el artículo en navegador renderizado; la raíz verificó los dos dominios de Armada en la lista',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://www.armada.mil.ve y http://armada.mil.ve en su lista parcial", "afirma que la mayoría de las páginas fueron recuperadas por la tarde sin individualizar Armada"]'::jsonb,
	traceability='["Fuente técnica/editorial secundaria contemporánea", "La lista target-specific no contiene captura o artefacto del portal de Armada", "La afirmación de que todos los objetivos eran .com.ve contradice la propia lista .gob.ve y .mil.ve"]'::jsonb,
	uncertainty_explanation='La inclusión de los dominios sustenta el reporte de objetivo, pero no verifica el contenido alterado, el método, una caída o la recuperación de Armada.',
	relevance_explanation='Es la fuente almacenada más explícita para vincular los dominios armada.mil.ve con la campaña, con las limitaciones señaladas.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title='“Hackean” webs de poderes públicos en Venezuela y llaman a protestar', publisher_name='EFE / El Economista',
	published_at=DATE '2017-08-07', published_at_raw='Fecha y hora visibles: 7 de agosto de 2017, 13:56 HS; zona horaria no especificada',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna inspeccionó el contenido recuperado y raíz abrió el artículo completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["nombra la Armada entre los sitios de cuerpos de seguridad que corrieron la misma suerte en la campaña", "atribuye la campaña a The Binary Guardians", "EFE dice haber constatado que la mayoría de las páginas fueron pirateadas, mientras otras no cargaban, sin identificar el estado exacto de Armada"]'::jsonb,
	traceability='["Cable contemporáneo de EFE republicado por El Economista", "La comprobación se expresa a nivel del conjunto y no como observación individual de Armada"]'::jsonb,
	uncertainty_explanation='Fuente sólida para la inclusión de Armada en el evento, pero insuficiente para afirmar qué contenido cambió o si su portal estuvo fuera de línea.',
	relevance_explanation='Sustenta la existencia del reporte target-specific y el contexto de campaña con atribución, no un hallazgo forense.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title='Un ciberataque en protesta contra el gobierno de Maduro afecta al menos a 40 instituciones de Venezuela', publisher_name='BBC Mundo / Los Angeles Times',
	published_at=DATE '2017-08-08', published_at_raw='Publicado por Los Angeles Times el 8 de agosto de 2017 a las 6:46 a. m. PT; texto acreditado a BBC Mundo',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["nombra la Armada entre los sitios atacados el lunes 7 de agosto", "atribuye a un integrante de The Binary Guardians la cifra aproximada de 40 páginas", "BBC comprobó recuperación o indisponibilidad de otros portales, pero no informa el estado específico de Armada"]'::jsonb,
	traceability='["Reporte contemporáneo de BBC Mundo republicado por Los Angeles Times", "La evidencia target-specific es la inclusión nominal; las observaciones de disponibilidad corresponden a Cencoex y PNB"]'::jsonb,
	uncertainty_explanation='No aporta captura, declaración de la Armada o detalles técnicos del supuesto ataque contra este dominio.',
	relevance_explanation='Corroboración periodística fuerte de que la Armada fue reportada como objetivo, con límites explícitos sobre impacto y método.',
	archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET title='Venezuela: Freedom on the Net 2018', publisher_name='Freedom House',
	published_at=NULL, published_at_raw='Periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; la página nacional no ofrece una fecha original inequívoca',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron el pasaje técnico y su nota de referencia',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='en',
	supported_claims='["resume una campaña coordinada por The Binary Guardians contra al menos 40 sitios gubernamentales", "incluye Navy/Armada entre los organismos de seguridad afectados", "no aporta artefacto o estado target-specific de armada.mil.ve"]'::jsonb,
	traceability='["Informe institucional retrospectivo", "La nota del pasaje remite a cobertura de BBC", "Corroboración derivada, no evidencia técnica independiente por dominio"]'::jsonb,
	uncertainty_explanation='Confirma el reporte retrospectivo de la Armada dentro de la campaña, no el método, contenido, disponibilidad o recuperación del objetivo.',
	relevance_explanation='Contexto institucional de alta calidad que respalda inclusión y atribución de campaña, con dependencia editorial declarada.',
	archived_url='http://web.archive.org/web/20200330051634/https://freedomhouse.org/country/venezuela/freedom-net/2018', updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-source-5';

UPDATE incidents
SET title='Fuentes contemporáneas incluyeron el portal de la Armada Bolivariana en la campaña de The Binary Guardians del 7 de agosto de 2017',
	description='El 7 de agosto de 2017, EFE/El Economista, El Pitazo, IT Projects y posteriormente BBC Mundo y Freedom House incluyeron a la Armada Bolivariana o armada.mil.ve entre los objetivos reportados de la campaña de The Binary Guardians. IT Projects caracteriza la campaña general como defacement y enumera ambos formatos del dominio de Armada. Sin embargo, ninguna fuente almacenada aporta una captura o archivo target-specific, confirmación oficial de la Armada, evidencia forense, contenido alterado verificable o una observación individual de indisponibilidad. Los tres estados de X incrustados e inspeccionados confirman la campaña general o el caso separado de la Asamblea Nacional, pero no nombran a Armada. No hay evidencia de acceso a sistemas navales internos, exfiltración o exposición de datos.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2017-08-07',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-armada-2017-08-07';

UPDATE incident_classifications
SET category='information_content_security', subcategory='website_defacement', confidence_level='medium',
	rationale='Varias fuentes incluyen a Armada en la campaña y una lista técnica enumera armada.mil.ve dentro de una campaña general de defacement. No existe artefacto target-specific que permita confirmar contenido alterado, DNS/redirección o método.',
	source_id='tbguardians-armada-2017-08-07-source-2', updated_at=transaction_timestamp()
WHERE id='f285e2fb-a3f9-4eb0-beb5-75d744c325d5';

UPDATE incident_vectors
SET vector='web',
	vector_detail='La superficie reportada fue el portal público armada.mil.ve; las fuentes no revelan método de acceso inicial, vulnerabilidad, credenciales, DNS o infraestructura comprometida.',
	confidence_level='medium', source_id='tbguardians-armada-2017-08-07-source-2', updated_at=transaction_timestamp()
WHERE id='0e619f21-be82-4a27-b734-99116caa4f87';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal web público armada.mil.ve"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='Fuentes públicas reportaron el portal de Armada dentro de una campaña de alteración de sitios. La inclusión sostiene un impacto de integridad pública reportado con confianza media, pero no se conserva evidencia target-specific del contenido. No se documentan indisponibilidad individual, duración, acceso interno, exposición de datos, personas o pérdida financiera.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=true, availability_impacted=NULL, data_impacted=true,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-armada-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='minimal', information_impact='integrity_loss', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='Reporte de alteración de un portal público dentro de una campaña; no hay prueba target-specific de indisponibilidad, sistemas internos, datos, personas o servicio militar crítico.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-armada-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Fecha común del reporte y de la campaña; hora target-specific desconocida', event_type='claim',
	description='Fuentes contemporáneas incluyeron a Armada/armada.mil.ve entre los objetivos atribuidos a The Binary Guardians; no se conserva prueba target-specific del estado del portal.', updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Estados 894602070535307264 y 894605236001787905, publicados 16:52:09 y 17:04:43 UTC', event_type='claim',
	description='@TBGuardians publicó mensajes sobre la campaña general y #ResistenciaEnLaRed. Ambos estados exactos fueron visibles, pero ninguno nombra a Armada.', updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='EFE, El Pitazo e IT Projects publicaron el 7 de agosto; BBC Mundo/Los Angeles Times el 8 de agosto', event_type='publication',
	description='Medios y una fuente técnica publicaron listas de alcance variable que nombran a Armada; las observaciones de contenido o disponibilidad no individualizan este objetivo.', updated_at=transaction_timestamp()
WHERE id='tbguardians-armada-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='medium', attribution_basis='actor_claim', claim_source_id='tbguardians-armada-2017-08-07-source-4',
	observed_summary='The Binary Guardians se atribuyó la campaña general y fuentes contemporáneas incluyeron Armada entre sus objetivos. No se encontró una reivindicación exacta del grupo que nombre a Armada ni artefacto target-specific; Operation David es contexto político, no coactor técnico.',
	updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-armada-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808',
	missing_evidence_items='["captura o archivo contemporáneo target-specific de armada.mil.ve", "declaración oficial de la Armada", "indicadores o método de acceso inicial", "observación individual de contenido, disponibilidad, duración y recuperación", "evidencia de acceso interno o exposición de datos"]'::jsonb,
	conflicting_evidence_items='["Los recuentos públicos varían entre al menos 25, más de 30 y aproximadamente 40 objetivos", "Las fuentes mezclan páginas pirateadas, páginas que no cargaban y páginas recuperadas sin precisar cuál condición correspondió a Armada", "IT Projects afirma erróneamente que todos los portales eran .com.ve aunque su lista contiene .gob.ve y .mil.ve"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado las cinco fuentes almacenadas; la raíz abrió e inspeccionó independientemente El Pitazo, IT Projects, EFE/El Economista, BBC Mundo/Los Angeles Times y Freedom House.", "Propietario y raíz abrieron en navegador renderizado los estados exactos 894602070535307264, 894605236001787905 y 894585636493066240; ninguno sostiene un ataque específico contra Armada.", "Las fuentes justifican conservar un reporte de campaña con confianza media, no afirmar compromiso interno, DNS, indisponibilidad o datos.", "La búsqueda global halló solo este incidente de Armada en 2017; los registros de 2022 y 2024 corresponden a eventos distintos. La reutilización de fuentes entre objetivos de la campaña no constituye duplicación de incidentes."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_040_armada_aug07', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-armada-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-armada-2017-08-07', 'f285e2fb-a3f9-4eb0-beb5-75d744c325d5', '0e619f21-be82-4a27-b734-99116caa4f87',
	'tbguardians-armada-2017-08-07-event-1', 'tbguardians-armada-2017-08-07-event-2', 'tbguardians-armada-2017-08-07-event-3',
	'tbguardians-armada-2017-08-07-source-1', 'tbguardians-armada-2017-08-07-source-2', 'tbguardians-armada-2017-08-07-source-3',
	'tbguardians-armada-2017-08-07-source-4', 'tbguardians-armada-2017-08-07-source-5'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-034 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-armada-2017-08-07') <> 5 THEN RAISE EXCEPTION 'batch-034 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-armada-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-034 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-armada-2017-08-07', 'f285e2fb-a3f9-4eb0-beb5-75d744c325d5', '0e619f21-be82-4a27-b734-99116caa4f87',
		'tbguardians-armada-2017-08-07-event-1', 'tbguardians-armada-2017-08-07-event-2', 'tbguardians-armada-2017-08-07-event-3',
		'tbguardians-armada-2017-08-07-source-1', 'tbguardians-armada-2017-08-07-source-2', 'tbguardians-armada-2017-08-07-source-3',
		'tbguardians-armada-2017-08-07-source-4', 'tbguardians-armada-2017-08-07-source-5'
	)) <> 0 THEN RAISE EXCEPTION 'batch-034 stale translations remain'; END IF;
END $$;

COMMIT;
