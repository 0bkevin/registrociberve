\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id IN (
		'n33-leonardo-padron-twitter-2011-09',
		'n33-luis-carlos-diaz-twitter-2011-09',
		'n33-nelson-bocaranda-twitter-2011-09'
	)) <> 3 THEN
		RAISE EXCEPTION 'batch-002 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'n33-leonardo-padron-twitter-2011-09',
		'n33-luis-carlos-diaz-twitter-2011-09',
		'n33-nelson-bocaranda-twitter-2011-09'
	)) <> 3 THEN
		RAISE EXCEPTION 'batch-002 evidence precondition failed';
	END IF;
END $$;

-- Leonardo Padrón: victim-specific AP interview and IPYS chronology establish
-- the occurrence/date/impact, while the exact vector and forensic actor remain unknown.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-n33-leonardo-padron-twitter-2011-09-2',
	'n33-leonardo-padron-twitter-2011-09', 2,
	'https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/',
	'Chavez critics find themselves under hack attack',
	'CBS News / Associated Press', DATE '2011-09-27', 'September 27, 2011 / 3:08 PM EDT / AP',
	transaction_timestamp(), '2026-08-30 UTC: live article visibly inspected in T3 collaborative browser',
	'media_report', 'primary', 'high',
	'["entrevista directa con Leonardo Padrón", "robo de contraseña y bloqueo de su cuenta de Twitter", "publicaciones no autorizadas", "tres días para bloquear la cuenta", "recuperación posterior de cuentas de correo", "reivindicación pública de N33 a escala de campaña", "phishing considerado probable por Twitter y Google a escala de campaña"]'::jsonb,
	'["AP direct victim interview"]'::jsonb,
	'La nota no demuestra el señuelo o vector específico de Padrón, no cuantifica de forma inequívoca las cuentas de correo y no confirma copia o publicación de contenido privado.',
	'Fuente con testimonio directo de la víctima y detalles operativos del incidente.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-leonardo-padron-twitter-2011-09-3',
	'n33-leonardo-padron-twitter-2011-09', 3,
	'https://ipysvenezuela.org/wp-content/uploads/2013/05/Ipys_Informe_2010_2011.pdf',
	'Reporte anual de libertad de prensa 2010-2011',
	'IPYS Venezuela', NULL, 'Informe 2010-2011; PDF creado 2013-04-06; caso 178 fechado 4 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: PDF descargado y texto de las páginas 247-248 inspeccionado',
	'public_record', 'timeline', 'high',
	'["cuenta de Leonardo Padrón hackeada el 1 de septiembre de 2011", "llamada intimidatoria posterior", "denuncia de Padrón y Berenice Gómez ante el CICPC el 4 de septiembre", "atribución pública de varios hackeos a N33"]'::jsonb,
	'["PDF pp. 247-248, caso 178"]'::jsonb,
	'IPYS registra la fecha y denuncia, pero no ofrece registros técnicos ni prueba forense del vector o del operador.',
	'Monitoreo venezolano con fecha y testimonio de la víctima.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-nelson-bocaranda-twitter-2011-09-2',
	'n33-nelson-bocaranda-twitter-2011-09', 2,
	'https://ipysvenezuela.org/wp-content/uploads/2013/05/Ipys_Informe_2010_2011.pdf',
	'Reporte anual de libertad de prensa 2010-2011',
	'IPYS Venezuela', NULL, 'Informe 2010-2011; PDF creado 2013-04-06; caso 178 fechado 4 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: PDF descargado y texto de las páginas 247-248 inspeccionado',
	'public_record', 'contradiction', 'high',
	'["N33 anunció el 4 de septiembre de 2011 que atacaría a Nelson Bocaranda y Alberto Federico Ravell en los días siguientes", "el informe contemporáneo documenta intención/objetivo, no una toma ya completada de la cuenta de Bocaranda"]'::jsonb,
	'["PDF pp. 247-248, caso 178"]'::jsonb,
	'La fuente no demuestra que un ataque posterior nunca ocurriera; sí contradice el uso del 2 de septiembre como fecha de una toma individual completada.',
	'Contexto contemporáneo esencial para limitar el posterior calificativo de CPJ de Bocaranda como víctima.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Pro-government hackers hound Venezuelan journalists',
	published_at = DATE '2012-08-29',
	published_at_raw = 'August 29, 2012',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live CPJ article inspected; official PDF/Spanish version checked where applicable',
	evidence_purpose = CASE incident_id
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'corroborating'::evidence_purpose
		ELSE 'primary'::evidence_purpose
	END,
	supported_claims = CASE incident_id
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN '["Leonardo Padrón como víctima", "N33 se atribuyó públicamente el hackeo de la cuenta de Padrón", "campaña venezolana de apropiación de cuentas", "amenazas posteriores"]'::jsonb
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN '["testimonio de Luis Carlos Díaz de que N33 hackeó su cuenta de Twitter varias veces durante el año anterior", "campaña de N33 y amenazas contra periodistas venezolanos"]'::jsonb
		ELSE '["CPJ describe a Nelson Bocaranda como otra víctima de hackeo en la campaña N33", "campaña venezolana de apropiación de cuentas"]'::jsonb
	END,
	uncertainty_explanation = CASE incident_id
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'CPJ respalda víctima y reivindicación, pero no proporciona la fecha exacta, vector individual, acceso a material privado ni atribución forense; AP e IPYS aportan los detalles de fecha e impacto.'
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN 'El testimonio es retrospectivo y no aporta fechas individuales, artefactos de cuenta, duración, método, acceso a mensajes privados ni atribución forense.'
		ELSE 'CPJ llama a Bocaranda víctima, pero no aporta fecha, artefacto, declaración directa, impacto, recuperación o método; IPYS solo documentó que era un objetivo anunciado para el futuro.'
	END,
	relevance_explanation = CASE incident_id
		WHEN 'n33-leonardo-padron-twitter-2011-09' THEN 'Corroboración investigativa de alta calidad para víctima/campaña/actor reclamante.'
		WHEN 'n33-luis-carlos-diaz-twitter-2011-09' THEN 'Fuente principal por contener el testimonio directo de Díaz, aunque publicado retrospectivamente.'
		ELSE 'Fuente principal de la identificación posterior de Bocaranda como víctima reportada; no es prueba técnica.'
	END,
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-leonardo-padron-twitter-2011-09',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'n33-nelson-bocaranda-twitter-2011-09'
) AND display_order = 1;

