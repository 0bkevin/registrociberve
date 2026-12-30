\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = '_Sv247H41DZLCE3n6F8l6') <> 1 THEN
		RAISE EXCEPTION 'batch-007 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = '_Sv247H41DZLCE3n6F8l6') <> 6 THEN
		RAISE EXCEPTION 'batch-007 evidence precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET url = 'https://citizenlab.ca/research/packrat-report/',
	title = 'Packrat: Seven Years of a South American Threat Actor',
	publisher_name = 'Citizen Lab, University of Toronto',
	published_at = DATE '2015-12-08',
	published_at_raw = 'December 8, 2015; John Scott-Railton, Morgan Marquis-Boire, Claudio Guarnieri, Marion Marschalek',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: canonical live report, detailed sections, and publication metadata inspected',
	evidence_purpose = 'primary', confidence_level = 'high',
	supported_claims = '["campaña regional de malware, phishing y desinformación en Ecuador, Argentina, Venezuela y Brasil, rastreada hasta al menos 2008", "RAT CyberGate, XtremeRAT, AlienSpy y Adzok, infraestructura y técnicas regionales documentadas", "sitios y organizaciones ficticias orientadas a Venezuela y su diáspora", "probable patrocinio estatal evaluado sin atribución a un gobierno", "no se encontraron víctimas venezolanas individualizadas ni evidencia de que PanCaliente, Venezuela365 o Chavistas24 distribuyeran malware o phishing"]'::jsonb,
	traceability = '["Primary Citizen Lab technical report", "Report PDF and indicators repository", "Infrastructure, malware samples, victim/target interviews and explicit limitations"]'::jsonb,
	uncertainty_explanation = 'La evidencia técnica/victimaria más sistemática corresponde a otros países. Para Venezuela identifica infraestructura temática y posibles operaciones de desinformación, pero no víctimas concretas o infección confirmada por PanCaliente/Chavistas24.',
	relevance_explanation = 'Fuente primaria y más fuerte para existencia, alcance regional, familias, técnicas, fechas, atribución probabilística y límites venezolanos.',
	language = 'en', updated_at = transaction_timestamp()
WHERE id = 'yzLi03SSWRluuFt-SbZZF';

UPDATE incident_evidence_sources
SET title = '“Packrat” Threat Group Targets Latin America',
	publisher_name = 'SecurityWeek',
	published_at_raw = 'December 9, 2015; Eduard Kovacs',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article inspected',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["resume la actividad regional desde 2008, familias RAT y posible patrocinio estatal", "distingue actividad venezolana principalmente asociada con sitios falsos/información y actividad ecuatoriana con phishing más claro", "deriva sus hallazgos del informe Citizen Lab"]'::jsonb,
	traceability = '["Reputable secondary technical press", "Directly dependent on Citizen Lab"]'::jsonb,
	uncertainty_explanation = 'No aporta víctima o artefacto venezolano independiente. La afirmación secundaria sobre AlienSpy en el Android de Nisman se limita por Citizen Lab: el sample Windows no podía infectar ese teléfono.',
	relevance_explanation = 'Corroboración secundaria útil por distinguir el alcance venezolano, sin independencia técnica.',
	updated_at = transaction_timestamp()
WHERE id = '-A30tluOawjZJlIuOu4lW';

UPDATE incident_evidence_sources
SET title = 'Revealed: Mystery 7-year cyberspy campaign in Latin America',
	publisher_name = 'The Register', published_at = DATE '2015-12-10',
	published_at_raw = '10 December 2015; John Leyden',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live redirect followed to canonical article and body inspected',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["resume objetivos regionales, malware/phishing, sitios y redes falsas y probable patrocinio estatal", "incluye Venezuela dentro del alcance regional reportado", "deriva del informe Citizen Lab"]'::jsonb,
	traceability = '["Secondary technical journalism", "Links to Citizen Lab primary report"]'::jsonb,
	uncertainty_explanation = 'No aporta prueba venezolana independiente. Su mención de 2007 cede ante la base más fuerte de Citizen Lab: actividad rastreada al menos a 2008.',
	relevance_explanation = 'Corroboración del alcance regional, con fecha y dependencia corregidas.',
	updated_at = transaction_timestamp()
WHERE id = 'vt_4mTEsmWuRSC9oEMdxt';

