-- STAGED ONLY: row 167 proposal reconstructed 2026-09-03; not executed against any database.
-- One incident only: QytqLv_c8jB6pY3EyC7by / ledger row 167.
-- Verdict: retain with material corrections; no incident, source, victim or relationship deletion.
-- Firecrawl: the Root orchestrator used authenticated page extraction as a reading aid for all
-- three stored pages (Publimetro cache hit, Notigram cache hit, Check Point cache hit; one credit
-- each). Browser inspection remains authoritative for X and media; extraction cannot authenticate
-- an account, provide target telemetry, or prove the underlying claim.
-- Duplicate scan: all 360 incident rows were evaluated read-only. The only exact victim/entity
-- overlap is the distinct 2024-08-16 MPPD leak-claim record 9ASyjgkTVnfbc4jpnSn2f.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>2
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>1
	THEN RAISE EXCEPTION 'Staged row 167 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='QytqLv_c8jB6pY3EyC7by'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR (record_id LIKE 'QytqLv_c8jB6pY3EyC7by:%' AND record_type<>'incident_victim'))<>26
	THEN RAISE EXCEPTION 'Staged row 167 expected 26 changed incident-local translations'; END IF;
END $$;

-- Invalidate only incident-local translations whose source fields are corrected below.
DELETE FROM record_translations
WHERE record_id='QytqLv_c8jB6pY3EyC7by'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
	OR (record_id LIKE 'QytqLv_c8jB6pY3EyC7by:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='Anonymous y Cyber Hunters reclamaron un ataque contra el sitio del MPPD (mindefensa.gob.ve)',
	description='El 5 de agosto de 2024, la cuenta @White_Hunters, identificada públicamente como ASTRA/Cyber Hunters, publicó en X un reclamo que nombró mindefensa.gob.ve entre cinco sitios de las Fuerzas Armadas Bolivarianas supuestamente comprometidos, atribuyéndolo a CyberHuntersOp y Anonymous. Publimetro y Notigram reprodujeron el reclamo; Check Point Research corroboró únicamente la existencia de una campaña más amplia contra sitios gubernamentales. No se verificaron de forma independiente la caída de mindefensa.gob.ve, el método utilizado, la duración, la intrusión en sistemas internos ni el acceso o filtración de datos.',
	updated_at=transaction_timestamp()
WHERE id='QytqLv_c8jB6pY3EyC7by';

-- Move stored rows out of the final ordinal range before inserting the new primary source.
UPDATE incident_evidence_sources
SET display_order=display_order+10
WHERE incident_id='QytqLv_c8jB6pY3EyC7by';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,archived_url,language,created_at,updated_at)
VALUES
('audit-row167-whitehunters-1820524622192038076','QytqLv_c8jB6pY3EyC7by',1,
'https://x.com/White_Hunters/status/1820524622192038076',
'@White_Hunters reclamó que cinco sitios de las Fuerzas Armadas Bolivarianas fueron comprometidos',
'@White_Hunters / ASTRA / CYBER HUNTERS',DATE '2024-08-05',
'Exact X snowflake 2024-08-05T18:17:48.299Z; visible card time 6:17 PM on 5 Aug 2024',
transaction_timestamp(),
'Exact status opened directly and through the Notigram embed in real Chromium; account, display name, text, named domains and visible date inspected; HTTP status was not used as proof',
'threat_actor_claim','primary','low','Venezuela',
$j$["The rendered account publicly claimed that @CyberHuntersOp and #Anonymous had compromised five Bolivarian Armed Forces sites", "the visible post named dgim.mil.ve, mindefensa.gob.ve, ejercito.mil.ve, aviacion.mil.ve and armada.mil.ve", "the post establishes the wording and date of the actor claim, not the truth of compromise, outage, mechanism, duration, causality or data impact"]$j$::jsonb,
	$j$[{"inspection":"direct X page and Notigram embedded card visibly rendered in Chromium; HTTP status was never used as X proof"},{"account":"visible display name ASTRA / CYBER HUNTERS; handle @White_Hunters"},{"browser_result":"visible text names CyberHuntersOp and Anonymous and lists five domains"},{"media":"four original attachments were separately inspected: Armada sha256 14b0b15898b397422a8f99fc236cf0c5e890af158f8d0929aaf6e3f68a8238da; Aviación ebe1a6687c096b27ae68fa60d4e6ebb853d8bbf1c07696238e5786f85c525e75; DGCIM 89f1478ffd0ba612e23ae1da96df87871fcd074ee00e1962813187292b6984a5; Ejército abe97c61a7a63eee0d12b4d9406de2dd923046a38bfc93197922f9c4bb4e6db7; none is MPPD-specific"},{"archive":"no usable exact-X archive recovered; Notigram preserves the embed"},{"firecrawl":"not used for X; Firecrawl cannot replace rendered account/text/date/media inspection"}]$j$::jsonb,
'The account is self-presented and actor-controlled. The post does not authenticate the account, prove that any named site was unavailable or compromised, identify DDoS/defacement, or establish internal access or data exposure.',
'Strongest direct provenance for the existence, wording, date and named MPPD-domain claim; not independent technical confirmation.',
NULL,'es',transaction_timestamp(),transaction_timestamp());

