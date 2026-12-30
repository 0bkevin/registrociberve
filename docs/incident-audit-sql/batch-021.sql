\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'accion-solidaria-webattack-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-021 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'accion-solidaria-webattack-2017-03-09') <> 2 THEN
		RAISE EXCEPTION 'batch-021 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'accion-solidaria-webattack-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-021 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'accion-solidaria-webattack-2017-03-09',
		'audit-src-accion-solidaria-webattack-2017-03-09-1',
		'audit-src-accion-solidaria-webattack-2017-03-09-2',
		'6a4240c6-22ab-4318-9f75-90ad133cf4f5',
		'ac7d953a-85cf-4c0e-86a2-67dc0bb7f9f3',
		'audit-event-accion-solidaria-webattack-2017-03-09-1'
	)) <> 22 THEN
		RAISE EXCEPTION 'batch-021 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Medios alternativos y ONG sufrieron ataques cibernéticos',
	published_at = DATE '2017-03-15',
	published_at_raw = 'Visible metadata: 15 de marzo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, pasaje de Acción Solidaria y enlace al post exacto inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["Acción Solidaria salió del aire tras un ataque cibernético", "el reporte dice que perdió contenido publicado y seguía fuera de la red", "enlaza el post contemporáneo de Rafael Uzcátegui sobre la caída"]'::jsonb,
	traceability = '["Reporte de PROVEA sobre otra ONG, no declaración oficial de la víctima", "El mecanismo no se describe", "El post enlazado fue inspeccionado separadamente en navegador"]'::jsonb,
	uncertainty_explanation = 'La frase bajo la misma modalidad aparece junto al ataque de PROVEA, pero no identifica técnicamente DDoS ni una vía de explotación para Acción Solidaria.',
	relevance_explanation = 'Corroboración contemporánea y target-specific de indisponibilidad y pérdida reportada de contenido.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-accion-solidaria-webattack-2017-03-09-1';

