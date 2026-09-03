-- STAGED ONLY: Root-reconciled row 171 correction; not executed against production.
-- One incident only: 38mBgBtIPdLiMlBsVbFBR / ledger row 171.
-- Verdict: retain the 2-Aug generic Air Force data-publication report; provenance/AMB mapping unverified.
-- Stored X was visibly rendered and concerns a distinct 5-Aug web-target claim, not data leakage.
-- Firecrawl: one authenticated one-credit TecMundo extraction; cached Publimetro extraction reused.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
	THEN RAISE EXCEPTION 'Staged row 171 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='38mBgBtIPdLiMlBsVbFBR'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR (record_id LIKE '38mBgBtIPdLiMlBsVbFBR:%' AND record_type<>'incident_victim'))<>35
	THEN RAISE EXCEPTION 'Staged row 171 expected 35 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='38mBgBtIPdLiMlBsVbFBR'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
	OR (record_id LIKE '38mBgBtIPdLiMlBsVbFBR:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='TecMundo reportó datos publicados atribuidos genéricamente a la Fuerza Aérea venezolana',
	description='El 2 de agosto de 2024, TecMundo informó que un usuario llamado SKY publicó gratuitamente en el foro XSS cuatro paquetes atribuidos a organismos venezolanos, incluido uno con supuestos datos sensibles de la Fuerza Aérea. El medio dijo haber visto documentos con datos de funcionarios, pero no publicó la fuente completa ni autenticó su procedencia, integridad, adquisición o relación específica con aviacion.mil.ve, la AMB o SIAMB. TecMundo indicó que ningún grupo se había atribuido la publicación y calificó de rumor una posible relación con Cyber Hunters/Anonymous. Dos fuentes del 5 de agosto documentan un reclamo distinto sobre páginas web militares; no corroboran este reporte de datos.',
	updated_at=transaction_timestamp()
WHERE id='38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_evidence_sources SET display_order=display_order+10 WHERE incident_id='38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_evidence_sources
SET display_order=1,
	title='Venezuela: novo vazamento envolve Inteligência, Força Aérea, Exército e mais',
	publisher_name='Felipe Payão / TecMundo', published_at=DATE '2024-08-02',
	published_at_raw='Visible 2024-08-02 14:15 Brazil time; metadata 2024-08-02T17:15:59.770Z',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live article, author/date metadata and both substantive original images inspected; authenticated Firecrawl exact-page extraction succeeded with one credit and 8796 characters',
	source_category='media_report', evidence_purpose='primary', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["TecMundo reports that XSS user SKY published four packages attributed to Venezuelan institutions, including the Venezuelan Air Force", "the publisher says it saw documents containing alleged government-employee personal and work-related information", "the article explicitly says no specific group had claimed responsibility and describes CyberHunters/Anonymous attribution as rumor", "the source does not name aviacion.mil.ve, AMB or SIAMB and does not authenticate the dataset, source system, acquisition, integrity or impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete article, metadata and two substantive images inspected independently"},{"identity":"Felipe Payão / TecMundo; published 2024-08-02T17:15:59.770Z"},{"media":"redacted leak image 400x132 SHA-256 68e6e829b5b739bee0b4497b22fbdb959edd10affd20f954d6fd16836cd11b95; XSS forum screenshot 400x171 SHA-256 00b80ae7532b873e87e168b8d1f13b0f3a2a5f324d9ebbd4f32598307da353c5"},{"firecrawl":"authenticated HTTP 200, cache miss, one credit, 8796 characters; reading aid only"},{"lineage":"original XSS post/files were not recovered; article is primary only for the publisher's observation/report"}]$j$::jsonb,
	uncertainty_explanation='TecMundo does not expose the complete forum artifact or authenticate provenance. It does not establish that the data came from AMB infrastructure, that access/extraction occurred as implied, or that Anonymous participated.',
	relevance_explanation='Strongest accessible source for a 2-Aug report involving data generically attributed to the Venezuelan Air Force; retain with an explicit uncertain mapping to the registered AMB victim.',
	archived_url=NULL, language='pt', updated_at=transaction_timestamp()
WHERE id='uldFoSOR357_ONdoaxYp-';