UPDATE incidents
SET title = 'N33 se atribuye la toma de la cuenta de Twitter del escritor Leonardo Padrón',
	description = 'El 1 de septiembre de 2011, el escritor venezolano Leonardo Padrón perdió el acceso a su cuenta de Twitter y desde ella se publicaron mensajes no autorizados. Padrón dijo a Associated Press que alguien robó su contraseña, lo bloqueó y que también tuvo que recuperar cuentas de correo. IPYS registró que denunció el hecho ante el CICPC el 4 de septiembre. N33 se atribuyó públicamente la campaña, pero no existe atribución forense. Twitter y Google consideraron el phishing probable para la campaña; no se publicó el señuelo o vector específico de Padrón ni se confirmó exfiltración de contenido privado.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-leonardo-padron-twitter-2011-09';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2011-09-01',
	publicly_reported_at = DATE '2011-09-05',
	primary_timeline_date = DATE '2011-09-01',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09';

UPDATE victims SET name = 'Leonardo Padrón', updated_at = transaction_timestamp()
WHERE id = 'victim-leonardo-padron';
UPDATE incident_victims SET name = 'Leonardo Padrón', updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09' AND victim_id = 'victim-leonardo-padron';

UPDATE incident_classifications
SET rationale = 'El testimonio directo recogido por AP, la fecha registrada por IPYS y la corroboración de CPJ establecen una toma de la cuenta de Twitter con publicaciones no autorizadas. La clasificación es de alta confianza, sin extenderla al vector o a una atribución forense.',
	source_id = 'audit-src-n33-leonardo-padron-twitter-2011-09-2',
	updated_at = transaction_timestamp()
