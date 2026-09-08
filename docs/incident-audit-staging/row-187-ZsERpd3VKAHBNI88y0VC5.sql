-- STAGED ONLY: Root-reconciled row 187 correction; not executed against production.
-- Verdict: retain a target-specific MS BOTNET Cyberhunter availability claim; DDoS, causality and impact remain unverified.
-- All three stored sources, the exact X card and each of its three original images were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')<>1
	THEN RAISE EXCEPTION 'Staged row 187 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='ZsERpd3VKAHBNI88y0VC5'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
		OR (record_id LIKE 'ZsERpd3VKAHBNI88y0VC5:%' AND record_type<>'incident_victim'))<>22
	THEN RAISE EXCEPTION 'Staged row 187 expected 22 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='ZsERpd3VKAHBNI88y0VC5'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='ZsERpd3VKAHBNI88y0VC5')
	OR (record_id LIKE 'ZsERpd3VKAHBNI88y0VC5:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='MS BOTNET Cyberhunter reclamó una breve indisponibilidad de tarekwilliamsaab.com',
	description='El 10 de agosto de 2024 a las 22:48 VET (11 de agosto, 02:48 UTC), @mstrbotnet/MS BOTNET Cyberhunter publicó un mensaje dirigido a Tarek William Saab y tarekwilliamsaab.com con la frase «PD: duro poco». Dos imágenes controladas por el reclamante muestran, minutos antes, un error Cloudflare 522 y comprobaciones Check-Host con timeouts y algunos 502; una tercera es una ilustración genérica sin valor técnico. Esto conserva una reivindicación específica y una observación puntual de indisponibilidad, pero no confirma DDoS, causalidad, acceso, modificación, duración total ni exposición de datos. Check Point sólo documenta la campaña general; NotiExpressColor reproduce el mismo post.',
	updated_at=transaction_timestamp()
WHERE id='ZsERpd3VKAHBNI88y0VC5';

UPDATE incident_evidence_sources SET
	title='@mstrbotnet señaló tarekwilliamsaab.com y adjuntó capturas de timeout/522',
	publisher_name='MS BOTNET Cyberhunter / @mstrbotnet', published_at=DATE '2024-08-11',
	published_at_raw='Exact datetime 2024-08-11T02:48:37Z / 2024-08-10T22:48:37 VET',
	accessed_at=transaction_timestamp(), accessed_at_raw='Tarjeta oficial exacta renderizada en T3; cuenta, texto, fecha y las tres imágenes originales inspeccionadas',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["@mstrbotnet publicó un mensaje dirigido a Tarek William Saab y tarekwilliamsaab.com con la frase PD: duro poco", "una imagen muestra Cloudflare Error 522 para el dominio a las 2024-08-11 02:42:31 UTC", "otra muestra Check-Host con múltiples timeouts y algunos 502", "la tercera imagen es una ilustración genérica y no aporta evidencia del objetivo", "el texto y las imágenes no demuestran DDoS, causalidad, acceso, modificación, duración total o datos expuestos"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1822465112701026736 visibly rendered in T3; HTTP status alone was not accepted"},{"identity":"MS BOTNET Cyberhunter / @mstrbotnet; edited post; exact datetime 2024-08-11T02:48:37Z"},{"media_1":"1397x1063 JPEG SHA-256 8b2bdcd9e423e0342f6b789ec0e59f5708f6b13fd8ea76d47522c72bf10d8607; Cloudflare Error 522 for tarekwilliamsaab.com at 02:42:31 UTC"},{"media_2":"741x1035 JPEG SHA-256 96d64b2dad38303d092c0d524f20f24234187eb82ef1ac9c6bbf8efb95645e9e; Check-Host timeouts and some 502 responses"},{"media_3":"1024x1024 JPEG SHA-256 269b9943a05acd6b4e4fe767d8ca5a017c1739b62ebc595bd6ee884bf86e229d; generic hooded-hacker/North-Macedonia artwork, no target evidence"}]$j$::jsonb,
	uncertainty_explanation='Las capturas son actor-controladas y no preservan datos crudos, línea base o adquisición independiente. Apoyan una observación puntual de indisponibilidad, no el método, la causa, la duración total o la responsabilidad.',
	relevance_explanation='Fuente primaria de la reivindicación y las capturas específicas; confianza baja para la realidad causal del supuesto ataque.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='Vm5DI72VvwPmPm8u7d8Bm';

UPDATE incident_evidence_sources SET
	title='Check Point documentó #OpVenezuela y nombró a MS BOTNET, sin validar tarekwilliamsaab.com',
	publisher_name='Check Point Research / Tomer Spungin', published_at=DATE '2024-08-13',
	published_at_raw='Published 2024-08-13', accessed_at=transaction_timestamp(),
	accessed_at_raw='Artículo completo y extracción Firecrawl autenticada existente de 8507 caracteres inspeccionados; las seis figuras y sus leyendas también fueron revisadas previamente',
	source_category='security_research', evidence_purpose='context', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["Check Point describe la campaña #OpVenezuela y nombra a MS BOTNET Cyberhunter entre varios grupos colaboradores", "el informe habla de DDoS agregados contra sitios gubernamentales, bancos y organizaciones", "no nombra a Tarek William Saab ni tarekwilliamsaab.com y no valida este objetivo"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete exact article, byline/date, body, six figures and captions inspected"},{"firecrawl":"reused authenticated HTTP 200 extraction; 8507 Markdown characters"},{"identity":"Check Point Research / Tomer Spungin; 2024-08-13"},{"target_limit":"zero Tarek William Saab or tarekwilliamsaab.com occurrence"}]$j$::jsonb,
	uncertainty_explanation='Investigación secundaria sólida para el contexto de campaña, pero basada en reclamos públicos y sin observación específica de este dominio.',
	relevance_explanation='Conservar sólo como contexto independiente de campaña y nombre del actor; no como corroboración del objetivo o método.',
	archived_url=NULL, language='en', updated_at=transaction_timestamp()
WHERE id='yr87WdC7_oRXZQYsjhRGG';

UPDATE incident_evidence_sources SET
	title='NotiExpressColor reprodujo el mismo post de @mstrbotnet sin verificación técnica',
	publisher_name='NotiExpressColor / Ana Allen Trujillo', published_at=DATE '2024-08-11',
	published_at_raw='WordPress post timestamp 2024-08-11T14:37:40Z', accessed_at=transaction_timestamp(),
	accessed_at_raw='El owner abrió previamente el registro WordPress 107986 y verificó cuerpo/autor/fecha; en la reconciliación Root, la página y API exactas mostraron desafío 403 y Firecrawl devolvió sólo el desafío (98 caracteres, cache miss, un crédito)',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el registro WordPress previamente visible reproducía el texto, cuenta, imágenes y fecha del mismo post de @mstrbotnet", "no aportaba prueba técnica, declaración de la víctima o observación independiente", "la página actual no fue accesible durante la reconciliación Root por un desafío de navegador 403"]$j$::jsonb,
	traceability=$j$[{"owner_inspection":"same-origin WordPress record 107986 previously rendered with author/date/body and exact embedded X post"},{"root_recheck":"exact page, www/non-www WP API and browser each returned the same access challenge/HTTP 403"},{"firecrawl":"authenticated exact-page scrape returned status 403, cache miss, 98 challenge-page characters, creditsUsed 1"},{"quality":"derivative reproduction of the actor post; no independent target verification"}]$j$::jsonb,
	uncertainty_explanation='La reproducción no es independiente del post y actualmente está detrás de un desafío 403; no debe tratarse como corroboración técnica.',
	relevance_explanation='Conservar sólo para documentar la circulación contemporánea del reclamo, no la verdad del supuesto ataque.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='98ujAncgUOWBP2HolVaW6';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-11', attacker_claimed_at=DATE '2024-08-10',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-10',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='ZsERpd3VKAHBNI88y0VC5';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-10', event_date_raw='Exact X datetime 2024-08-11T02:48:37Z / 2024-08-10T22:48:37 VET; 522 image timestamp 02:42:31Z', event_type='claim',
	description='@mstrbotnet/MS BOTNET Cyberhunter señaló tarekwilliamsaab.com, dijo «duró poco» y adjuntó capturas de un 522 y comprobaciones con timeouts/502. No prueban DDoS, causalidad ni duración total.',
	updated_at=transaction_timestamp()
WHERE id='3DQJ6_hBI_oOGQB9I-2tk';

UPDATE incident_attackers SET
	attacker_id='pcUsH_IKGdLyiovuK9clD', name='Cyber Hunters', aliases=$j$["MS BOTNET Cyberhunter","@mstrbotnet","#CyberHuntersOp","#Anonymous (self-tag)"]$j$::jsonb,
	incident_role='claimed_actor', observed_summary='La cuenta @mstrbotnet/MS BOTNET Cyberhunter publicó el reclamo exacto y capturas de disponibilidad. Check Point la nombra entre grupos de la campaña, pero esto no autentica identidad operativa, afiliación o causalidad técnica.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL, attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='Vm5DI72VvwPmPm8u7d8Bm', updated_at=transaction_timestamp()
WHERE incident_id='ZsERpd3VKAHBNI88y0VC5' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='availability', subcategory='website_outage_or_take_down_claim', is_primary=true, confidence_level='low',
	rationale='Dos capturas actor-controladas muestran una observación puntual de error 522/timeouts para el dominio, pero no existe medición independiente suficiente para confirmar DDoS, causalidad o duración.',
	source_id='Vm5DI72VvwPmPm8u7d8Bm', updated_at=transaction_timestamp()
WHERE id='99f16384-79c9-4744-a45b-fa2d2f6a6583';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='No se identificó volumen, protocolo, herramienta, vulnerabilidad, acceso o infraestructura. Un 522 y timeouts no distinguen DDoS de otros fallos del host.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='8317b01b-e704-42d4-b05f-62f4321e58f1';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["sitio web personal tarekwilliamsaab.com mencionado en el reclamo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='Dos capturas actor-controladas apoyan una indisponibilidad puntual alrededor de las 02:42 UTC, pero no confirman duración total, recuperación, funciones públicas afectadas, acceso, modificación, datos, personas o costo.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='ZsERpd3VKAHBNI88y0VC5';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown', affected_scope='single_system',
	critical_service_impact='none', public_confidence_impact='unknown',
	rationale='Sólo se verificó una reivindicación específica y una observación puntual actor-controlada del sitio personal; no se documentó impacto material.', confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='ZsERpd3VKAHBNI88y0VC5';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/mstrbotnet/status/1822465112701026736',
	missing_evidence_items=$j$["declaración de Tarek William Saab o del operador del sitio", "medición independiente contemporánea y línea base del dominio", "datos crudos y enlaces permanentes de las comprobaciones", "método, duración completa y recuperación", "evidencia de DDoS, acceso o modificación", "impacto en funciones, sistemas o datos", "atribución técnica independiente"]$j$::jsonb,
	conflicting_evidence_items=$j$["Check Point nombra a MS BOTNET sólo en el contexto agregado de campaña y no este dominio", "NotiExpressColor reproduce el mismo post y no es corroboración independiente", "la tercera imagen es una ilustración genérica sin evidencia del objetivo", "los errores 522/timeouts no establecen por sí solos DDoS o causalidad"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó este incidente; Root reconcilió independientemente el grafo, las tres fuentes, el post exacto y cada una de sus tres imágenes.", "Root renderizó la tarjeta oficial exacta y no aceptó curl o un código HTTP como prueba del post.", "Las imágenes originales tienen SHA-256 8b2bdcd9e423e0342f6b789ec0e59f5708f6b13fd8ea76d47522c72bf10d8607, 96d64b2dad38303d092c0d524f20f24234187eb82ef1ac9c6bbf8efb95645e9e y 269b9943a05acd6b4e4fe767d8ca5a017c1739b62ebc595bd6ee884bf86e229d.", "La extracción completa existente de Check Point fue revisada y no contiene el objetivo específico.", "NotiExpressColor fue verificado por el owner mediante su registro WordPress; Root documentó transparentemente que todos los accesos actuales y Firecrawl devolvieron el desafío 403, por lo que no se fortaleció su contenido.", "La llamada Firecrawl exacta consumió un crédito y devolvió sólo 98 caracteres del desafío; no se usó como prueba automática.", "No existe otra fila para el mismo dominio, víctima o estado exacto entre 360 registros.", "Es candidato de eliminación bajo una política de incidentes independientemente confirmados; permanece como reclamo específico pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_target_specific_ms_botnet_availability_claim; deletion_candidate_if_verified_incidents_only; DDoS, causality and impact unconfirmed',
	verified_at=transaction_timestamp(), verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal', updated_at=transaction_timestamp()
WHERE incident_id='ZsERpd3VKAHBNI88y0VC5';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_attackers WHERE incident_id='ZsERpd3VKAHBNI88y0VC5' AND attacker_id='pcUsH_IKGdLyiovuK9clD')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='ZsERpd3VKAHBNI88y0VC5' AND attacker_id='Y6U2rKAq9xx95wyOVClM8')<>0
	THEN RAISE EXCEPTION 'Staged row 187 attacker postcondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='ZsERpd3VKAHBNI88y0VC5' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ZsERpd3VKAHBNI88y0VC5') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ZsERpd3VKAHBNI88y0VC5') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='ZsERpd3VKAHBNI88y0VC5') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='ZsERpd3VKAHBNI88y0VC5') OR (record_id LIKE 'ZsERpd3VKAHBNI88y0VC5:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 187 expected zero changed translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.incident_id='ZsERpd3VKAHBNI88y0VC5' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 187 dangling classification source'; END IF;
END $$;

COMMIT;