UPDATE incident_evidence_sources
SET display_order=2,
	title='Cyber Hunters y Anonymous reclamaron que sitios de las Fuerzas Armadas venezolanas fueron comprometidos',
	publisher_name='Valeria Calderón / Notigram',
	published_at=DATE '2024-08-05',
	published_at_raw='Metadata 2024-08-05T23:00:58Z; visible article date 5 August 2024',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete article rendered in Chromium, including author, metadata, body and embedded exact X card',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["The article names the Ministerio del Poder Popular para la Defensa and mindefensa.gob.ve among five military/government sites", "it reports the Cyber Hunters/Anonymous claim and reproduces the claim as actor-supplied information", "the article embeds exact X status 1820524622192038076, which was separately opened and rendered", "it does not independently establish outage, DDoS, defacement, duration, internal access or data exposure"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live article and embedded status visibly rendered in Chromium"},{"identity":"Valeria Calderón / Notigram; site account @Notigram; metadata 2024-08-05T23:00:58Z"},{"embedded_x":"@White_Hunters status 1820524622192038076 visibly rendered; see separate primary evidence row"},{"independence":"separate editorial outlet, but same actor-supplied campaign narrative; not independent technical corroboration"},{"firecrawl":"authenticated cache-hit extraction succeeded with one credit and 15422 characters; used only to aid full-page reading"}]$j$::jsonb,
	uncertainty_explanation='The article uses actor declarations for the compromise/takedown wording and supplies no target telemetry, official response, duration or technical method. Its embedded X post is primary claim provenance, not proof of the underlying event.',
	relevance_explanation='Retain as a contemporary secondary report and as the page that preserves the exact primary X claim; change its current primary purpose to corroborating.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='dqdUvsSjtaxt7Ot3X5pkT';

UPDATE incident_evidence_sources
SET display_order=3,
	title='Publimetro informó un reclamo de Anonymous y Cyber Hunters sobre sitios militares venezolanos',
	publisher_name='Ignacio Gómez Villaseñor / Publimetro México',
	published_at=DATE '2024-08-05',
	published_at_raw='Metadata 2024-08-05T12:57:12-06:00; modified one second later',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live article rendered in Chromium; title, byline, metadata, body and substantive illustration inspected; no exact X card embedded in this page',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["The article reports that Cyber Hunters and Anonymous claimed at least five Venezuelan military sites, including the MPPD, were compromised or taken down", "it documents circulation of the actor claim during the broader August campaign", "it provides no independent target measurement, technical method, duration, internal-access evidence or data-leak evidence"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live page visibly rendered in Chromium; generic site X link was not treated as an exact status"},{"identity":"Ignacio Gómez Villaseñor / Publimetro México; metadata 2024-08-05T12:57:12-06:00"},{"lineage":"editorial report is separate from Notigram but relies on the same public actor narrative"},{"firecrawl":"authenticated cache-hit extraction succeeded with one credit and 5206 characters; used only to aid full-page reading"}]$j$::jsonb,
	uncertainty_explanation='This is secondary reporting of an actor claim. The page does not validate the MPPD target condition, DDoS, defacement, causality, duration, internal access or data impact.',
	relevance_explanation='Retain as contemporary corroboration that the claim was publicly reported; do not treat it as technical or official confirmation.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='RXKlKLQsPMJwrwp9AdknX';

