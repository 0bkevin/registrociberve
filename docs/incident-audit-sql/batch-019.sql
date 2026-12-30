\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'e4a8rYfSAQj2sNLYt3qey') <> 1 THEN
		RAISE EXCEPTION 'batch-019 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey') <> 8 THEN
		RAISE EXCEPTION 'batch-019 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey') <> 3 THEN
		RAISE EXCEPTION 'batch-019 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'e4a8rYfSAQj2sNLYt3qey',
		'eYcTf3Kt6SapodD8HMHIF', 'QhlW1EBcRD-k4n34_g_LY',
		'yMbVR2sB99Wjjpc3Vczhf', 'WPXygqI0fLxZCNZEV64wA',
		'j6PBSrfsJQuBuBp9ApSCv', 'WU3rjmrf7BAiMnmyIx11Y',
		'A8WymOilscpQ-Tvcm1Ctw', '02ga8bAKr1G5Wyif6iPyj',
		'2bf4c33a-6225-4240-a47c-b36530d4d4c6',
		'036dfb19-0887-44c8-94b8-7671266fe831',
		'HtmwtE9b8SB2OiF8tdw9h', '61BDx8U_k-jzjqO-N7uXp',
		'pigNAJefREnUyt3IkSpoL'
	)) <> 45 THEN
		RAISE EXCEPTION 'batch-019 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Venezuela: Alternative Chavista Website Aporrea Reports Cyber Attack',
	published_at = DATE '2017-02-23',
	published_at_raw = 'Visible metadata: February 23, 2017, 18:35 UTC; page updated September 22, 2023',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live page and full body inspected',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["Aporrea reported a prolonged DDoS that began February 16", "the site had been offline for almost a week", "the victim moved its server/data center and obtained network protection", "the victim reported apparent source traffic from several countries and suspected a political motive"]'::jsonb,
	traceability = '["Contemporaneous secondary report", "Substantive details are attributed to Aporrea and are not independent telemetry", "Does not state the 17 million packets-per-second figure"]'::jsonb,
	uncertainty_explanation = 'The page does not provide logs, packet captures, provider confirmation, or actor attribution. Apparent source countries do not identify an operator because DDoS traffic may be distributed, proxied, or spoofed.',
	relevance_explanation = 'Target-specific contemporaneous corroboration of the victim report, outage, response, and claimed DDoS; not independent technical validation.',
	updated_at = transaction_timestamp()
WHERE id = 'eYcTf3Kt6SapodD8HMHIF';

UPDATE incident_evidence_sources
SET title = '¿Por qué Aporrea estuvo fuera de servicio durante casi una semana?',
	published_at = DATE '2017-02-22',
	published_at_raw = 'Reproducción del comunicado de Aporrea fechado el 22 de febrero de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: URL exacta abrió una página de bloqueo del firewall; la reproducción histórica se contrastó con el comunicado vivo de Aporrea',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["reproduce el comunicado de Aporrea sobre un DDoS desde el 16 de febrero", "reproduce el dato de 17 millones de paquetes de red por segundo", "reproduce la caída de cinco días y la migración/protección para restablecer el portal"]'::jsonb,
	traceability = '["Copia derivada del comunicado de la víctima", "No es una corroboración independiente", "El texto se contrastó con la página oficial de Aporrea"]'::jsonb,
	uncertainty_explanation = 'La página actual no entregó el artículo a la raíz y no aporta peritaje, telemetría o atribución independientes.',
	relevance_explanation = 'Conserva una reproducción histórica del relato primario, pero la fuente oficial directa es preferible.',
	updated_at = transaction_timestamp()
WHERE id = 'QhlW1EBcRD-k4n34_g_LY';

