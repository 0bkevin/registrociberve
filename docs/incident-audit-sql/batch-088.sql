BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='s7OT_fxdSGCYVNRKlOOiu')<>1 OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')<>3 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')<>4 THEN RAISE EXCEPTION 'Batch 88 row 89 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='s7OT_fxdSGCYVNRKlOOiu' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu'))<>28 THEN RAISE EXCEPTION 'Batch 88 row 89 expected 28 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='s7OT_fxdSGCYVNRKlOOiu'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu');

UPDATE incident_evidence_sources SET
	display_order=5,
	url='https://vocesdelsurunidas.org/incidentes/portal-de-la-gran-aldea-fue-atacado-nuevamente-e-inhabilitado-por-mas-de-40-horas/',
	publisher_name='Voces del Sur / IPYS Venezuela',
	published_at=DATE '2020-10-23',
	published_at_raw='Visible page date: 23 October 2020; article lead identifies an IPYS Venezuela report dated 11 October',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 4,032-character article, its substantive hero image and all three exact embedded October X cards/media inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["A retrospective final paragraph reports that La Gran Aldea registered a DDoS attack on 10 September 2020", "the retrospective paragraph reports up to 700 spam visits per minute, collapse of the server and almost two days offline", "the article primarily documents a separate October legal/DMCA takedown and its headline and more-than-40-hour figure do not describe the September DDoS"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"ca586ce459050b81fe4216bdf834539d22c8e7a0506339cb0031c4f435e4405e"},{"hero_image":"screenshot of La Gran Aldea article about Haiman El Troudi; October context, not DDoS telemetry","render_sha256":"0e8846ee8d22dcbd61f17fbe4c094a9d29192384e520b3fc8b393b9773989779"},{"x_status":"1314976023126171650","account":"IPYS Venezuela / @ipysvenezuela","timestamp_utc":"2020-10-10T17:08:09.000Z","browser_verdict":"exact card visible; separate October false-copyright outage","screenshot_sha256":"02b4507a9fbbed12f62a2e6b58a304d89856352157afeaabad09bb6dad019bab","attachment":"mobile 404 screenshot; no September evidence","attachment_sha256":"216549a7cba1275d14d7785117e95fd12e810d60d43fca1d0f9239ac123f3c9e"},{"x_status":"1315346716267294720","account":"La Gran Aldea / @lagranaldea","timestamp_utc":"2020-10-11T17:41:09.000Z","browser_verdict":"exact card visible; separate October reputation/legal episode","screenshot_sha256":"26108035fffd211639337394b917969b933b51e87c6067358785cb2d5b6241cc","attachment":"Google result screenshot about Haiman El Troudi; no September evidence","attachment_sha256":"103ff7d573b0e8cf63256510a3abcf756220abbf2fff2023b32204cb9f12f84e"},{"x_status":"1315395623491981315","account":"La Gran Aldea / @lagranaldea","timestamp_utc":"2020-10-11T20:55:30.000Z","browser_verdict":"exact card visible; recovery from separate October episode","screenshot_sha256":"d4571e923f9eee72d61729cd152c787b869b00e5d49f0b21a1a2c30d368890b5","attachment":"generic portal-active graphic for October episode","attachment_sha256":"5b0aca91cff7c198d160916ec42a3b812db578581a30afeadfdbb2bc5f2b5158"}]'::jsonb,
	uncertainty_explanation='The September evidence is one retrospective paragraph in an article principally about a distinct October legal/DMCA takedown. The paragraph does not publish server logs or independent traffic telemetry.',
	relevance_explanation='Useful later corroboration for the reported September duration and traffic rate only; the headline, main body and three embedded X posts belong to the separate October episode.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='9NjFxRjjREHT7RlMUZ53_';