UPDATE incident_evidence_sources
SET display_order=4,
	title='Check Point Research documentó la campaña #OpVenezuela y ataques generales contra sitios ministeriales',
	publisher_name='Tomer Spungin / Check Point Research',
	published_at=DATE '2024-08-13',
	published_at_raw='Article date 13 August 2024; author Tomer Spungin',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full article text extracted with authenticated Firecrawl; the Root orchestrator had already inspected all six original figures independently during review of earlier records in the same campaign',
	source_category='security_research', evidence_purpose='context', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["Check Point Research documents a broader #OpVenezuela campaign and public claims of DDoS/hacking against Venezuelan government sites", "the article refers generally to Presidency and ministry websites as targets", "the article does not specifically name MPPD or mindefensa.gob.ve and supplies no target-specific telemetry or official confirmation"]$j$::jsonb,
	traceability=$j$[{"inspection":"full article text read and all six original figures independently inspected by the Root orchestrator during prior same-campaign reviews"},{"identity":"Tomer Spungin / Check Point Research; published 2024-08-13T14:34:18Z"},{"independence":"independent security-research publisher from the two media reports, but target-specific content is generic and campaign-level"},{"firecrawl":"authenticated cache-hit extraction succeeded with one credit and 8507 characters; used only as a reading aid and not as target telemetry"}]$j$::jsonb,
	uncertainty_explanation='The source is useful for campaign context but does not identify MPPD as an individual target, authenticate the actor claims, establish a target-specific method or prove an outage/data event.',
	relevance_explanation='Retain only as broader campaign context; correct the current target-specific corroboration wording.',
	archived_url=NULL, language='en', updated_at=transaction_timestamp()
WHERE id='wBBhrscZjXFJkRaDYYQWU';

UPDATE incident_date_summaries
SET probable_start_date=NULL,
	publicly_reported_at=DATE '2024-08-05',
	attacker_claimed_at=DATE '2024-08-05',
	ransom_deadline=NULL,
	official_statement_date=NULL,
	primary_timeline_date=DATE '2024-08-05',
	best_estimated_incident_date_confidence='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='QytqLv_c8jB6pY3EyC7by';

UPDATE incident_chronology_events
SET sequence=1,
	occurred_at=DATE '2024-08-05',
	event_date_raw='Exact @White_Hunters status 1820524622192038076 visibly dated 5 August 2024 at 6:17 PM; computed snowflake timestamp 2024-08-05T18:17:48.299Z',
	event_type='claim',
	description='@White_Hunters, presentada como ASTRA/CYBER HUNTERS, publicó un reclamo que nombró mindefensa.gob.ve junto con otros cuatro portales militares y atribuyó el supuesto compromiso a CyberHuntersOp y Anonymous. El estado demuestra el reclamo, no la caída, el mecanismo, la duración, la causalidad ni una intrusión confirmada.',
	updated_at=transaction_timestamp()
WHERE id='7744668f5fceede524bb6';