UPDATE incident_evidence_sources
SET title = '¿Por qué Aporrea estuvo fuera de servicio durante casi una semana?',
	published_at = DATE '2017-02-22',
	published_at_raw = 'Visible: miércoles 22 de febrero de 2017, 13:02 VET',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página oficial viva y cuerpo completo inspeccionados en navegador; curl fue bloqueado por Cloudflare',
	source_category = 'official_statement', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["Aporrea informó que el ataque DDoS comenzó el jueves 16 de febrero", "dijo que el tráfico falso bloqueó a usuarios legítimos y alcanzó 17 millones de paquetes de red por segundo", "dijo que el portal permaneció fuera de línea cinco días", "el ataque seguía el 22 de febrero, pero el portal volvió tras mover el servidor/centro de datos y contratar protección"]'::jsonb,
	traceability = '["Comunicado directo de la víctima", "Los datos técnicos y la duración son afirmaciones de Aporrea sin telemetría pública independiente", "Dos publicaciones oficiales de @aporrea del 17 y 20 de febrero corroboran que el ataque y la restauración estaban en curso"]'::jsonb,
	uncertainty_explanation = 'La inferencia sobre una botnet o un servicio pagado y la motivación política son hipótesis de la víctima; no identifican al operador. La declaración de que el portal no almacena datos financieros o privados no equivale a una revisión forense de confidencialidad.',
	relevance_explanation = 'Fuente primaria principal para ocurrencia, técnica reportada, fecha, volumen, duración y respuesta.',
	updated_at = transaction_timestamp()
WHERE id = 'yMbVR2sB99Wjjpc3Vczhf';

UPDATE incident_evidence_sources
SET published_at = DATE '2017-03-12',
	published_at_raw = 'Visible metadata: March 12, 2017, 17:30 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live page, table row, citations and both embedded X posts inspected',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["its incident table records Aporrea from February 16 through February 22", "describes a complex DDoS against Aporrea", "links the official Aporrea statement as the target-specific basis"]'::jsonb,
	traceability = '["Independent campaign analysis but target-specific details derive from Aporrea", "Embedded CEV and Correo del Caroní posts concern different incidents"]'::jsonb,
	uncertainty_explanation = 'No independent telemetry is published. Its political context and campaign-level interpretation do not attribute this target-specific attack.',
	relevance_explanation = 'Useful structured corroboration of victim, date window, and reported DDoS, with explicit dependence on the primary statement.',
	updated_at = transaction_timestamp()
WHERE id = 'WPXygqI0fLxZCNZEV64wA';

UPDATE incident_evidence_sources
SET published_at = DATE '2017-02-25',
	published_at_raw = 'Apevex contemporaneous reproduction: 25 de febrero de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: direct page blocked by Cloudflare; exact alert title/claim revalidated through indexed text and a contemporaneous SIP/Apevex report artifact',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["IPYS registró que Aporrea reportó un DDoS desde el 16 de febrero", "el resumen preservado dice que el ataque impidió el acceso al portal", "la alerta reproduce información de la víctima"]'::jsonb,
	traceability = '["Alerta target-specific de una organización de libertad de prensa", "La página actual no fue accesible para inspección directa de la raíz", "Título y pasaje central preservados en resultados indexados y un informe contemporáneo"]'::jsonb,
	uncertainty_explanation = 'La fecha se apoya en una reproducción contemporánea. No se obtuvo el cuerpo actual completo ni telemetría independiente.',
	relevance_explanation = 'Corroboración institucional secundaria del reporte DDoS; se conservan explícitos sus límites de acceso y dependencia.',
	updated_at = transaction_timestamp()
WHERE id = 'j6PBSrfsJQuBuBp9ApSCv';

UPDATE incident_evidence_sources
SET title = 'Venezuela: Freedom on the Net 2017 Country Report',
	published_at = DATE '2017-11-14',
	published_at_raw = 'Freedom House: November 14, 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live report, Technical Attacks passage and footnote 163 inspected',
	source_category = 'security_research', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["Freedom House includes Aporrea among media attacked during the January-March 2017 wave", "footnote 163 cites Aporrea’s February 22 first-party statement directly", "the report records six DDoS attacks among ten IPYS cases but does not independently publish target telemetry"]'::jsonb,
	traceability = '["Institutional secondary report", "Target-specific citation points directly to the victim statement", "Earlier stored note incorrectly said the report did not document Aporrea"]'::jsonb,
	uncertainty_explanation = 'The report corroborates inclusion and points to the primary source, but does not independently validate the 17 Mpps measurement or attribution.',
	relevance_explanation = 'High-quality retrospective corroboration that specifically names Aporrea and cites the primary statement.',
	updated_at = transaction_timestamp()