UPDATE incident_evidence_sources
SET display_order=2,
	title='@AnonymousVene10 afirmó haber “expropiado” cinco páginas militares, incluida aviacion.mil.ve',
	publisher_name='ANONYMOUS VENEZUELA / @AnonymousVene10', published_at=DATE '2024-08-05',
	published_at_raw='Exact X snowflake 2024-08-05T21:16:39.517Z; visible post time 5:16 PM on 5 Aug 2024 (VET)',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact official X/Twitter embed visibly rendered in the shared T3 Chromium browser; account, full text, five domains and date inspected; no attachments; HTTP status was not proof',
	source_category='threat_actor_claim', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["the visible post names aviacion.mil.ve among five military/government websites and says Anonymous had expropriated their pages", "the post documents a distinct 5-Aug web-target claim", "the post does not mention data publication, credentials, SIAMB, the TecMundo/XSS artifact, method, outage duration or operational impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact status 1820569632182571372 visibly rendered via the official embed; account, complete text and time visible"},{"account":"ANONYMOUS VENEZUELA / @AnonymousVene10; self-presented actor account"},{"media":"no attached images or video"},{"relationship":"same broad military campaign as Publimetro and row 156; not evidence for the 2-Aug data publication"},{"firecrawl":"not used for X; rendered browser inspection was required and succeeded"}]$j$::jsonb,
	uncertainty_explanation='The post is actor-controlled and does not prove even the web claim. More importantly for this row, it contains no data-leak or credential assertion and cannot corroborate the earlier XSS publication.',
	relevance_explanation='Retain only as context explaining why a distinct 5-Aug web claim became conflated with the 2-Aug Air Force data report.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='C6-lchBMKZrAGwti4Aqch';