WHERE id = '963d1b0a-699b-471c-9163-a12bdd1a4adc';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Twitter y Google consideraron el phishing probable para la campaña, y AP documentó una contraseña robada y cuentas de correo comprometidas. No se publicó el señuelo ni existe prueba forense del vector específico usado contra Leonardo Padrón.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '9abb0b2f-dd3e-4f78-86d8-86a7e74747bb';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = true,
	affected_system_types = '["cuenta de Twitter", "cuentas de correo electrónico"]'::jsonb,
	exposed_data_types = '["credencial de Twitter comprometida"]'::jsonb,
	impact_description = 'AP documentó el robo de la contraseña, el bloqueo de la cuenta de Twitter, publicaciones no autorizadas, tres días para bloquear la cuenta y la recuperación posterior de cuentas de correo. Esto confirma impacto de disponibilidad, integridad y credenciales. Ninguna fuente específica confirma que mensajes, fotos u otro contenido privado de Padrón fueran copiados o publicados.',
	confidentiality_impacted = NULL,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'denial_non_critical',
	information_impact = 'credentials',
	recoverability = 'extended',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La víctima perdió el control de Twitter, sufrió publicaciones no autorizadas y recuperó cuentas de correo después de varios días. El alcance fue personal/no crítico y no hay exfiltración privada confirmada.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'N33 se atribuyó públicamente la campaña y CPJ lo vinculó específicamente con la cuenta de Padrón. Se conserva como actor reclamante, no como operador forense o estatal confirmado.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-n33-leonardo-padron-twitter-2011-09-2',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09' AND attacker_id = 'attacker-n33';

UPDATE incident_verifications
SET strongest_source_url = 'https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/',
	missing_evidence_items = '["registro técnico o publicación original preservada de la cuenta", "señuelo/vector individual", "alcance del acceso a correo y mensajes privados", "atribución forense o judicial"]'::jsonb,
	conflicting_evidence_items = '["Las fuentes sitúan el comunicado de N33 entre el 2 y el 3 de septiembre; el 2 se conserva como fecha de la reivindicación de campaña.", "Las fuentes difieren o no precisan el número y tiempo de recuperación de las cuentas de correo."]'::jsonb,
	analyst_notes = '["La fuente CPJ almacenada y las nuevas fuentes AP/CBS e IPYS fueron inspeccionadas individualmente.", "Espacio Público y OAS/IACHR también fueron revisados como corroboración; Americas Quarterly es derivado de CPJ.", "No existe una URL X/Twitter almacenada ni se recuperó un post histórico específico; ningún estado HTTP de X se usó como prueba.", "Registro individual distinto y miembro de la campaña N33 agregada; no es duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_004_leonardo',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-leonardo-padron-twitter-2011-09';

-- Luis Carlos Díaz: CPJ contains direct retrospective victim testimony, but the
-- campaign anchor date and actor-claim role were not victim-specific.
UPDATE incidents
SET title = 'Luis Carlos Díaz atribuye a N33 intrusiones repetidas en su cuenta de Twitter',
	description = 'En una entrevista publicada por el CPJ el 29 de agosto de 2012, el periodista y bloguero venezolano Luis Carlos Díaz afirmó que N33 había hackeado su cuenta de Twitter varias veces durante el año anterior. El CPJ documentó una campaña más amplia de apropiación de cuentas y amenazas vinculada públicamente con N33. No se han establecido las fechas exactas de los casos de Díaz, el método técnico, la duración de cualquier pérdida de control, el acceso a mensajes privados, la exfiltración de datos ni una atribución forense.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-luis-carlos-diaz-twitter-2011-09';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2012-08-29',
	attacker_claimed_at = NULL,
	primary_timeline_date = NULL,
	best_estimated_incident_date_confidence = 'low',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09';

UPDATE victims SET name = 'Luis Carlos Díaz', updated_at = transaction_timestamp()
WHERE id = 'victim-luis-carlos-diaz';
UPDATE incident_victims SET name = 'Luis Carlos Díaz', updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09' AND victim_id = 'victim-luis-carlos-diaz';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'Luis Carlos Díaz declaró directamente al CPJ que N33 había hackeado su Twitter varias veces. Esto sustenta una intrusión reportada con confianza media, pero no aporta fechas, artefactos de cuenta ni detalles técnicos.',
	source_id = 'audit-src-n33-luis-carlos-diaz-twitter-2011-09-1',
	updated_at = transaction_timestamp()