WHERE id = 'WU3rjmrf7BAiMnmyIx11Y';

UPDATE incident_evidence_sources
SET published_at = DATE '2017-04-05',
	published_at_raw = 'Visible metadata: April 5, 2017, 17:38:27 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live page, full body and exact embedded El Pitazo X post inspected',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low', language = 'en',
	supported_claims = '["documents the March 2017 cyberattack wave against El Pitazo, Caraota Digital, Correo del Caroní and PROVEA", "does not mention Aporrea or the February incident"]'::jsonb,
	traceability = '["Sector context only", "Embedded ElPitazoTV status 839884598746234880 visibly concerns El Pitazo, not Aporrea"]'::jsonb,
	uncertainty_explanation = 'It does not corroborate this victim, date, duration, traffic volume, or response.',
	relevance_explanation = 'Retained as low-confidence context only; it supports no target-specific field.',
	updated_at = transaction_timestamp()
WHERE id = 'A8WymOilscpQ-Tvcm1Ctw';

UPDATE incident_evidence_sources
SET published_at = DATE '2023-05-09',
	published_at_raw = 'Visible metadata: May 9, 2023, 17:28 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live page, full body and all three embedded exact X posts inspected',
	source_category = 'media_report', evidence_purpose = 'contradiction',
	confidence_level = 'high', language = 'es',
	supported_claims = '["documenta un DDoS distinto contra Aporrea los días 7 y 8 de mayo de 2023", "los tres posts embebidos pertenecen al evento de 2023 y no corroboran febrero de 2017"]'::jsonb,
	traceability = '["Caso separado ya registrado como aporrea-ddos-2023-05-07", "Los posts 1655359953975250945, 1655516246488539141 y 1655658418605006851 fueron visibles en navegador"]'::jsonb,
	uncertainty_explanation = 'Las acusaciones políticas de Gonzalo Gómez en 2023 no están verificadas y no pueden trasladarse al incidente de 2017.',
	relevance_explanation = 'Contradicción de alcance: prueba que esta URL trata otro evento y evita una falsa corroboración o fusión de incidentes.',
	updated_at = transaction_timestamp()