UPDATE incident_evidence_sources
SET title = 'Informe 2017: Situación del derecho a la libertad de expresión',
	published_at = DATE '2018-05-02',
	published_at_raw = 'Visible page metadata: mayo 2, 2018',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, cronología y pasajes 605–608 inspeccionados',
	source_category = 'public_record', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["registra el ataque el jueves 9 de marzo", "dice que la página quedó sin contenido", "cita al director ejecutivo Feliciano Reyna sobre la imposibilidad de informar la distribución de medicamentos"]'::jsonb,
	traceability = '["Informe anual institucional de Espacio Público", "La cita del director de la víctima es primaria-adjacent", "La nota remite al informe contemporáneo de IPYS"]'::jsonb,
	uncertainty_explanation = 'No publica logs, peritaje, duración exacta, vector o atribución. La relación política sugerida por otro entrevistado es una hipótesis, no identificación del operador.',
	relevance_explanation = 'Corroboración institucional del resultado y del impacto informativo, con una declaración del director de la víctima.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-accion-solidaria-webattack-2017-03-09-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-accion-solidaria-x-fanzinero-839981339155824642',
	'accion-solidaria-webattack-2017-03-09', 3,
	'https://x.com/fanzinero/status/839981339155824642',
	'@fanzinero: atacan el sitio de @AccionSolidaria y logran ponerlo fuera de servicio',
	'Rafael Uzcátegui (@fanzinero)', DATE '2017-03-09',
	'X snowflake: 2017-03-09 23:28:52 UTC; visible post date March 9, 2017',
	transaction_timestamp(),
	'2026-08-31 UTC: exact status opened in T3 collaborative browser; complete post text and account visible in X page title',
	'social_media', 'corroborating', 'high',
	'["the PROVEA coordinator reported that Acción Solidaria’s website was attacked and put out of service"]'::jsonb,
	'["Exact status ID and author account visibly inspected", "Contemporaneous informed third-party report, not the victim account", "Text is linked by PROVEA and Caracas Chronicles"]'::jsonb,
	'The post provides no mechanism, duration, content-loss detail, operator or data claim.',
	'Earliest exact public post recovered for target-specific outage reporting.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-accion-solidaria-caracaschron-2017-03-12',
	'accion-solidaria-webattack-2017-03-09', 4,
	'https://www.caracaschronicles.com/2017/03/12/ddosgemony-civil-society-websites-attack/',
	'DDoSgemony: Civil Society Websites Under Attack',
	'Caracas Chronicles', DATE '2017-03-12',
	'Visible metadata: March 12, 2017', transaction_timestamp(),
	'2026-08-31 UTC: live article, target-specific paragraph and linked exact post inspected',
	'media_report', 'corroborating', 'high',
	'["reports that Acción Solidaria was taken down", "quotes Rafael Uzcátegui saying the site was emptied of its content and later taken down", "frames the event as a new information-blocking pattern"]'::jsonb,
	'["Contemporaneous outlet with an interview", "Target detail is attributed to the PROVEA coordinator", "The article title does not establish DDoS against every named target"]'::jsonb,
	'No technical artifact or victim forensic report is published. Political-campaign explanations remain source hypotheses.',
	'Strong contemporaneous corroboration of content loss followed by outage, with explicit source attribution.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-accion-solidaria-joint-letter-2017-03-21',
	'accion-solidaria-webattack-2017-03-09', 5,
	'https://transparenciave.org/wp-content/uploads/2017/03/Carta-democratica-y-ataques-a-ONG-y-defensores.pdf',
	'Ataques y descalificaciones contra ONG y defensores que solicitaron reactivar la Carta Democrática',
	'Organizaciones venezolanas de derechos humanos / Transparencia Venezuela',
	DATE '2017-03-21', 'Documento fechado Caracas, 21 de marzo de 2017',
	transaction_timestamp(), '2026-08-31 UTC: PDF completo y párrafos 10–12 inspeccionados',
	'public_record', 'primary', 'high',
	'["registra ataques contra Provea y Acción Solidaria el 9 de marzo", "dice que Acción Solidaria mantuvo su página en mantenimiento para recuperar contenido y reforzar seguridad", "el mantenimiento continuaba al redactarse el documento"]'::jsonb,
	'["Declaración conjunta contemporánea del sector afectado", "No publica telemetría ni individualiza un autor", "Su afirmación de origen desde Venezuela no identifica un operador"]'::jsonb,
	'No permite verificar técnicamente el origen, vector, duración exacta o causa política.',
	'Fuente contemporánea de alto valor sobre recuperación prolongada y alcance público del incidente.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-accion-solidaria-redesayuda-2017',
	'accion-solidaria-webattack-2017-03-09', 6,
	'https://redesayuda.org/wp-content/uploads/2018/03/Informe_Redes_Ayuda_2017_ESPAN%CC%83OL-.pdf',
	'Informe Público Anual 2017', 'RedesAyuda', DATE '2018-03-01',
	'Visible file path and report year; month-level publication precision', transaction_timestamp(),
	'2026-08-31 UTC: PDF completo, páginas 36–37 y nota 48 inspeccionados',
	'security_research', 'corroborating', 'medium',
	'["says initial errors began March 8 and the attack worsened March 9", "reports loss of published content and maintenance to recover it", "labels the event DDoS while citing the historical IPYS alert"]'::jsonb,
	'["Retrospective digital-rights report", "Its target facts derive from the unavailable current IPYS page", "The DDoS label conflicts with the CIDH/OEA target-specific grouping"]'::jsonb,
	'No telemetry is published to validate DDoS, and the exact start date is not independently corroborated by the contemporaneous post.',
	'Useful corroboration of the two-day chronology and recovery claim; DDoS is retained only as a documented secondary label.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-accion-solidaria-iachr-rele2017',
	'accion-solidaria-webattack-2017-03-09', 7,
	'https://www.oas.org/es/cidh/docs/anual/2017/docs/anexorele.pdf',
	'Informe Anual 2017 de la Relatoría Especial para la Libertad de Expresión',
	'Comisión Interamericana de Derechos Humanos / OEA', DATE '2017-12-31',
	'OEA/Ser.L/V/II. Doc. 210/17, 31 de diciembre de 2017', transaction_timestamp(),
	'2026-08-31 UTC: PDF oficial, párrafo 1278 y nota 1999 inspeccionados',
	'public_record', 'contradiction', 'high',
	'["paragraph 1278 lists Acción Solidaria among sites reporting attacks based on other vulnerabilities", "footnote 1999 cites IPYS and NTN24 target-specific reports", "the report distinguishes it from the named DDoS victims"]'::jsonb,
	'["Authoritative institutional retrospective classification", "Secondary synthesis based on contemporaneous reports", "Does not identify the other vulnerability"]'::jsonb,
	'It corroborates an attack report but provides no forensics and does not name the exact vector.',
	'Authoritative scope control against converting a later DDoS label into a confirmed target-specific technique.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Acción Solidaria reportó pérdida de contenido y mantuvo su portal en recuperación tras un ataque web (marzo de 2017)',
	description = 'Acción Solidaria y organizaciones cercanas reportaron que su portal sufrió un ataque alrededor del 8–9 de marzo de 2017. El post contemporáneo de Rafael Uzcátegui dijo el 9 de marzo que el sitio había sido puesto fuera de servicio; PROVEA, Caracas Chronicles y Espacio Público reportaron que quedó sin contenido, y el director Feliciano Reyna señaló que el incidente impidió informar a usuarios sobre distribución de medicamentos. Una declaración conjunta del 21 de marzo dijo que el portal continuaba en mantenimiento para recuperar contenido y reforzar seguridad. RedesAyuda describió retrospectivamente un DDoS desde el 8 de marzo, pero no publicó telemetría y la CIDH/OEA separó Acción Solidaria de los casos DDoS, ubicándola entre ataques basados en otras vulnerabilidades. Por ello se conserva un ataque web con pérdida reportada de contenido e indisponibilidad, sin técnica exacta, actor, duración completa ni evidencia de acceso o extracción de datos confidenciales.',
	updated_at = transaction_timestamp()