UPDATE incident_evidence_sources SET
	display_order=2,
	publisher_name='IPYS Venezuela',
	published_at=DATE '2020-09-12',
	published_at_raw='12 September 2020 in the reviewed record; live article body currently blocked by Cloudflare, exact day not independently exposed by the challenge page',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact browser URL displayed a Cloudflare human-verification challenge; exact title and later report citation inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='primary',
	confidence_level='medium',
	supported_claims='["The exact IPYS alert title identifies a DDoS against La Gran Aldea that impeded organic reader access", "Voces Confinadas: Informe 2.0 cites this exact IPYS URL for its report that most requests came from Venezuelan IP addresses at an average of about 700 visits per minute", "the currently visible challenge page does not expose the article body, source media or underlying telemetry"]'::jsonb,
	traceability='[{"inspection":"exact URL visibly rendered only a Cloudflare verification challenge","checked_at":"2026-09-01","challenge_screenshot_sha256":"d97ec9e222791a0b4dddcb45393aee0a21953e4088b8493d409e02e8a9780ed0"},{"corroboration":"Voces Confinadas: Informe 2.0 page 36 visually inspected; it cites this exact URL for the Venezuelan-IP and approximately-700-visits-per-minute figures","report_pdf_sha256":"4d5dfab5fbe7a6eb19aa876e9d403a4b2511fb2296b60e162f7bf35ff4cd8f0f","page_screenshot_sha256":"a8c0567dadad7af5d2d032e9c5b8bbe44b06466b5a1ddfa7c38afb1796e28360"},{"archive_check":"Wayback CDX timed out and Common Crawl returned a gateway timeout; no archived body was located"}]'::jsonb,
	uncertainty_explanation='The live body and its media are not presently observable because of Cloudflare. Later reporting preserves the claims but does not provide raw request logs, an exact recovery timestamp or independent telemetry.',
	relevance_explanation='Target-specific institutional alert and source cited for the traffic-origin/rate details, retained with medium confidence because its live body is unavailable.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='DpjIXZTsiwsCaMFSy5gMx';