UPDATE incident_evidence_sources
SET title = 'Cyberspy group targets South American political figures, journalists',
	publisher_name = 'PCWorld / IDG', published_at = DATE '2015-12-09',
	published_at_raw = 'December 9, 2015; Lucian Constantin',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article inspected',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["resume objetivos regionales en Argentina, Ecuador, Venezuela y posiblemente Brasil", "describe phishing, RAT y organizaciones políticas venezolanas falsas", "mantiene insuficiente la evidencia para atribuir a un gobierno específico"]'::jsonb,
	traceability = '["Reputable IDG technical press", "Citizen Lab-based synthesis", "Computerworld copy is same IDG story"]'::jsonb,
	uncertainty_explanation = 'No identifica víctima o infección venezolana ni aporta análisis técnico independiente de Citizen Lab.',
	relevance_explanation = 'Corroboración derivada del alcance regional y límites de atribución.',
	updated_at = transaction_timestamp()
WHERE id = 'BQtaLDNLIqBcaL5_SHO-2';

UPDATE incident_evidence_sources
SET title = 'Se descubre una operación de ciberespionaje de 7 años en Latinoamérica',
	publisher_name = 'Securelist / Kaspersky', published_at = DATE '2015-12-14',
	published_at_raw = '14 diciembre 2015; byline genérico',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: stored domain failed to resolve/render; indexed article text and Wayback CDX capture availability checked, no archive body rendered',
	evidence_purpose = 'context', confidence_level = 'low',
	supported_claims = '["sinopsis derivada del informe Packrat sobre países, RAT/phishing y probable patrocinio estatal"]'::jsonb,
	traceability = '["Direct URL currently unavailable", "Historical captures listed by Wayback CDX", "Article cites secondary coverage and Citizen Lab-derived reporting"]'::jsonb,
	uncertainty_explanation = 'La página no fue accesible directamente y su lenguaje amplio sobre sitios opositores que distribuyen malware contradice el límite venezolano explícito de Citizen Lab.',
	relevance_explanation = 'Se conserva como contexto histórico derivado, no como corroboración técnica o venezolana.',
	updated_at = transaction_timestamp()
WHERE id = 'v94Ot1XoKqYqZbirirL9m';

UPDATE incident_evidence_sources
SET title = 'Packrat malware targets dissidents, journalists in South America, Citizen Lab finds',
	publisher_name = 'CBC News / Associated Press',
	published_at = DATE '2015-12-09',
	published_at_raw = 'Posted Dec 09, 2015 12:29 PM AST; Associated Press',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: exact live CBC article rendered and body visibly inspected in T3 browser',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta la campaña, capacidades de recopilación RAT, víctimas/objetivos ecuatorianos y actividad desde 2008", "identifica PanCaliente como sitio venezolano ficticio orientado a audiencias políticas", "no identifica víctima o compromiso venezolano"]'::jsonb,
	traceability = '["Associated Press report via CBC", "Citizen Lab-based coverage", "Other AP copies are same-wire availability only"]'::jsonb,
	uncertainty_explanation = 'No es evidencia técnica independiente y su formulación sobre spyware en el teléfono de Nisman requiere el límite primario: el sample Windows no podía infectar Android.',
	relevance_explanation = 'Corrobora la campaña y distingue el sitio falso venezolano de víctimas técnicas comprobadas.',
	updated_at = transaction_timestamp()
WHERE id = 'SYZPVtN0mmCxKxvlwxCH3';

UPDATE incidents
SET title = 'Campaña regional “Packrat” de malware, phishing y desinformación con operaciones dirigidas a públicos venezolanos (desde 2008)',
	description = 'Citizen Lab publicó el 8 de diciembre de 2015 un informe sobre Packrat, una campaña regional observada en Argentina, Ecuador, Brasil y Venezuela y rastreada hasta al menos 2008. El informe documenta malware/RAT, phishing y operaciones de desinformación. En Venezuela identifica organizaciones y sitios ficticios dirigidos a públicos opositores y de la diáspora, pero no identifica víctimas venezolanas concretas ni halló evidencia de que PanCaliente, Venezuela365 o Chavistas24 distribuyeran malware o phishing. La selección de objetivos y persistencia hacen plausible un patrocinio estatal, sin atribución concluyente a ningún gobierno. No se infiere intrusión, exfiltración o impacto operacional en una entidad venezolana concreta.',
	updated_at = transaction_timestamp()
WHERE id = '_Sv247H41DZLCE3n6F8l6';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2008-01-01', publicly_reported_at = DATE '2015-12-08',
	attacker_claimed_at = NULL, official_statement_date = NULL,
	primary_timeline_date = DATE '2008-01-01', best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6';