WHERE id = 'accion-solidaria-webattack-2017-03-09';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-03-08',
	publicly_reported_at = DATE '2017-03-09',
	official_statement_date = DATE '2017-03-09',
	primary_timeline_date = DATE '2017-03-09',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'accion-solidaria-webattack-2017-03-09';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_with_public_content_loss',
	confidence_level = 'high',
	rationale = 'Múltiples fuentes target-specific, incluida una cita del director de la víctima, documentan que el portal quedó sin contenido y fuera de servicio. RedesAyuda lo llamó DDoS retrospectivamente, pero no publicó telemetría y la CIDH/OEA lo agrupó entre otras vulnerabilidades; el mecanismo permanece indeterminado.',
	source_id = 'audit-src-accion-solidaria-webattack-2017-03-09-2',
	updated_at = transaction_timestamp()
WHERE id = '6a4240c6-22ab-4318-9f75-90ad133cf4f5';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'Ataque reportado contra el portal público que produjo pérdida de contenido e indisponibilidad. No se publicó la vulnerabilidad, petición, exploit o acceso inicial; DDoS no se confirma para este objetivo.',
	confidence_level = 'medium',
	source_id = 'audit-src-accion-solidaria-webattack-2017-03-09-2',
	updated_at = transaction_timestamp()