DELETE FROM incident_chronology_events
WHERE id='995734f9f62c735474774' AND incident_id='QytqLv_c8jB6pY3EyC7by';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row167-media-report-20240805','QytqLv_c8jB6pY3EyC7by',2,DATE '2024-08-05',
'Publimetro metadata 2024-08-05T18:57:12Z; Notigram metadata 2024-08-05T23:00:58Z',
'publication',
'Publimetro y Notigram informaron el reclamo y nombraron al MPPD/mindefensa.gob.ve. Son reportes secundarios del mismo reclamo; no constituyen verificación técnica independiente.',
transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers
SET aliases=$j$["#Anonymous","@YourAnonCentral"]$j$::jsonb,
	incident_role='claimed_actor',
	observed_summary='El estado exacto de @White_Hunters/ASTRA atribuye el reclamo a @CyberHuntersOp y #Anonymous. Esto documenta una atribución pública, pero no autentica la cuenta como Anonymous ni demuestra ejecución, causalidad, DDoS, acceso o impacto.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='actor_claim',
	claim_source_id='audit-row167-whitehunters-1820524622192038076', updated_at=transaction_timestamp()
WHERE incident_id='QytqLv_c8jB6pY3EyC7by' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

INSERT INTO incident_attackers
(incident_id,attacker_id,name,aliases,incident_role,observed_summary,observed_malware_type,observed_malware_family,observed_variant,created_at,updated_at,attribution_confidence,attribution_basis,claim_source_id)
VALUES
('QytqLv_c8jB6pY3EyC7by','pcUsH_IKGdLyiovuK9clD','Cyber Hunters',
$j$["@White_Hunters","@CyberHuntersOp","ASTRA"]$j$::jsonb,
'claimed_actor',
'El estado exacto de @White_Hunters se presenta como ASTRA/CYBER HUNTERS y atribuye el reclamo a @CyberHuntersOp junto con #Anonymous. La relación conserva la atribución como reclamo de actor y no como atribución forense.',
NULL,NULL,NULL,transaction_timestamp(),transaction_timestamp(),'low','actor_claim','audit-row167-whitehunters-1820524622192038076');

UPDATE incident_classifications
SET category='availability',
	subcategory='service_disruption_claim',
	is_primary=true,
	confidence_level='medium',
	rationale='El estado exacto y dos informes contemporáneos documentan un reclamo específico sobre mindefensa.gob.ve. No confirman que el portal estuviera caído, el método, la causalidad, la duración ni una intrusión; la clasificación se conserva como reclamo de disponibilidad.',
	source_id='audit-row167-whitehunters-1820524622192038076', updated_at=transaction_timestamp()
WHERE id='fbe12fe2-e31f-433e-acd7-c7ed21a476b4';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='Las fuentes describen compromiso o caída y la campaña general incluye alegaciones de DDoS, pero no se verificó para mindefensa.gob.ve DDoS, desfiguración, explotación, credenciales ni otro mecanismo.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='76e18003-8e7c-4e76-aabc-de84eeb0a403';