UPDATE victims
SET name = 'Periodistas, activistas, opositores y figuras políticas de América Latina (objetivos venezolanos no identificados individualmente)',
	industry = 'periodismo, sociedad civil y política', updated_at = transaction_timestamp()
WHERE id = 'xloPUeA3UEeNPG5Qo8pQ7';
UPDATE incident_victims
SET name = 'Periodistas, activistas, opositores y figuras políticas de América Latina (objetivos venezolanos no identificados individualmente)',
	industry = 'periodismo, sociedad civil y política', updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6' AND victim_id = 'xloPUeA3UEeNPG5Qo8pQ7';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'Citizen Lab documenta técnicamente una campaña regional de RAT, phishing, infraestructura y desinformación. La clasificación es alta a nivel regional; la evidencia venezolana se limita principalmente a infraestructura/organizaciones ficticias sin víctima o infección local identificada.',
	source_id = 'yzLi03SSWRluuFt-SbZZF', updated_at = transaction_timestamp()
WHERE id = '12c63948-56a8-42dd-8ed1-0b552e4b11fe';

UPDATE incident_vectors
SET vector = 'email_phishing',
	vector_detail = 'Citizen Lab demuestra phishing por correo/SMS, documentos/enlaces maliciosos y sitios falsos en la campaña regional. No se estableció el vector contra una víctima venezolana concreta, y PanCaliente/Chavistas24 no fueron demostrados como entrega de malware o phishing.',
	confidence_level = 'medium', source_id = 'yzLi03SSWRluuFt-SbZZF',
	updated_at = transaction_timestamp()
WHERE id = '1d1d08da-89a8-486b-aa26-a80b0234811b';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["dispositivos objetivo de la campaña regional", "cuentas de correo y webmail", "sitios web y perfiles sociales ficticios", "infraestructura de mando y control"]'::jsonb,
	exposed_data_types = '["capacidades RAT de comunicaciones, correo, pulsaciones y audio/vídeo", "recopilación observada en casos regionales no venezolanos"]'::jsonb,
	impact_description = 'Citizen Lab documentó infecciones, phishing y capacidades de espionaje en la campaña regional. La confidencialidad, datos, personas y sistemas se consideran afectados a ese nivel, pero no se confirmó exposición, infección o víctima venezolana concreta. Los sitios venezolanos PanCaliente, Venezuela365 y Chavistas24 no fueron demostrados como vectores de malware/phishing y podrían corresponder a desinformación u otras funciones desconocidas.',
	service_disrupted = false, confidentiality_impacted = true,
	integrity_impacted = NULL, availability_impacted = NULL,
	data_impacted = true, people_impacted = true, systems_impacted = true,
	money_impacted = NULL, service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'unknown',
	information_impact = 'suspected', recoverability = 'unknown',
	affected_scope = 'cross_sector', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Campaña regional persistente de espionaje y desinformación con víctimas/casos confirmados fuera de Venezuela; no hay víctima, exposición o compromiso venezolano individualizado, por lo que no procede severidad alta local.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6';

UPDATE attackers
SET actor_type = 'state_linked',
	profile_summary = 'Packrat es el nombre asignado por Citizen Lab a una campaña regional de malware, phishing y desinformación. Citizen Lab consideró más probable el patrocinio de uno o más actores estatales por persistencia, selección de objetivos y recursos, pero no atribuyó concluyentemente la operación a un gobierno.',
	known_malware_types = '["remote access trojan", "spyware"]'::jsonb,
	known_malware_families = '["CyberGate", "XtremeRAT", "AlienSpy", "Adzok"]'::jsonb,
	known_attack_vectors = '["email phishing", "SMS phishing", "malicious documents and links", "fake websites", "disinformation"]'::jsonb,
	updated_at = transaction_timestamp()
WHERE id = 'VC1DRxEdE-EKLoLXd-cyO';

UPDATE incident_attackers
SET incident_role = 'suspected_actor',
	observed_summary = 'Citizen Lab agrupó infraestructura, muestras y campañas bajo el nombre Packrat. El patrocinio estatal es una evaluación probabilística y no identifica a Venezuela ni a otro gobierno como operador.',
	attribution_confidence = 'low', attribution_basis = 'researcher_assessment',
	claim_source_id = 'yzLi03SSWRluuFt-SbZZF', updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6' AND attacker_id = 'VC1DRxEdE-EKLoLXd-cyO';