WHERE id = '0c720462-6589-46f9-a9e6-d9faf59d82fc';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'No se publicó un método técnico específico para las intrusiones relatadas por Luis Carlos Díaz. El phishing y el registro de pulsaciones fueron hipótesis de la campaña general, no hallazgos forenses de este caso.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'a976f1d2-5bcb-4818-ac7c-2c97e0fc7a6c';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["cuenta de Twitter"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	service_disrupted = false,
	impact_description = 'Díaz relató al CPJ intrusiones repetidas en su cuenta de Twitter, pero la fuente no documenta publicaciones no autorizadas, bloqueo, duración, acceso a mensajes privados ni copia de datos. `service_disrupted=false` se usa como valor requerido por el esquema; la disponibilidad real es desconocida.',
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = NULL,
	people_impacted = true,
	systems_impacted = true,
	service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La víctima reportó intrusiones repetidas, pero no hay fecha, duración, pérdida de servicio o acceso a información privada documentados. El alcance conocido es una sola persona.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09';

UPDATE incident_attackers
SET incident_role = 'attributed_actor',
	observed_summary = 'Luis Carlos Díaz atribuyó las intrusiones repetidas a N33 en una entrevista con CPJ. Esta es atribución de la víctima dentro del contexto de campaña, no una reivindicación específica preservada ni atribución forense.',
	attribution_confidence = 'medium',
	attribution_basis = 'victim_statement',
	claim_source_id = 'audit-src-n33-luis-carlos-diaz-twitter-2011-09-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09' AND attacker_id = 'attacker-n33';

UPDATE incident_verifications
SET strongest_source_url = 'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	missing_evidence_items = '["fechas exactas de cada intrusión", "artefactos o publicaciones históricas de la cuenta", "duración y recuperación", "vector individual", "evidencia de acceso a mensajes privados", "atribución forense o policial"]'::jsonb,
	conflicting_evidence_items = '["El comunicado del 2 de septiembre de 2011 reclamó otros casos y la campaña, pero no se verificó que nombrara a Díaz específicamente.", "Fuentes contemporáneas corroboran amenazas contra Díaz, pero no confirman independientemente cada intrusión retrospectiva descrita a CPJ."]'::jsonb,
	analyst_notes = '["La única fuente almacenada fue inspeccionada individualmente; las versiones española/PDF confirman la fecha pero no son fuentes independientes.", "Knight Center, Espacio Público, IPYS, OAS/IACHR y AP fueron revisados como contexto o corroboración de amenazas/campaña y sus límites se conservaron.", "No hay URL X/Twitter almacenada ni se utilizó un post específico como prueba.", "Registro individual distinto y relacionado con la campaña agregada N33; no es duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_005_luis_carlos',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-luis-carlos-diaz-twitter-2011-09';

-- Nelson Bocaranda: CPJ's later victim description is retained, but IPYS's
-- contemporaneous record shows only a future-target announcement as of 4 September.
UPDATE incidents
SET title = 'Nelson Bocaranda figura como víctima reportada de la campaña N33 (fecha individual no establecida)',
	description = 'El CPJ identificó en 2012 al periodista venezolano Nelson Bocaranda como otra víctima de hackeo dentro de la campaña N33. Sin embargo, el registro contemporáneo de IPYS del 4 de septiembre de 2011 solo documentó que N33 anunció que atacaría a Bocaranda en los días siguientes. No se encontró fecha de una toma completada, declaración directa de Bocaranda, publicación no autorizada, pérdida de acceso, recuperación, mecanismo técnico ni copia de datos. El registro se conserva como identificación posterior de una víctima reportada, no como confirmación forense de una toma individual.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-nelson-bocaranda-twitter-2011-09';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2012-08-29',
	attacker_claimed_at = NULL,
	primary_timeline_date = NULL,
	best_estimated_incident_date_confidence = 'low',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-nelson-bocaranda-twitter-2011-09';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'CPJ describe posteriormente a Bocaranda como víctima de hackeo, pero no aporta artefactos ni fecha; IPYS documentó contemporáneamente solo que N33 lo anunció como objetivo futuro. Se retiene la clasificación como incidente reportado con confianza media.',
	source_id = 'audit-src-n33-nelson-bocaranda-twitter-2011-09-1',
	updated_at = transaction_timestamp()