UPDATE incident_evidence_sources SET
	display_order=3,
	publisher_name='TalCual',
	published_at=DATE '2020-09-11',
	published_at_raw='Visible byline/date: TalCual, 11 September 2020',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 4,851-character article, exact embedded victim X card and generic hero image inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Contemporaneously reports La Gran Aldea saying on 11 September that its portal was under DDoS attack and access was limited", "quotes the exact first-party X statement and says the outlet was working to restore normal access", "does not report Venezuelan IP origin, approximately 700 requests per minute or a two-day duration"]'::jsonb,
	traceability='[{"inspection":"full live page and visible publication date rendered/read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"4c64e9d967c1fc17906d025f60a5a86e304317d00a370638853dda63da955241"},{"hero_image":"generic terminal/filesystem stock image reused from a 2019 upload; not incident evidence","render_sha256":"2fcc594f8103642808844f46182a2da25403bab887887a441f19599c4ae869fa"},{"x_status":"1304472949534191616","account":"La Gran Aldea / @lagranaldea","timestamp_utc":"2020-09-11T17:32:41.000Z","browser_verdict":"exact verified-account card visibly rendered; DDoS and limited-access first-party statement","screenshot_sha256":"5062fa711d38e8e351e6770ff063b37cd8605a22cd072dfbea03a7f9f8a73170","media":"none"}]'::jsonb,
	uncertainty_explanation='Contemporaneous but derivative of the victim post; no independent technical observations or traffic metrics are published.',
	relevance_explanation='Live contemporaneous corroboration and an accurate republication of the exact first-party statement.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='MzvAHRSk3qPLGmx9AO0o-';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row89-x-lagranaldea-20200911','s7OT_fxdSGCYVNRKlOOiu',1,'https://x.com/lagranaldea/status/1304472949534191616','Nuestro portal está recibiendo un ataque DDoS','La Gran Aldea (@lagranaldea)',DATE '2020-09-11','Exact status timestamp: 2020-09-11T17:32:41.000Z',transaction_timestamp(),'Exact official embed card visibly rendered and inspected by Root on 2026-09-01 UTC','social_media','primary','high',NULL,'["La Gran Aldea stated that its portal was receiving a DDoS attack", "the victim stated that access to the page was limited and that its team was working to overcome the situation"]'::jsonb,'[{"inspection":"exact official X embed card visibly rendered; verified La Gran Aldea account, complete text and timestamp visible","checked_at":"2026-09-01","screenshot_sha256":"5062fa711d38e8e351e6770ff063b37cd8605a22cd072dfbea03a7f9f8a73170","media":"no attachment"}]'::jsonb,'High confidence that the victim publicly reported an ongoing DDoS and limited access. The post contains no start time, end time, request count, IP geography, logs or actor attribution.','Strongest first-party evidence for occurrence and availability impact.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row89-espacio-publico-20200913','s7OT_fxdSGCYVNRKlOOiu',4,'https://espaciopublico.ong/atacan-al-sitio-web-de-la-gran-aldea/','Atacan al sitio web de La Gran Aldea','Espacio Público',DATE '2020-09-13','Visible page date: 13 September 2020',transaction_timestamp(),'Full live 3,466-character page, exact embedded victim X card and exact linked Espacio Público X card inspected by Root on 2026-09-01 UTC','media_report','corroborating','medium',NULL,'["Quotes La Gran Aldea reporting the DDoS and limited access on 11 September", "states that the portal returned online a short time later"]'::jsonb,'[{"inspection":"full live page and visible date rendered/read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"aa4950419fa0e3967c23ceb7708a469c7ea7966dd6e8765c32a09179a262ad8a"},{"x_status":"1304472949534191616","account":"La Gran Aldea / @lagranaldea","timestamp_utc":"2020-09-11T17:32:41.000Z","browser_verdict":"exact first-party card visible","screenshot_sha256":"5062fa711d38e8e351e6770ff063b37cd8605a22cd072dfbea03a7f9f8a73170"},{"x_status":"1304481130326953984","account":"Espacio Público / @espaciopublico","timestamp_utc":"2020-09-11T18:05:24.000Z","browser_verdict":"exact card visible; derivative report quoting the victim","screenshot_sha256":"e39e37d7e6e7976d033ac47c26f74c732ca65f34ca05ce45a8e290fc02691e19","media":"quoted first-party card only"}]'::jsonb,'Derivative of the victim post and provides no telemetry. Its short-recovery wording conflicts with later reports of approximately two days of impairment.','Contemporaneous target-specific corroboration and an explicit, though imprecise, recovery statement.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row89-redesayuda-informe20','s7OT_fxdSGCYVNRKlOOiu',6,'https://redesayuda.org/wp-content/uploads/2021/09/informe2.0-v4.pdf','Voces confinadas: Informe 2.0','RedesAyuda / Open Internet',NULL,'Report published in 2021; live URL path contains 2021/09, exact publication day not established',transaction_timestamp(),'Live 3.61 MB PDF downloaded; target page 36 and footnotes 105-106 visually inspected by Root on 2026-09-01 UTC','security_research','corroborating','medium',NULL,'["Reports that La Gran Aldea disclosed a DDoS beginning 10 September and that access was impeded for two days", "reports that most requests came from Venezuelan IP addresses at an average of approximately 700 visits per minute", "footnotes show that occurrence derives from the exact victim X post and traffic details derive from the IPYS alert"]'::jsonb,'[{"inspection":"complete live PDF downloaded; page 36 and exact footnotes visually inspected","checked_at":"2026-09-01","pdf_sha256":"4d5dfab5fbe7a6eb19aa876e9d403a4b2511fb2296b60e162f7bf35ff4cd8f0f","page_36_screenshot_sha256":"a8c0567dadad7af5d2d032e9c5b8bbe44b06466b5a1ddfa7c38afb1796e28360"}]'::jsonb,'Useful synthesis, but derivative of the victim post and IPYS alert and does not publish raw server/provider telemetry. Its two-day account conflicts with Espacio Público saying the portal returned shortly afterward.','Preserves the most specific report of duration, IP geography and request rate with explicit source footnotes.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row89-freedom-house-2021','s7OT_fxdSGCYVNRKlOOiu',7,'https://freedomhouse.org/country/venezuela/freedom-net/2021','Venezuela: Freedom on the Net 2021 Country Report','Freedom House',DATE '2021-09-20','JSON-LD datePublished: 20 September 2021 18:44; modified 23 September 2021 16:42',transaction_timestamp(),'Full live 71,054-character report and target paragraph/footnote inspected by Root on 2026-09-01 UTC','public_record','corroborating','medium',NULL,'["Reports that La Gran Aldea was targeted by a DDoS attack in September 2020", "its footnote quotes and links the exact 11 September first-party X statement"]'::jsonb,'[{"inspection":"full live report, target passage, footnote and JSON-LD dates rendered/read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"c755fe8aaa737d36b2f93af8c1ae91916d45d2a4b20564b7015d72a4dc74eac0"}]'::jsonb,'Strong independent publisher but derivative of the victim post for this event; it does not validate traffic metrics, duration, operator or attribution.','Independent later corroboration that a September DDoS was publicly reported.',transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incidents SET
	title='La Gran Aldea reportó un ataque DDoS que limitó el acceso a su portal (septiembre de 2020)',
	description='La Gran Aldea informó el 11 de septiembre de 2020 que su portal recibía un ataque DDoS y que el acceso estaba limitado. IPYS Venezuela y el informe posterior Voces Confinadas: Informe 2.0 situaron el inicio el 10 de septiembre y reportaron solicitudes mayoritariamente desde direcciones IP venezolanas, un promedio aproximado de 700 visitas por minuto y cerca de dos días de afectación. La duración es conflictiva: Espacio Público dijo que el portal volvió al aire poco tiempo después del aviso del 11 de septiembre. No se publicaron registros del servidor ni telemetría independiente, no se identificó al operador y no hay evidencia pública de acceso interno, alteración o exposición de datos. Los artículos sobre Gustavo Perdomo y Jorge Giménez pertenecen al incidente distinto de noviembre de 2023 y fueron retirados de esta descripción.',
	updated_at=transaction_timestamp()