WHERE id = '02ga8bAKr1G5Wyif6iPyj';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-aporrea-laiguana-feb2017', 'e4a8rYfSAQj2sNLYt3qey', 9,
	'https://www.laiguana.tv/articulos/48981-aporrea-ataque-informatico-sin-servicio/',
	'¿Qué pasa en el portal web Aporrea? Denuncian ataque informático (+tuits)',
	'La Iguana TV', DATE '2017-02-21', 'Visible: 21 de febrero de 2017',
	transaction_timestamp(), '2026-08-31 UTC: live article, full body and both exact embedded Aporrea posts inspected',
	'media_report', 'corroborating', 'high',
	'["Aporrea públicamente informó el 17 de febrero que los ataques continuaban y que trabajaba en restaurar el servicio", "el 20 de febrero Aporrea dijo que derribar el portal requería mucho dinero", "el artículo reportó que aporrea.org seguía sin funcionar"]'::jsonb,
	'["Contemporaneous media report preserving two first-party posts", "The article’s phrase about breached security protocols is the outlet’s characterization, not a technical finding", "Exact posts are separately attached as primary evidence"]'::jsonb,
	'No aporta telemetría ni identifica al actor; la afirmación de costo es una opinión de la víctima.',
	'Corrobora la indisponibilidad y adelanta la fecha pública al 17 de febrero mediante posts oficiales.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-aporrea-x-832637922939543557', 'e4a8rYfSAQj2sNLYt3qey', 10,
	'https://x.com/aporrea/status/832637922939543557',
	'@aporrea: los ataques continúan y trabajamos en restaurar el servicio',
	'Aporrea (@aporrea)', DATE '2017-02-17', 'Visible post date: February 17, 2017',
	transaction_timestamp(), '2026-08-31 UTC: exact post opened in T3 collaborative browser; visible X page title contained the complete post text',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de Aporrea dijo que los ataques contra su servidor continuaban", "dijo que trabajaba en restaurar el servicio y garantizar la libre expresión"]'::jsonb,
	'["Exact status ID and victim account visibly inspected", "Text also preserved by La Iguana TV on February 21"]'::jsonb,
	'No identifica el tipo técnico, volumen, actor o momento exacto de inicio.',
	'Primera declaración pública recuperada de la víctima sobre el ataque y la restauración.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-aporrea-x-833828164963069952', 'e4a8rYfSAQj2sNLYt3qey', 11,
	'https://x.com/aporrea/status/833828164963069952',
	'@aporrea: derribar el portal requiere mucho dinero; #QueVuelvaAporrea',
	'Aporrea (@aporrea)', DATE '2017-02-20', 'Visible post date: February 20, 2017',
	transaction_timestamp(), '2026-08-31 UTC: exact post opened in T3 collaborative browser; visible X page title contained the complete post text',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de Aporrea afirmó que el despliegue para derribar el portal requería mucho dinero", "el hashtag #QueVuelvaAporrea muestra que la restauración seguía pendiente"]'::jsonb,
	'["Exact status ID and victim account visibly inspected", "Text also preserved by La Iguana TV on February 21"]'::jsonb,
	'La estimación económica no está sustentada con datos y no identifica al actor o patrocinador.',
	'Fuente primaria contemporánea sobre persistencia e indisponibilidad; no es atribución técnica.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-aporrea-iachr-rele2017', 'e4a8rYfSAQj2sNLYt3qey', 12,
	'https://www.oas.org/en/iachr/docs/annual/2017/docs/AnnexRELE.pdf',
	'Annual Report 2017 of the Office of the Special Rapporteur for Freedom of Expression',
	'Inter-American Commission on Human Rights / OAS', DATE '2017-12-31',
	'OEA/Ser.L/V/II. Doc. 210/17, December 31, 2017', transaction_timestamp(),
	'2026-08-31 UTC: official report page, paragraph 1278 and footnote 1994 inspected',
	'public_record', 'corroborating', 'high',
	'["paragraph 1278 specifically lists Aporrea among organizations and news portals that reported DDoS", "footnote 1994 cites contemporaneous Contrapunto and La Iguana reports", "the report says these attacks generally sought to make sites inaccessible for periods of up to several days"]'::jsonb,
	'["Authoritative public institutional report", "Secondary retrospective corroboration based on contemporaneous reports", "Does not publish independent telemetry or attribution"]'::jsonb,
	'The report records and classifies public reports; it does not independently validate the 17 Mpps figure or identify an operator.',
	'High-quality corroboration of DDoS classification, Venezuelan relevance, and availability impact.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Aporrea.org reportó un DDoS que mantuvo el portal fuera de línea cinco días (febrero de 2017)',
	description = 'Aporrea informó que un ataque de denegación de servicio distribuido (DDoS) comenzó el 16 de febrero de 2017 y mantuvo su portal fuera de línea durante cinco días. La cuenta oficial @aporrea dijo el 17 de febrero que los ataques continuaban y que trabajaba en restaurar el servicio; el 20 de febrero todavía promovía #QueVuelvaAporrea. En su comunicado del 22 de febrero, el medio atribuyó al tráfico falso un máximo de 17 millones de paquetes de red por segundo y dijo que pudo volver en línea después de mover el servidor/centro de datos y contratar protección, aunque el ataque seguía. Caracas Chronicles, Freedom House y la Relatoría Especial de la CIDH corroboraron retrospectivamente el reporte DDoS, pero no publicaron telemetría independiente. Los países aparentes de origen no permiten atribuir una DDoS distribuida y la hipótesis de que alguien pagó el ataque para silenciar opiniones sigue siendo una sospecha de la víctima. No hay evidencia pública de extracción de datos ni una revisión forense que descarte otros efectos.',
	updated_at = transaction_timestamp()
WHERE id = 'e4a8rYfSAQj2sNLYt3qey';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-02-16',
	publicly_reported_at = DATE '2017-02-17',
	official_statement_date = DATE '2017-02-17',
	primary_timeline_date = DATE '2017-02-16',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey';