WHERE id = '36b3d23e-eb4c-4363-b42a-ade32804ba74';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'No existe evidencia victimaria o forense del vector usado contra Nelson Bocaranda. El phishing y el registro de pulsaciones fueron hipótesis de la campaña general.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '7e4a7aca-35de-41a2-aac4-c71b35b62a55';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["cuenta de Twitter reportada como afectada"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	service_disrupted = false,
	impact_description = 'CPJ describe a Bocaranda como víctima de hackeo, pero ninguna fuente revisada documenta publicaciones no autorizadas, pérdida de control, duración, acceso a mensajes privados o copia de datos. `service_disrupted=false` es el valor requerido por el esquema; la disponibilidad real no está establecida.',
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = NULL,
	people_impacted = true,
	systems_impacted = NULL,
	service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-nelson-bocaranda-twitter-2011-09';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Existe una identificación posterior de Bocaranda como víctima y una amenaza contemporánea, pero no se ha demostrado impacto operativo individual, pérdida de acceso o exposición de información.',
	confidence_level = 'low',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-nelson-bocaranda-twitter-2011-09';

UPDATE incident_attackers
SET incident_role = 'suspected_actor',
	observed_summary = 'IPYS registró que N33 anunció a Bocaranda como objetivo futuro y CPJ lo describió después como víctima. Se conserva N33 como actor sospechado en el contexto de campaña, no como autor confirmado de una toma individual.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-n33-nelson-bocaranda-twitter-2011-09-2',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-nelson-bocaranda-twitter-2011-09' AND attacker_id = 'attacker-n33';

UPDATE incident_verifications
SET strongest_source_url = 'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	missing_evidence_items = '["fecha de una toma individual completada", "declaración directa o artefacto histórico de Bocaranda", "publicaciones no autorizadas o pérdida de acceso", "vector, duración y recuperación", "evidencia de acceso a datos", "atribución forense"]'::jsonb,
	conflicting_evidence_items = '["IPYS documentó a Bocaranda como objetivo anunciado para días posteriores, mientras CPJ lo describió en 2012 como víctima sin detalles del caso.", "La tabla anual contemporánea de Espacio Público no incluye a Bocaranda y AP no lo nombra; esto limita la corroboración, pero no demuestra que el evento no ocurriera."]'::jsonb,
	analyst_notes = '["La fuente CPJ almacenada y la nueva fuente IPYS fueron inspeccionadas individualmente.", "Espacio Público, AP/CBS y Americas Quarterly se revisaron como contexto; AQ deriva de CPJ.", "No hay un post X histórico almacenado. El perfil actual de Bocaranda fue inspeccionado solo para identidad y no prueba el evento.", "El incidente Bocaranda de 2016 es distinto; este registro se relaciona con la campaña agregada N33 y no es duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_006_nelson',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-nelson-bocaranda-twitter-2011-09';

DELETE FROM record_translations
WHERE record_id IN (
	'n33-leonardo-padron-twitter-2011-09',
	'963d1b0a-699b-471c-9163-a12bdd1a4adc',
	'9abb0b2f-dd3e-4f78-86d8-86a7e74747bb',
	'victim-leonardo-padron',
	'audit-src-n33-leonardo-padron-twitter-2011-09-1',
	'n33-luis-carlos-diaz-twitter-2011-09',
	'0c720462-6589-46f9-a9e6-d9faf59d82fc',
	'a976f1d2-5bcb-4818-ac7c-2c97e0fc7a6c',
	'victim-luis-carlos-diaz',
	'audit-src-n33-luis-carlos-diaz-twitter-2011-09-1',
	'n33-nelson-bocaranda-twitter-2011-09',
	'36b3d23e-eb4c-4363-b42a-ade32804ba74',
	'7e4a7aca-35de-41a2-aac4-c71b35b62a55',
	'audit-src-n33-nelson-bocaranda-twitter-2011-09-1'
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
	) refs;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-002 produced % dangling evidence references', dangling_count;
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'n33-leonardo-padron-twitter-2011-09',
		'n33-luis-carlos-diaz-twitter-2011-09',
		'n33-nelson-bocaranda-twitter-2011-09'
	)) <> 6 THEN
		RAISE EXCEPTION 'batch-002 final evidence count failed';
	END IF;
END $$;

COMMIT;