WHERE id='s7OT_fxdSGCYVNRKlOOiu';

UPDATE incident_date_summaries SET probable_start_date=DATE '2020-09-10',publicly_reported_at=DATE '2020-09-11',attacker_claimed_at=NULL,ransom_deadline=NULL,official_statement_date=DATE '2020-09-11',primary_timeline_date=DATE '2020-09-10',best_estimated_incident_date_confidence='medium',updated_at=transaction_timestamp() WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu';

UPDATE incident_chronology_events SET sequence=1,occurred_at=DATE '2020-09-10',event_date_raw='Later IPYS/RedesAyuda reporting: start on 10 September 2020; first-party public post was 11 September',event_type='other',description='IPYS Venezuela y RedesAyuda situaron retrospectivamente el inicio del ataque DDoS el 10 de septiembre. La publicación de la víctima no precisa una hora de inicio y no se preservó telemetría independiente.',updated_at=transaction_timestamp() WHERE id='D9HfuNtq7QDebGmsE_SHC';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2020-09-11',event_date_raw='Exact victim X status: 2020-09-11T17:32:41Z',event_type='publication',description='La Gran Aldea informó en su cuenta verificada que el portal recibía un ataque DDoS, que el acceso estaba limitado y que trabajaba para superar la situación.',updated_at=transaction_timestamp() WHERE id='NDGqUeSTD5M5ZKwjmk1Aa';
UPDATE incident_chronology_events SET sequence=3,occurred_at=DATE '2020-09-12',event_date_raw='Conflicting recovery accounts: Espacio Público says shortly after the 11 September post; IPYS/RedesAyuda report approximately two days',event_type='remediation',description='La recuperación no tiene una hora verificable: Espacio Público dijo que el portal volvió al aire poco tiempo después del aviso del 11 de septiembre, mientras IPYS/RedesAyuda describieron aproximadamente dos días de acceso afectado.',updated_at=transaction_timestamp() WHERE id='4ttTqwH2bLLsBtUztgtxL';
UPDATE incident_chronology_events SET sequence=4,occurred_at=DATE '2020-09-13',event_date_raw='Contemporaneous reporting from 11-13 September 2020',event_type='publication',description='TalCual, IPYS Venezuela y Espacio Público difundieron el reporte. TalCual y Espacio Público reproducen la declaración de la víctima; IPYS es la fuente citada posteriormente para las métricas de tráfico.',updated_at=transaction_timestamp() WHERE id='LyvtJsJMYZOSYgqld_rNc';

UPDATE incident_attackers SET
	incident_role='unknown',
	observed_summary='No se identificó públicamente al operador ni se recuperó una reivindicación. La ubicación venezolana reportada para direcciones IP de solicitudes no constituye atribución del actor.',
	attribution_confidence='unknown',
	attribution_basis=NULL,
	claim_source_id=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu' AND attacker_id='UFclUDqtixWulbmulGaQ-';