UPDATE incident_victims
SET criticality = 'important', public_service = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey' AND victim_id = 'FONXradYkhkYiqwTxqjJx';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'distributed_denial_of_service',
	confidence_level = 'high',
	rationale = 'El comunicado directo de Aporrea describe tráfico distribuido falso que impidió el acceso legítimo, con una medición reportada de hasta 17 millones de paquetes por segundo. IPYS, Caracas Chronicles, Freedom House y la CIDH registran el caso como DDoS; no existe telemetría pública independiente, por lo que el volumen se conserva como afirmación de la víctima.',
	source_id = 'yMbVR2sB99Wjjpc3Vczhf', updated_at = transaction_timestamp()
WHERE id = '2bf4c33a-6225-4240-a47c-b36530d4d4c6';

UPDATE incident_vectors
SET vector = 'attrition',
	vector_detail = 'Saturación distribuida del sitio web público y su conectividad mediante tráfico falso, según la telemetría resumida por Aporrea. No se publicaron logs o capturas de paquetes para validación independiente.',
	confidence_level = 'high', source_id = 'yMbVR2sB99Wjjpc3Vczhf',
	updated_at = transaction_timestamp()
WHERE id = '036dfb19-0887-44c8-94b8-7671266fe831';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["portal web público aporrea.org", "servidor y conectividad de red del portal"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Aporrea dijo que el portal permaneció fuera de línea cinco días y volvió después de mover el servidor/centro de datos y contratar protección; el ataque seguía el 22 de febrero. No se reportó exposición o extracción de datos, pero no hay un peritaje público que permita convertir esa ausencia en confirmación forense de confidencialidad.',
	service_disrupted = true, estimated_downtime_hours = 120,
	confidentiality_impacted = NULL, integrity_impacted = false,
	availability_impacted = true, data_impacted = false,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'none', recoverability = 'supplemented',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'El portal de un medio venezolano permaneció fuera de línea cinco días y necesitó migración de infraestructura y protección adicional. La afectación de disponibilidad es sustancial para un sitio informativo, pero no se documentan exposición de información, pérdida financiera o afectación de un servicio esencial.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-02-16',
	event_date_raw = 'Aporrea: comenzó el jueves 16 de febrero de 2017',
	event_type = 'compromise',
	description = 'Según Aporrea, comenzó el DDoS que bloqueó el acceso legítimo al portal mediante tráfico falso distribuido.',
	updated_at = transaction_timestamp()
WHERE id = 'HtmwtE9b8SB2OiF8tdw9h';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-02-17',
	event_date_raw = 'Post oficial @aporrea 832637922939543557: 17 de febrero de 2017',
	event_type = 'disclosure',
	description = 'La cuenta oficial @aporrea informó que los ataques contra su servidor continuaban y que trabajaba en restaurar el servicio.',
	updated_at = transaction_timestamp()
WHERE id = '61BDx8U_k-jzjqO-N7uXp';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-02-22',
	event_date_raw = 'Comunicado Aporrea: 22 de febrero de 2017, 13:02 VET',
	event_type = 'remediation',
	description = 'Aporrea explicó que el portal volvió en línea después de cinco días tras mover el servidor/centro de datos y contratar protección; indicó que el ataque aún continuaba.',
	updated_at = transaction_timestamp()
WHERE id = 'pigNAJefREnUyt3IkSpoL';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'Aporrea sospechó que actores incómodos con las opiniones publicadas pudieron contratar el ataque, pero no presentó identidad, indicador o análisis que atribuya al operador. Los aparentes países de origen del tráfico no permiten atribución por tratarse de una DDoS distribuida.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://www.aporrea.org/medios/n304485.html',
	missing_evidence_items = '["telemetría, logs o capturas de paquetes publicadas", "confirmación independiente del pico de 17 millones de paquetes por segundo", "identidad o infraestructura verificable del operador", "informe forense sobre confidencialidad e integridad", "detalle técnico del servicio de mitigación"]'::jsonb,
	conflicting_evidence_items = '["el comunicado dice cinco días fuera de línea mientras informes secundarios resumen casi una semana o del 16 al 22", "los aparentes países de origen no constituyen atribución", "la fuente Espacio Público almacenada trata el incidente distinto de mayo de 2023", "Knight Center no menciona Aporrea"]'::jsonb,
	analyst_notes = '["Las ocho fuentes almacenadas y cuatro fuentes añadidas fueron inspeccionadas y documentadas individualmente.", "La página oficial de Aporrea estaba viva en navegador pese a Cloudflare para curl y es la base primaria.", "CADTM reproduce el comunicado y no es independiente; su página actual mostró un bloqueo de firewall.", "Venezuelanalysis, IPYS y Caracas Chronicles son target-specific, pero sus detalles derivan del relato de Aporrea.", "Freedom House sí menciona específicamente a Aporrea y la nota 163 cita el comunicado oficial; el registro anterior que decía lo contrario fue corregido.", "La CIDH enumera específicamente a Aporrea entre los portales que reportaron DDoS y remite a Contrapunto/La Iguana.", "Knight Center no menciona Aporrea y se conserva como contexto de otros medios.", "Espacio Público y sus posts 1655359953975250945, 1655516246488539141 y 1655658418605006851 tratan el evento separado de mayo de 2023; las acusaciones políticas de esos posts no se trasladan a 2017.", "En navegador se verificaron los posts oficiales exactos de Aporrea 832637922939543557 y 833828164963069952; sustentan reporte público, persistencia e indisponibilidad, no el vector técnico o el actor.", "Los embeds de Caracas Chronicles CEVmedios 840392761320845312 y CorreodelCaroni 840619130512392192 fueron visibles y tratan víctimas distintas.", "El embed ElPitazoTV 839884598746234880 de Knight Center fue visible y trata El Pitazo.", "No hay duplicado: aporrea-ddos-2023-05-07 es un incidente distinto seis años después."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_025_aporrea',
	updated_at = transaction_timestamp()
WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey';

DELETE FROM record_translations
WHERE record_id IN (
	'e4a8rYfSAQj2sNLYt3qey',
	'eYcTf3Kt6SapodD8HMHIF', 'QhlW1EBcRD-k4n34_g_LY',
	'yMbVR2sB99Wjjpc3Vczhf', 'WPXygqI0fLxZCNZEV64wA',
	'j6PBSrfsJQuBuBp9ApSCv', 'WU3rjmrf7BAiMnmyIx11Y',
	'A8WymOilscpQ-Tvcm1Ctw', '02ga8bAKr1G5Wyif6iPyj',
	'2bf4c33a-6225-4240-a47c-b36530d4d4c6',
	'036dfb19-0887-44c8-94b8-7671266fe831',
	'HtmwtE9b8SB2OiF8tdw9h', '61BDx8U_k-jzjqO-N7uXp',
	'pigNAJefREnUyt3IkSpoL'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count
	FROM (
		SELECT c.source_id FROM incident_classifications c
		LEFT JOIN incident_evidence_sources e ON e.id = c.source_id
		WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT v.source_id FROM incident_vectors v
		LEFT JOIN incident_evidence_sources e ON e.id = v.source_id
		WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT a.claim_source_id FROM incident_attackers a
		LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id
		WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) dangling;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-019 dangling source references: %', dangling_count;
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'e4a8rYfSAQj2sNLYt3qey') <> 12 THEN
		RAISE EXCEPTION 'batch-019 final evidence count failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'e4a8rYfSAQj2sNLYt3qey',
		'eYcTf3Kt6SapodD8HMHIF', 'QhlW1EBcRD-k4n34_g_LY',
		'yMbVR2sB99Wjjpc3Vczhf', 'WPXygqI0fLxZCNZEV64wA',
		'j6PBSrfsJQuBuBp9ApSCv', 'WU3rjmrf7BAiMnmyIx11Y',
		'A8WymOilscpQ-Tvcm1Ctw', '02ga8bAKr1G5Wyif6iPyj',
		'2bf4c33a-6225-4240-a47c-b36530d4d4c6',
		'036dfb19-0887-44c8-94b8-7671266fe831',
		'HtmwtE9b8SB2OiF8tdw9h', '61BDx8U_k-jzjqO-N7uXp',
		'pigNAJefREnUyt3IkSpoL'
	)) <> 0 THEN
		RAISE EXCEPTION 'batch-019 stale translations remain';
	END IF;
END $$;

COMMIT;