UPDATE incident_chronology_events
SET occurred_at = DATE '2008-01-01',
	event_date_raw = 'Year-level estimate: earliest known sample compiled 24 December 2008; timestamp could theoretically be falsified',
	event_type = 'discovery',
	description = 'Citizen Lab rastrea la infraestructura y muestras de Packrat hasta al menos 2008; no encontró víctimas confirmadas del periodo 2008–2013.',
	updated_at = transaction_timestamp()
WHERE id = 'QT5TgdFqEnREBRWtJbne7';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-01-01',
	event_date_raw = 'Year-level 2014 activity', event_type = 'compromise',
	description = 'La campaña intentó comprometer a Alberto Nisman y Jorge Lanata y activó infraestructura con orientación ecuatoriana/venezolana. El sample Windows no podía infectar el teléfono Android de Nisman; en Venezuela no se identifica una infección concreta.',
	updated_at = transaction_timestamp()
WHERE id = 'Bxnstv7U7gtenlyTiOEmU';

UPDATE incident_chronology_events
SET occurred_at = DATE '2015-12-08', event_date_raw = 'Citizen Lab publication date: December 8, 2015',
	event_type = 'disclosure',
	description = 'Citizen Lab publica “Packrat: Seven Years of a South American Threat Actor” y documenta alcance regional, técnicas, atribución probabilística y límites venezolanos.',
	updated_at = transaction_timestamp()
WHERE id = 'uzWz_xfUnvy8Zhw-BbMqu';

UPDATE incident_chronology_events
SET occurred_at = DATE '2015-12-10', event_date_raw = '10 December 2015',
	event_type = 'disclosure',
	description = 'The Register publica cobertura secundaria de la investigación Citizen Lab.',
	updated_at = transaction_timestamp()
WHERE id = 'oWDbbnY6xpq17YBK73nMg';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://citizenlab.ca/research/packrat-report/',
	missing_evidence_items = '["víctimas venezolanas individualizadas", "artefactos técnicos de infección o phishing contra una persona/entidad venezolana", "exposición de datos venezolana confirmada", "función comprobada de PanCaliente/Venezuela365/Chavistas24", "atribución concluyente a un gobierno"]'::jsonb,
	conflicting_evidence_items = '["Citizen Lab no encontró evidencia de que PanCaliente, Venezuela365 o Chavistas24 distribuyeran malware/phishing, aunque algunas fuentes secundarias lo generalizan.", "Citizen Lab rastrea la actividad a al menos 2008; The Register menciona 2007 sin una base más fuerte.", "El sample AlienSpy Windows asociado al caso Nisman no podía infectar su Android, pese a formulaciones secundarias sobre malware en el teléfono."]'::jsonb,
	analyst_notes = '["Las seis fuentes almacenadas fueron inspeccionadas individualmente; todas las secundarias dependen sustancialmente de Citizen Lab.", "Securelist no resolvió/renderizó; se conserva solo como contexto con capturas listadas pero no inspeccionadas.", "No hay URL X/Twitter adjunta, por lo que la regla de post exacto no aplica.", "La fecha 2008-01-01 es un marcador de precisión anual; la muestra más antigua fue compilada el 24 de diciembre.", "La campaña regional es el nivel correcto: no se deben fabricar registros venezolanos individuales sin víctimas identificadas.", "No existe otro registro Packrat ni duplicado; N33, Bandidos y campañas posteriores son distintas."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_014_packrat',
	updated_at = transaction_timestamp()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6';

DELETE FROM record_translations
WHERE record_id IN (
	'_Sv247H41DZLCE3n6F8l6',
	'_Sv247H41DZLCE3n6F8l6:xloPUeA3UEeNPG5Qo8pQ7',
	'xloPUeA3UEeNPG5Qo8pQ7',
	'VC1DRxEdE-EKLoLXd-cyO',
	'12c63948-56a8-42dd-8ed1-0b552e4b11fe',
	'1d1d08da-89a8-486b-aa26-a80b0234811b',
	'QT5TgdFqEnREBRWtJbne7',
	'Bxnstv7U7gtenlyTiOEmU',
	'uzWz_xfUnvy8Zhw-BbMqu',
	'oWDbbnY6xpq17YBK73nMg',
	'yzLi03SSWRluuFt-SbZZF',
	'-A30tluOawjZJlIuOu4lW',
	'vt_4mTEsmWuRSC9oEMdxt',
	'BQtaLDNLIqBcaL5_SHO-2',
	'v94Ot1XoKqYqZbirirL9m',
	'SYZPVtN0mmCxKxvlwxCH3'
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
		RAISE EXCEPTION 'batch-007 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