UPDATE incident_classifications SET category='availability',subcategory='distributed_denial_of_service',confidence_level='medium',rationale='La víctima describió públicamente un ataque DDoS y acceso limitado. Las fuentes posteriores son coherentes con una afectación de disponibilidad, pero no se publicaron registros del servidor, proveedor ni telemetría independiente.',source_id='audit-row89-x-lagranaldea-20200911',updated_at=transaction_timestamp() WHERE id='ced16a57-5f93-49cf-9be7-df4cf5203b42';
UPDATE incident_vectors SET vector='attrition',vector_detail='La víctima describió un DDoS; IPYS/RedesAyuda reportaron solicitudes automatizadas, mayoría de IP venezolanas y unas 700 visitas por minuto. No se publicaron botnet, capa/protocolo, registros ni medición independiente.',confidence_level='medium',source_id='audit-row89-x-lagranaldea-20200911',updated_at=transaction_timestamp() WHERE id='ca9ac05a-6691-4ff8-b09b-5a484b047da7';

UPDATE incident_impacts SET
	exfiltration_claimed=false,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["portal de noticias lagranaldea.com", "servidor o servicio de alojamiento web"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='La Gran Aldea reportó acceso limitado a su portal durante un ataque DDoS. IPYS/RedesAyuda describieron aproximadamente dos días de afectación y unas 700 visitas por minuto; Espacio Público dijo que el portal volvió poco tiempo después, por lo que la duración exacta permanece en conflicto. No existe evidencia pública de acceso interno, alteración o exposición de datos.',
	service_disrupted=true,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=true,
	data_impacted=NULL,
	people_impacted=true,
	systems_impacted=true,
	money_impacted=NULL,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='denial_non_critical',
	information_impact='unknown',
	recoverability='regular',
	affected_scope='organization',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='El acceso a un medio privado fue limitado durante un DDoS reportado y luego restablecido. La duración exacta es conflictiva y no existe evidencia pública de compromiso de datos, infraestructura crítica o impacto financiero.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu';

UPDATE incident_verifications SET
	has_official_statement=true,
	strongest_source_url='https://x.com/lagranaldea/status/1304472949534191616',
	missing_evidence_items='["registros del servidor o del proveedor de alojamiento", "telemetría independiente sobre volumen, capa, origen y duración", "hora exacta de inicio y recuperación", "cuerpo o archivo directamente accesible de la alerta IPYS", "identificación técnica o reivindicación del operador"]'::jsonb,
	conflicting_evidence_items='["Espacio Público dijo que el portal volvió poco tiempo después del aviso del 11 de septiembre; IPYS/RedesAyuda describieron cerca de dos días de afectación desde el 10 de septiembre", "el título y las más de 40 horas de Voces del Sur corresponden al episodio legal/DMCA de octubre; sólo su párrafo retrospectivo final describe el DDoS de septiembre", "TalCual confirma el DDoS y acceso limitado, pero no publica las métricas de IP venezolanas ni 700 visitas por minuto", "los artículos sobre Gustavo Perdomo y Jorge Giménez pertenecen al DDoS distinto de noviembre de 2023 y fueron contaminación de esta fila"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast, un source helper Luna/xhigh/Fast y un challenge helper Luna/xhigh/Fast revisaron individualmente la fila; Root trató sus resultados como propuestas y volvió a inspeccionar el grafo y cada fuente.", "Root renderizó completos Voces del Sur, TalCual, Espacio Público y Freedom House; la URL IPYS mostró una verificación Cloudflare. La página 36 del PDF de RedesAyuda fue descargada y revisada visualmente con sus notas al pie.", "Root renderizó individualmente las tarjetas exactas 1304472949534191616 y 1304481130326953984 para septiembre y las tres tarjetas exactas de octubre expuestas por Voces del Sur. La primera tarjeta de La Gran Aldea es evidencia primaria; la tarjeta de Espacio Público es derivada; las tres de octubre pertenecen a otro episodio.", "Root inspeccionó por separado la imagen editorial de Voces, la imagen genérica de TalCual y los tres adjuntos X de octubre. Ninguno aporta telemetría del DDoS de septiembre; el estado primario de septiembre no tiene adjunto.", "No hay duplicado entre los 360 registros. La fila de noviembre de 2023 comparte víctima pero tiene fechas, publicaciones y hechos distintos; no se recomienda eliminar ningún incidente."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-089-r5;source-helper:gpt-5.6-luna/xhigh/cli-089-source-r6;challenge:gpt-5.6-luna/xhigh/cli-089-source-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 88 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')<>7 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='s7OT_fxdSGCYVNRKlOOiu')<>4 THEN RAISE EXCEPTION 'Batch 88 row 89 final graph count'; END IF;
END $$;

COMMIT;