UPDATE incident_impacts
SET exfiltration_claimed=false,
	exfiltration_confirmed=false,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types=$j$["sitio web o portal público mindefensa.gob.ve, según el reclamo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='Las fuentes demuestran un reclamo público que nombró mindefensa.gob.ve, pero no verifican una caída, duración, desfiguración, intrusión, acceso a sistemas internos o datos. No se documentaron usuarios, personas, registros, costo ni funciones operativas afectadas. service_disrupted=false permanece sólo por la restricción no nula del esquema y no significa que no hubiera interrupción.',
	service_disrupted=false,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=NULL,
	data_impacted=NULL,
	people_impacted=NULL,
	systems_impacted=NULL,
	money_impacted=NULL,
	service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='QytqLv_c8jB6pY3EyC7by';

UPDATE incident_severity_assessments
SET severity_level='low',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='single_system',
	critical_service_impact='unknown',
	public_confidence_impact='limited',
	rationale='La evidencia se limita a un reclamo sobre un portal público específico. No se demostró interrupción, duración, efecto en funciones esenciales, alcance interno, acceso, datos, personas, costo o daño persistente.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='QytqLv_c8jB6pY3EyC7by';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://x.com/White_Hunters/status/1820524622192038076',
	missing_evidence_items=$j$["telemetría o una observación independiente que establezca si mindefensa.gob.ve estuvo indisponible y durante cuánto tiempo", "evidencia técnica que distinga DDoS, desfiguración, explotación u otro mecanismo", "confirmación oficial del MPPD o respuesta contemporánea autenticada", "autenticación independiente de @White_Hunters, @CyberHuntersOp y la relación operativa con Anonymous", "evidencia de acceso a sistemas internos, alteración, exfiltración o datos afectados"]$j$::jsonb,
	conflicting_evidence_items=$j$["El X exacto y los dos medios documentan un reclamo, pero no prueban la condición real del objetivo", "Check Point Research sólo aporta contexto general de campaña y no nombra específicamente al MPPD/mindefensa.gob.ve", "la captura archivada de una página MPPD del 6 de agosto muestra contenido renderizable después del reclamo, pero no permite inferir el estado de la raíz durante el reclamo ni demuestra causalidad"]$j$::jsonb,
	analyst_notes=$j$["Se revisó exclusivamente el incidente QytqLv_c8jB6pY3EyC7by y sus tres fuentes almacenadas; se añadió como propuesta separada el X exacto 1820524622192038076 que Notigram incrusta.", "Veredicto Publimetro: conservar como reporte secundario contemporáneo; soporta la circulación del reclamo y el nombre MPPD, no la caída, DDoS, intrusión ni datos.", "Veredicto Notigram: conservar como reporte secundario; renombrar su propósito a corroborating y separar el X incrustado como fuente primaria.", "Veredicto Check Point: conservar únicamente como contexto de campaña; el texto completo y las seis figuras originales fueron revisados, pero la fuente no nombra específicamente al MPPD.", "X browser: @White_Hunters/ASTRA/CYBER HUNTERS, texto visible con CyberHuntersOp y Anonymous, cinco dominios incluidos y fecha visible 5 Aug 2024 6:17 PM; la cuenta es self-presented y el post prueba sólo el reclamo.", "Los cuatro adjuntos originales visibles del X corresponden a Armada, Aviación, DGCIM y Ejército; ninguno es específico del MPPD. Se registraron sus cuatro hashes SHA-256 en la trazabilidad de la fuente.", "MPPD en vivo devolvió 503/bloqueo durante la comprobación. Wayback renderizó una subpágina MPPD el 6 de agosto de 2024; es corroboración limitada de disponibilidad posterior, no prueba de la interrupción reclamada.", "Firecrawl: extracción autenticada cache-hit de Publimetro, Notigram y Check Point, un crédito por página; se usó sólo como ayuda de lectura y no sustituye Chromium para X/media ni aporta telemetría.", "El escaneo de duplicados evaluó las 360 filas. 9ASyjgkTVnfbc4jpnSn2f comparte MPPD/mindefensa.gob.ve pero es un reclamo posterior de filtración del 16 de agosto, no este reclamo de sitio del 5 de agosto; no es duplicado.", "Eliminación-candidatura: no. El reclamo tiene URL primaria exacta, dos reportes contemporáneos y objetivo explícito; se corrige a claim-only en vez de eliminar. La única eliminación propuesta en este archivo es la línea cronológica sin fuente del 30 de agosto, no un incidente ni una fuente."]$j$::jsonb,
	review_recommendation='retain_with_material_corrections_claim_only; do not describe as confirmed outage, DDoS, intrusion or data exposure',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='QytqLv_c8jB6pY3EyC7by';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>2
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='QytqLv_c8jB6pY3EyC7by')<>2
	THEN RAISE EXCEPTION 'Staged row 167 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='QytqLv_c8jB6pY3EyC7by'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QytqLv_c8jB6pY3EyC7by')
		OR (record_id LIKE 'QytqLv_c8jB6pY3EyC7by:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 167 expected zero changed incident-local translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_attackers a LEFT JOIN incident_evidence_sources e
		ON e.id=a.claim_source_id AND e.incident_id=a.incident_id
		WHERE a.incident_id='QytqLv_c8jB6pY3EyC7by' AND a.claim_source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 167 dangling attacker source'; END IF;
END $$;

COMMIT;