UPDATE incident_evidence_sources
SET display_order=3,
	title='Publimetro informó el reclamo de Anonymous y Cyber Hunters sobre páginas de las Fuerzas Armadas',
	publisher_name='Ignacio Gómez Villaseñor / Publimetro México', published_at=DATE '2024-08-05',
	published_at_raw='Metadata 2024-08-05T12:57:12-06:00; modified one second later',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live page, byline, metadata and substantive illustration inspected; authenticated 5206-character Firecrawl cache-hit extraction from row 167 reused without another request',
	source_category='media_report', evidence_purpose='context', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["Publimetro reports a 5-Aug claim that Cyber Hunters and Anonymous compromised/took down military websites including la Aviación", "the page concerns website availability/compromise wording in a later campaign", "it does not identify or authenticate the 2-Aug XSS data package, aviacion.mil.ve as the source of data, credentials or SIAMB"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live page visibly rendered; full text also extracted"},{"identity":"Ignacio Gómez Villaseñor / Publimetro México"},{"lineage":"secondary report of a distinct actor web campaign, not independent evidence for the data artifact"},{"firecrawl":"authenticated cache-hit extraction already obtained for row 167 and reused without another credit"}]$j$::jsonb,
	uncertainty_explanation='The article repeats actor claims about sites and provides no target telemetry. It does not substantiate a data publication and must not be treated as corroboration of TecMundo.',
	relevance_explanation='Retain only as context for the later web-claim conflation; not data-incident corroboration.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='x_48otXw3dVR65mKFJVI3';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2024-08-02', attacker_claimed_at=NULL,
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2024-08-02',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_chronology_events
SET sequence=1, occurred_at=DATE '2024-08-02',
	event_date_raw='TecMundo visible publication time 2024-08-02 14:15 Brazil; metadata 2024-08-02T17:15:59.770Z',
	event_type='publication',
	description='TecMundo informó que el usuario SKY publicó en XSS paquetes atribuidos a organismos venezolanos, incluida genéricamente la Fuerza Aérea. El medio dijo haber visto documentos, pero no autenticó su origen ni los vinculó específicamente con AMB, aviacion.mil.ve o SIAMB.',
	updated_at=transaction_timestamp()
WHERE id='inbvHzcS6_oLH1DSSUzMy';

UPDATE incident_attackers
SET aliases=$j$["Cyber Hunters (rumor reported by TecMundo)"]$j$::jsonb,
	incident_role='suspected_actor',
	observed_summary='TecMundo dijo explícitamente que ningún grupo se había atribuido la publicación del foro y que una posible acción de Cyber Hunters/Anonymous era un rumor por confirmar. El publicador visible fue un usuario llamado SKY, identidad no autenticada. No existe atribución técnica a Anonymous.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='media_report', claim_source_id='uldFoSOR357_ONdoaxYp-',
	updated_at=transaction_timestamp()
WHERE incident_id='38mBgBtIPdLiMlBsVbFBR' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications
SET category='information_content_security', subcategory='unverified_public_data_artifact', is_primary=true,
	confidence_level='low',
	rationale='TecMundo reportó haber visto documentos publicados en XSS y atribuidos genéricamente a la Fuerza Aérea venezolana, pero no se recuperó el paquete ni se verificaron procedencia, relación específica con AMB, integridad, acceso, extracción o impacto.',
	source_id='uldFoSOR357_ONdoaxYp-', updated_at=transaction_timestamp()
WHERE id='6e35d129-fad5-4b56-a77f-792e3a9452e1';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='El reporte describe publicación de supuestos datos, pero no divulga ni demuestra el vector de acceso inicial.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='6023cd1d-a6b8-4667-8d5b-6d13e52ca671';

UPDATE incident_impacts
SET exfiltration_claimed=true, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["paquete XSS atribuido genéricamente a la Fuerza Aérea venezolana"]$j$::jsonb,
	exposed_data_types=$j$["presuntos datos personales y laborales de funcionarios"]$j$::jsonb,
	exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='TecMundo afirmó haber visto documentos con supuestos datos personales y laborales, pero el paquete original no fue recuperado ni autenticado y no se vinculó específicamente con AMB/aviacion.mil.ve. No se confirmaron extracción, registros o personas, credenciales, funciones, costo ni interrupción. service_disrupted=false permanece por la restricción no nula del esquema.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_severity_assessments
SET severity_level='medium', functional_impact='none', information_impact='suspected', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='Un medio de seguridad dijo haber visto supuestos datos gubernamentales, lo que plantea riesgo potencial, pero no se verificaron origen AMB, autenticidad, volumen, sensibilidad exacta, personas, acceso o efecto operacional.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://www.tecmundo.com.br/seguranca/287803-venezuela-novo-vazamento-envolve-inteligencia-forca-aerea-exercito.htm',
	missing_evidence_items=$j$["paquete original del foro XSS y metadatos de publicación", "autenticación y cadena de custodia de los documentos", "confirmación de que la fuente era AMB o aviacion.mil.ve", "telemetría o evidencia forense de acceso y extracción", "conteo verificable de registros/personas y categorías de datos", "declaración oficial de la Aviación Militar Bolivariana"]$j$::jsonb,
	conflicting_evidence_items=$j$["La fecha 17 de agosto del título/cronología no aparece en ninguna fuente", "El X exacto y Publimetro corresponden a un reclamo de páginas web del 5 de agosto y no a la publicación de datos del 2 de agosto", "TecMundo identifica a SKY como publicador, dice que ningún grupo se atribuyó el hecho y califica Anonymous/CyberHunters sólo como rumor", "TecMundo nombra genéricamente a la Fuerza Aérea y no aviacion.mil.ve, AMB o SIAMB"]$j$::jsonb,
	analyst_notes=$j$["El mismo propietario individual exacto gpt-5.6-luna/xhigh/Fast revisó exclusivamente esta fila; un intento accidental Sol/none fue interrumpido antes de trabajo y no se contó. Root reabrió cada fuente y corrigió la inaccesibilidad X del owner.", "X browser: el embed oficial de 1820569632182571372 mostró cuenta, texto completo, cinco dominios y fecha; no contiene filtración, credenciales ni adjuntos. HTTP no fue prueba.", "TecMundo: extracción Firecrawl autenticada 200, cache miss, un crédito, 8796 caracteres; las dos imágenes sustantivas fueron inspeccionadas y hasheadas. No se reprodujeron datos potencialmente sensibles.", "Publimetro: página completa y extracción cacheada reutilizadas; sólo aporta contexto de una campaña web posterior.", "La fila Fa9VLCaHV-Kxy55gRytle conserva el distinto reclamo AMB de disponibilidad del 2/5 Aug; 0tlBPLgtSrY4b5oMNZAqK debe auditarse individualmente antes de decidir si repite el mismo paquete de datos. No se fusiona por heurística.", "Eliminación-candidatura: no por ahora. TecMundo aporta un reporte sustantivo de datos de la Fuerza Aérea, aunque la relación específica con AMB está sin verificar. No se elimina incidente ni fuente sin aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_as_2_aug_unverified_generic_air_force_data_publication; separate 5_aug_web_claim_context; no confirmed AMB breach or Anonymous attribution',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='38mBgBtIPdLiMlBsVbFBR';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')<>1
	THEN RAISE EXCEPTION 'Staged row 171 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='38mBgBtIPdLiMlBsVbFBR'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='38mBgBtIPdLiMlBsVbFBR')
		OR (record_id LIKE '38mBgBtIPdLiMlBsVbFBR:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 171 expected zero changed incident-local translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e
		ON e.id=c.source_id AND e.incident_id=c.incident_id
		WHERE c.incident_id='38mBgBtIPdLiMlBsVbFBR' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 171 dangling classification source'; END IF;
END $$;

COMMIT;