WHERE id = 'ac7d953a-85cf-4c0e-86a2-67dc0bb7f9f3';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["portal web público accionsolidaria.info", "contenido público del portal"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'El portal público quedó sin contenido y fuera de servicio, impidiendo publicar información sobre distribución de medicamentos. El 21 de marzo seguía en mantenimiento para recuperar contenido y reforzar seguridad. La duración total y el grado de recuperación no son públicos. No se reportó acceso o extracción de información confidencial.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = false,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'accion-solidaria-webattack-2017-03-09';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'destructive_loss', recoverability = 'supplemented',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La pérdida reportada de contenido y el mantenimiento prolongado afectaron la difusión de información de salud de una ONG, pero el alcance público demostrado se limita al portal y no hay evidencia de exposición de datos, perjuicio financiero o interrupción de atención clínica.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'accion-solidaria-webattack-2017-03-09';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-03-09',
	event_date_raw = 'Post exacto 839981339155824642 y fuentes contemporáneas: 9 de marzo de 2017',
	event_type = 'disclosure',
	description = 'Rafael Uzcátegui informó que el portal de Acción Solidaria había sido atacado y puesto fuera de servicio; reportes posteriores documentaron pérdida de contenido y mantenimiento para recuperarlo.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-accion-solidaria-webattack-2017-03-09-1';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador. La relación sugerida por defensores con hostigamiento político previo y la afirmación de origen desde Venezuela no constituyen atribución técnica.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'accion-solidaria-webattack-2017-03-09';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://espaciopublico.ong/informe-2017-situacion-del-derecho-a-la-libertad-de-expresion-html/',
	missing_evidence_items = '["logs, telemetría o peritaje técnico", "vulnerabilidad o ruta de acceso inicial", "respaldo técnico del rótulo DDoS", "fecha y alcance completos de restauración", "identidad o infraestructura verificable del operador", "informe forense sobre confidencialidad"]'::jsonb,
	conflicting_evidence_items = '["RedesAyuda llama DDoS al incidente mientras la CIDH/OEA lo clasifica entre otras vulnerabilidades", "RedesAyuda sitúa errores iniciales el 8 de marzo; el post exacto y varias fuentes ubican el reporte principal el 9", "pérdida de contenido público no demuestra extracción o destrucción de bases de datos internas"]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y cinco fuentes añadidas fueron inspeccionadas y documentadas individualmente.", "PROVEA es corroboración sobre otra ONG y no una declaración oficial de Acción Solidaria.", "Espacio Público cita al director Feliciano Reyna y es la fuente más fuerte para el impacto informativo.", "El post exacto de @fanzinero 839981339155824642 fue abierto en el navegador T3; sustenta el reporte de caída, no el mecanismo.", "Caracas Chronicles conserva una entrevista con Rafael Uzcátegui y no prueba DDoS pese al título de campaña.", "La declaración conjunta del 21 de marzo muestra que la recuperación seguía abierta, sin permitir calcular horas exactas.", "RedesAyuda deriva de una página histórica de IPYS ahora no recuperada y su rótulo DDoS queda como afirmación secundaria.", "La CIDH/OEA separa Acción Solidaria de los objetivos DDoS y la ubica entre otras vulnerabilidades.", "No hay otro registro de Acción Solidaria en el inventario de 360 incidentes."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_027_accion_solidaria',
	updated_at = transaction_timestamp()
WHERE incident_id = 'accion-solidaria-webattack-2017-03-09';

DELETE FROM record_translations
WHERE record_id IN (
	'accion-solidaria-webattack-2017-03-09',
	'audit-src-accion-solidaria-webattack-2017-03-09-1',
	'audit-src-accion-solidaria-webattack-2017-03-09-2',
	'6a4240c6-22ab-4318-9f75-90ad133cf4f5',
	'ac7d953a-85cf-4c0e-86a2-67dc0bb7f9f3',
	'audit-event-accion-solidaria-webattack-2017-03-09-1'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-021 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='accion-solidaria-webattack-2017-03-09') <> 7 THEN RAISE EXCEPTION 'batch-021 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'accion-solidaria-webattack-2017-03-09',
		'audit-src-accion-solidaria-webattack-2017-03-09-1',
		'audit-src-accion-solidaria-webattack-2017-03-09-2',
		'6a4240c6-22ab-4318-9f75-90ad133cf4f5',
		'ac7d953a-85cf-4c0e-86a2-67dc0bb7f9f3',
		'audit-event-accion-solidaria-webattack-2017-03-09-1'
	)) <> 0 THEN RAISE EXCEPTION 'batch-021 stale translations remain'; END IF;
END $$;

COMMIT;
