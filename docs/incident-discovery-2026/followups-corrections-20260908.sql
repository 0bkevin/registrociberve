-- Fifteen individually reviewed follow-ups, 2026-09-08. LOCAL ONLY.
-- Input: preserved scope-followup dump, then blackout and adversarial deltas.
-- Evidence research is in the fifteen owner packets; this is an explicit application manifest.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
DO $$ BEGIN
 IF current_database()<>'incident_registry_scope_followup_20260908_test' THEN
  RAISE EXCEPTION 'Use only the named local reviewed database';
 END IF;
END $$;
LOCK TABLE attackers, incident_attackers, incident_chronology_events, incident_classifications, incident_date_summaries, incident_evidence_sources, incident_impacts, incident_severity_assessments, incident_submissions, incident_vectors, incident_verifications, incident_victims, incidents, record_correction_reports, record_translations, victims IN SHARE ROW EXCLUSIVE MODE;
CREATE TEMP TABLE followup_before(table_name text PRIMARY KEY,rows jsonb) ON COMMIT DROP;
CREATE TEMP TABLE followup_patch(table_name text,key_name text,id text,vals jsonb,PRIMARY KEY(table_name,id)) ON COMMIT DROP;
INSERT INTO followup_patch SELECT * FROM jsonb_to_recordset($patch$ [
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "ZERY3QpFnFaM1xKZ0gt0x",
		"vals": {
			"registry_status": "excluded",
			"registry_reason_code": "duplicate_record",
			"registry_reason": "Duplicado de IbISe63LmwqifGSslOdws: las fuentes describen el mismo episodio de indisponibilidad de presidencia.gob.ve observado el 1 y 2 de agosto de 2024, sin evidencia de otro evento el 29 de agosto. Se excluye del conteo principal; se preservan la fila, sus fuentes y relaciones, sin eliminación ni fusión.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "ItKOkD4lOVEbH6puUooMj",
		"vals": {
			"registry_status": "excluded",
			"registry_reason_code": "duplicate_record",
			"registry_reason": "Duplicado de v42LSGfpbVEBlqV9138Mb: ambas filas describen el mismo reclamo de Cyber Hunters y la observación de indisponibilidad del sitio público cicpc.gob.ve el 2 de agosto de 2024. Se evita el doble conteo, preservando las fuentes y relaciones. No se afirma DDoS, acceso a intranet, fuga de datos ni un evento independiente del 17 de agosto.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "IVfFcoFxxwxCkZ9zYcpSj",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Anonymous Venezuela publicó el 10 de agosto de 2024 una alegación de caída de www.psuv.org.ve. El mensaje y dos imágenes del grupo Telegram documentan el reclamo, pero no verifican de forma independiente indisponibilidad, causalidad, duración, DDoS o desfiguración. Las demás fuentes aportan contexto o un reclamo distinto de extracción de base de datos. Se conserva separado de hAsK2KN8_jZWSVyXbT7bv: no hay evidencia suficiente para identificar ambos como un mismo evento.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only",
			"description": "El 10 de agosto de 2024, el canal Telegram Anonymous Venezuela publicó que www.psuv.org.ve había sido derribado por #CyberHuntersOp y #Anonymous. El grupo de mensajes incluye dos imágenes: una página del PSUV con marcas superpuestas y un panel de comprobación que muestra errores 403 y tiempos de espera agotados. Son imágenes aportadas por el canal, sin fecha de medición, autenticidad o reproducibilidad verificadas; no demuestran por sí solas caída, causalidad, DDoS o desfiguración. No se halló confirmación del PSUV ni duración corroborada. Las otras tres fuentes aportan contexto general o un reclamo distinto de extracción de base de datos de comienzos de agosto; no respaldan una desfiguración el 20 de agosto, los subdominios o el alias nel00d descritos originalmente. hAsK2KN8_jZWSVyXbT7bv representa el reporte del 4 de agosto sobre una supuesta extracción de base de datos, no este reclamo de disponibilidad del 10 de agosto. No hay prueba suficiente para fusionarlos."
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "VNvbd-yqaglj6w9jKrcrN",
		"vals": {
			"registry_status": "excluded",
			"registry_reason_code": "no_incident_described",
			"registry_reason": "El post exacto de @White_Hunters del 17 de agosto de 2024 sólo publica el dominio de BANFANB y un GIF genérico; no describe un ataque, caída, acceso no autorizado o impacto. Una afirmación anterior de Paginaweb.app no demuestra que este post describa un incidente. El registro BANFANB del 3 de agosto es contexto relacionado, no un duplicado demostrado. Se conserva la fila y toda su evidencia fuera del conteo principal.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only",
			"description": "El 17 de agosto de 2024, @White_Hunters publicó “Permisito señores” junto con el dominio de BANFANB y un GIF genérico. El post no afirma DDoS, caída, acceso, desfiguración ni impacto. Efecto Cocuyo informó que BANFANB figuraba en una lista previa de objetivos, pero verificó que su portal estaba funcional y no pudo determinar si alguna vez fue afectado. Paginaweb.app publicó afirmaciones amplias y especulativas sin artefacto ni fuente primaria. No se encontró confirmación oficial o técnica. El reclamo BANFANB del 3 de agosto pertenece a otra cadena de publicaciones; compartir objetivo y fuentes de contexto no demuestra un duplicado. Se conserva este post como procedencia excluida, sin fusión ni eliminación."
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Se conserva como alegación de hackeos contra cuentas alternativas de Instagram de Palpitar Trujillano en diciembre de 2022. El medio, Espacio Público e IPYS documentan la denuncia y las pérdidas de cuentas reportadas, pero no establecen acceso no autorizado, método, credenciales comprometidas ni autoría común. La suspensión inicial por Meta y los posibles bloqueos DNS de Noticia y Punto son hechos separados fuera de alcance; permanecen como contexto, no como fundamento de esta admisión pendiente.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only",
			"title": "Palpitar Trujillano reportó hackeos y pérdida de cuentas de Instagram (diciembre de 2022)",
			"description": "Palpitar Trujillano reportó que varias cuentas alternativas de Instagram fueron hackeadas, eliminadas o dejaron de estar disponibles los días 15, 20 y 25 de diciembre de 2022. Las publicaciones y comunicados del medio, la entrevista de Espacio Público y el informe de IPYS documentan la denuncia y la secuencia reportada, pero no establecen acceso no autorizado, método, credenciales comprometidas, telemetría de Meta, datos internos afectados ni identidad de los responsables. Contexto separado fuera de alcance: Meta suspendió la cuenta principal tras denuncias de terceros el 10 de diciembre, e IPYS reportó posibles bloqueos DNS de noticiaypunto.com en redes de Cantv, Digitel y Movistar. No se infiere una operación o causa común."
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "O740EjEPPUgOUv0LihwoI",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Las fuentes contemporáneas describen una interrupción de canales de pago de Farmatodo el 27 de junio de 2024 y varios medios alegan hackeo. La contingencia operativa está reportada, pero no hay confirmación de Farmatodo, evidencia forense, acceso, ransomware o atribución verificable. El post asociado sólo pregunta si todo está bien; no reclama responsabilidad. Se conserva pendiente por evidencia cibernética insuficiente, sin afirmar Medusa, alcance nacional o afectación de datos.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "6fGx1zfSylVhFQbf8ODGM",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Anonymous Venezuela afirmó el 1 de agosto de 2024 que CyberHuntersOp había derribado app.venapp.com. La publicación documenta la alegación, pero su imagen muestra una respuesta Firebase «Invalid Dynamic Link», no una prueba de caída o DDoS. No hay medición independiente, telemetría, confirmación de VenApp ni causalidad demostrada. Se conserva pendiente por evidencia insuficiente, sin determinar que el reclamo sea falso.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "qkl4sB9dwLXkDRlrWlHfg",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "VenariX publicó una alegación específica de hackeo contra sisgeccom.org.ve. La única imagen muestra un bloqueo individual de Cloudflare, no acceso, alteración, exfiltración, DDoS ni indisponibilidad general. No se recuperó el reclamo original del supuesto actor ni confirmación de SISGECCOM, medición independiente o evidencia técnica. Se conserva la alegación pendiente de verificación, sin concluir que sea falsa.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "iDKUp2AqJZ74hN_hRyyTQ",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "CW+ publicó el 1 de agosto de 2024 un reporte de caída de Plataforma Patria atribuido a redes sociales no identificadas. No aporta una publicación primaria, captura del portal, medición independiente o confirmación de Patria. Sus imágenes y publicaciones incrustadas no respaldan este objetivo; la figura de Check Point sobre carteramovil.gob.ve corresponde a otro servicio. Se conserva el reclamo pendiente por evidencia insuficiente, sin afirmar caída, DDoS, acceso o afectación de datos.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "auiyx7h1shYu4_2vVqrYG",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "VenariX publicó el 9 de agosto de 2024 una alegación de hackeo del INPC/BCV atribuida a Anonymous, sin reivindicación primaria, activo afectado identificado o evidencia técnica. La imagen adjunta corresponde al reclamo separado de GlorySec contra el BCV del 21 de abril; no demuestra el supuesto evento de agosto. El Estímulo no menciona este objetivo. Se conserva pendiente por evidencia insuficiente, sin afirmar DDoS, acceso, alteración o datos afectados ni inferir un duplicado.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "7jYdB8McRD6ph_fz_jilY",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Radio Miraflores reproduce una mención ministerial del BCV dentro de una lista agregada de organismos presuntamente afectados por ciberataques. El problema concreto de pagos descrito corresponde al Banco de Venezuela, una entidad distinta. Las fuentes no establecen un evento técnico individual, fecha de ataque, método, actor o impacto específico del BCV. Se conserva pendiente por evidencia insuficiente; no se ha demostrado falsedad ni identidad con otro registro.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "rmgcCKxmUpw_legsLYCb9",
		"vals": {
			"registry_status": "excluded",
			"registry_reason_code": "no_incident_described",
			"registry_reason": "Sólo queda un permalink atribuido a @AnonGTReloaded y una etiqueta local de supuesto DDoS contra tienda.movistar.com.ve. La tarjeta oficial de X vuelve a mostrar «Not found» en navegador; no se recuperó el texto, imagen o reclamo original ni corroboración independiente. No existe contenido de fuente recuperado que describa este incidente. Se conserva como procedencia excluida, sin concluir falsedad ni eliminar la fila o su URL.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "I6-rrPUvtiMBpKpzf8IUp",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "Efecto Cocuyo reportó SAIME en una lista de objetivos y Check Point reprodujo una imagen que enumera subdominios de siic.saime.gob.ve con marcas X. Esto documenta una alegación de objetivo, no un ataque o impacto verificado. El portal estaba funcional en la comprobación periodística posterior, lo que no descarta una interrupción previa breve. Faltan mediciones independientes, evidencia técnica y atribución autenticada; se conserva pendiente, sin declarar falsa la alegación.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only",
			"description": "Efecto Cocuyo reportó el 7 de agosto de 2024 que SAIME figuraba entre objetivos mencionados por cuentas que se presentaban como Anonymous durante #OpVenezuela. El portal estaba funcional cuando el medio lo comprobó, sin poder determinar si había sido afectado antes. El 13 de agosto, Check Point reprodujo en su Figura 2 una imagen identificada como AnonHuntersLatam que enumera subdominios de siic.saime.gob.ve con marcas X. La figura documenta el listado de objetivos; no autentica el reclamo original, el significado técnico de las marcas, medición, fecha de impacto, caída, acceso, DDoS, alteración o datos expuestos. El X general incrustado en Efecto Cocuyo no nombra SAIME. Se conserva pendiente por evidencia insuficiente; la comprobación posterior de funcionalidad no descarta una interrupción previa breve."
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "tbguardians-antv-2017-07-31",
		"vals": {
			"registry_status": "pending_verification",
			"registry_reason_code": "insufficient_evidence",
			"registry_reason": "PanAm Post incluyó ANTV entre portales presuntamente hackeados o inaccesibles el 31 de julio de 2017, sin dominio, captura, reclamo exacto del actor, medición o corroboración independiente. El Pitazo había documentado la web no operativa en diciembre de 2016; esa alternativa no prueba indisponibilidad continua ni descarta otro evento en 2017. Se conserva la alegación pendiente de verificación, sin confirmar ataque, causa, impacto o falsedad.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incidents",
		"key_name": "id",
		"id": "h_NN8qpojaznBv2BaSF-Q",
		"vals": {
			"registry_status": "excluded",
			"registry_reason_code": "no_incident_described",
			"registry_reason": "La URL de LeakBase conserva sólo el slug «14-m-venezuela-citizen-full-data»; el hilo original no fue recuperado y la página muestra la incautación del foro. El aviso del DOJ confirma esa operación, no la existencia, origen, autenticidad o impacto del supuesto conjunto venezolano. La fecha local es heredada y no una publicación comprobada. Sin contenido de fuente que describa el incidente, se conserva como procedencia excluida, sin declarar falso el reclamo desaparecido ni borrar evidencia.",
			"registry_decided_by": "Root: 15 individual Luna follow-ups reconciled, 2026-09-08; local only"
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "IVfFcoFxxwxCkZ9zYcpSj",
		"vals": {
			"review_recommendation": "pending_verification; retain the 10-August PSUV site-down allegation separately from hAsK2KN8_jZWSVyXbT7bv, a 4-August database-extraction report; no duplicate established; no merging or deletion",
			"conflicting_evidence_items": [
				"el registro fechaba y describía una desfiguración el 20 de agosto, pero la única fuente target-specific localizada es un reclamo de sitio derribado del 10 de agosto",
				"Peoples Dispatch y Check Point no nombran PSUV; Gateway Pundit trata una supuesta base de datos de comienzos de agosto",
				"La comparación actual distingue el reclamo de disponibilidad del 10 de agosto del reporte de extracción de base de datos del 4 de agosto (hAsK2KN8_jZWSVyXbT7bv); la inferencia anterior de duplicación queda superada."
			],
			"missing_evidence_items": [
				"declaración contemporánea de PSUV",
				"captura o archivo autenticado e independiente del estado del sitio",
				"medición independiente de disponibilidad y duración",
				"telemetría o evidencia técnica del método",
				"espejo o evidencia de desfiguración",
				"evidencia de los subdominios y del alias nel00d originalmente descritos",
				"evidencia de acceso, modificación, exfiltración, datos o pérdidas"
			],
			"analyst_notes": [
				"El owner exacto gpt-5.6-luna/xhigh/Fast auditó sólo esta fila y sus tres fuentes; Root reconcilió independientemente el grafo, páginas, Telegram, tres X enlazados, cuatro imágenes, archivos, búsquedas y duplicados.",
				"Root renderizó Telegram AnonymousVzla/322 y los tres estados X enlazados por Gateway Pundit. Ninguno de los X respalda defacement de PSUV; el Telegram sí formula el reclamo de caída del 10 de agosto sin adjunto técnico.",
				"Firecrawl se usó una vez por cada artículo nuevo; el resultado idéntico de Check Point se reutilizó. You.com se usó una vez para búsqueda target-specific.",
				"Las 30 traducciones incident-locales modificadas se invalidan; perfiles globales de víctima/atacante se conservan.",
				"Candidata fuerte de fusión/eliminación con hAsK2KN8_jZWSVyXbT7bv. Tras aprobación, trasladar la fuente Telegram/traceability al registro canónico y eliminar sólo el grafo incident-local de esta fila.",
				"Root follow-up, 2026-09-08: prior duplicate recommendation and no-attachment finding are superseded, not erased. Root rendered exact Telegram 322 and individually inspected both grouped images (/322 and /323): PSUV page with overlaid marks, and separate 403/timeout check panel. Measurement time, authenticity and cause are unverified. hAsK2KN8_jZWSVyXbT7bv concerns a different 4-August database-extraction report. Previous recommendation: strong merge/delete candidate with hAsK2KN8_jZWSVyXbT7bv; until approval retain corrected 10-August unconfirmed site-down claim; no deletion performed; previous duplicate conflict: la fila solapa materialmente con hAsK2KN8_jZWSVyXbT7bv, que ya representa el reclamo PSUV del 10 de agosto"
			]
		}
	},
	{
		"table_name": "incident_evidence_sources",
		"key_name": "id",
		"id": "audit-psuv-telegram-322",
		"vals": {
			"supported_claims": [
				"the exact actor-controlled post claims www.psuv.org.ve was downed by #CyberHuntersOp and #Anonymous",
				"the post is dated 10 August 2024, not 20 August",
				"the Telegram message group contains two images linked to posts 322 and 323: a PSUV page with overlaid marks and a separate check panel displaying 403 errors and connection timeouts",
				"the channel-supplied images do not independently authenticate the site state, measurement time, cause, duration, DDoS, defacement or access"
			],
			"relevance_explanation": "Target-specific provenance for the 10-August website-availability claim. It does not establish duplication with the separate 4-August database-extraction report.",
			"uncertainty_explanation": "Primary actor-controlled allegation and images. Publication is observable, but image authenticity, measurement time, reproducibility and causal relation to any attack are unverified. A 403 response or overlaid page marking does not establish DDoS or defacement.",
			"traceability": [
				{
					"browser": "exact public Telegram channel post AnonymousVzla/322 visibly rendered; full text and datetime inspected; only channel avatar present"
				},
				{
					"archive": "Wayback CDX has a 2024-08-21 capture of the exact post"
				},
				{
					"duplicate": "same victim, 10-August claim and two shared article URLs materially overlap incident hAsK2KN8_jZWSVyXbT7bv"
				},
				{
					"checked_at": "2026-09-08",
					"inspection": "Luna owner inspected Telegram group; Root independently rendered exact 322 text/account/time, inspected grouped links 322/323 and individually viewed both downloaded images. Earlier no-attachment and duplicate conclusions are superseded; images are not independent attack proof.",
					"previous_supported_claims": [
						"the exact actor-controlled post claims www.psuv.org.ve was downed by #CyberHuntersOp and #Anonymous",
						"the post is dated 10 August 2024, not 20 August",
						"the post contains no screenshot, measurement, telemetry, defacement artifact, access evidence, duration or victim confirmation"
					],
					"previous_relevance_explanation": "Strong target-specific provenance for the 10-August claim; also demonstrates that row 228 is misdated and materially duplicates the existing PSUV record.",
					"previous_uncertainty_explanation": "Primary actor-controlled claim. It verifies publication, not that the site was unavailable or that the publisher caused any condition.",
					"previous_accessed_at_raw": "Exact public channel post rendered by Luna owner and independently by Root in T3 Chromium; full text/account/time inspected; no substantive attachment"
				}
			],
			"accessed_at_raw": "Root browser inspection of exact AnonymousVzla/322 plus individual visual inspection of both grouped image files, 2026-09-08; historical no-attachment assertion superseded."
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "VNvbd-yqaglj6w9jKrcrN",
		"vals": {
			"review_recommendation": "excluded/no_incident_described; exact 17-August domain-only post describes no attack. Related 3-August BANFANB record is not a proven duplicate; preserve separately without merging or deletion.",
			"analyst_notes": [
				"Owner exacto gpt-5.6-luna/xhigh/Fast auditó sólo esta fila y sus tres fuentes; Root reconcilió cada página y medio.",
				"Root renderizó el estado X exacto y abrió el GIF/poster; no aceptó HTTP como prueba.",
				"Firecrawl autenticado verificó individualmente Efecto Cocuyo y Paginaweb.app; el post X se verificó en navegador.",
				"Dos registros BANFANB comparten Efecto Cocuyo y Paginaweb.app; sólo este conserva el post mínimo del 17 de agosto.",
				"Candidato probable de fusión/eliminación; no se borra sin aprobación explícita.",
				"Root follow-up, 2026-09-08: exact official X embed freshly rendered by owner and Root; domain-only text and generic GIF. Earlier merge inference is not established by shared target/context URLs. This disposition supersedes the previous recommendation: probable_merge_or_deletion_candidate_with_a-jJuKjCJaR8D8DXeV6ON; retain only as 17-Aug unconfirmed domain-targeting post pending approval"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"vals": {
			"review_recommendation": "pending_verification; narrowed to Palpitar reported account hacks on 15/20/25 December 2022. Initial Meta suspension and Noticia y Punto ISP filtering are separate out-of-scope context. No access method, credential compromise or common author established.",
			"analyst_notes": [
				"La fila se conserva como agregado explícito porque los dos hilos fueron documentados juntos, pero no se infiere actor, operación o causa común",
				"Los cuatro posts X exactos y sus medios fueron inspeccionados visualmente en Chromium",
				"Efecto Cocuyo e Infobae dependen del informe IPYS y no son confirmaciones técnicas independientes",
				"Root follow-up, 2026-09-08: independently read the Espacio Público director interview. Accept pending account-hack allegation, not confirmed intrusion; preserve Meta/ISP context and every original relationship. Owner carried all eight historical source audits forward explicitly, including four historical exact-X browser checks. Narrowed start date uses 15 December allegation, not 10 December suspension. Prior review recommendation: retain_with_corrections"
			]
		}
	},
	{
		"table_name": "incident_date_summaries",
		"key_name": "incident_id",
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"vals": {
			"probable_start_date": "2022-12-15",
			"primary_timeline_date": "2022-12-15"
		}
	},
	{
		"table_name": "incident_impacts",
		"key_name": "incident_id",
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"vals": {
			"impact_description": "Palpitar reportó pérdida de cuentas de Instagram y apertura de alternativas; otros canales permanecieron activos. El efecto reportado es la pérdida de disponibilidad del canal social, sin acceso no autorizado, datos, credenciales, pérdidas financieras o duración total confirmados. Contexto separado fuera de alcance: suspensión inicial por Meta y posible bloqueo DNS de Noticia y Punto. Los indicadores almacenados describen efectos reportados, no prueba de intrusión ni causa común."
		}
	},
	{
		"table_name": "incident_severity_assessments",
		"key_name": "incident_id",
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"vals": {
			"rationale": "Valoración provisional de la pérdida reportada de cuentas públicas de Instagram de Palpitar, con otros canales activos. No confirma intrusión, datos internos, pérdidas o autoría. La suspensión inicial y el posible bloqueo DNS de Noticia y Punto son contexto fuera de alcance y no aumentan esta valoración; los indicadores se interpretan como consecuencias reportadas, no hechos técnicos confirmados."
		}
	},
	{
		"table_name": "incident_evidence_sources",
		"key_name": "id",
		"id": "PBd4XJmiv1pvUHaK3YY0r",
		"vals": {
			"title": "Check Point reprodujo una lista atribuida a AnonHuntersLatam con subdominios de SAIME",
			"supported_claims": [
				"el artículo documenta la campaña general #OpVenezuela",
				"SAIME no aparece en el texto principal, pero la Figura 2 muestra una imagen identificada como AnonHuntersLatam que enumera subdominios de siic.saime.gob.ve con marcas X",
				"la figura es procedencia de un listado de objetivos atribuido a un actor, no medición independiente o prueba de ataque e impacto"
			],
			"relevance_explanation": "Contexto de campaña y reproducción de un listado que sí nombra subdominios de SAIME. No valida independientemente ataque, caída o acceso.",
			"uncertainty_explanation": "La ausencia del nombre en el texto no se extiende a la Figura 2. El listado reproducido no autentica la publicación original, el significado técnico de las marcas X, una medición, fecha de impacto, método o causalidad.",
			"traceability": [
				{
					"inspection": "full 8507-character article extraction and campaign figures reviewed"
				},
				{
					"identity": "Tomer Spungin / Check Point Research; 2024-08-13T14:34:18Z"
				},
				{
					"target_limit": "no SAIME target-specific passage or artifact found"
				},
				{
					"lineage": "campaign-level threat research reporting hacktivist claims"
				},
				{
					"checked_at": "2026-09-08",
					"inspection": "Luna owner and Root independently visually inspected Check Point Figure 2, https://blog.checkpoint.com/wp-content/uploads/2024/08/ven2.png. SAIME subdomains are visible despite no prose mention. Earlier negative artifact conclusion superseded, not erased.",
					"previous_title": "Check Point describió #OpVenezuela sin identificar una prueba específica de SAIME",
					"previous_supported_claims": [
						"el artículo documenta la campaña general #OpVenezuela y reclamos sobre decenas de sitios gubernamentales",
						"el texto recuperable no nombra SAIME ni aporta evidencia técnica o impacto específico de SAIME"
					],
					"previous_relevance_explanation": "Conservar sólo como contexto general de campaña; no es corroboración del supuesto incidente SAIME.",
					"previous_uncertainty_explanation": "La ausencia de SAIME en el texto comprobable impide usar esta fuente para validar el registro objetivo.",
					"previous_accessed_at_raw": "Página exacta intentada; extracción Firecrawl autenticada completa de 8507 caracteres y sus pasajes/figuras revisados en esta auditoría; SAIME no aparece en el texto verificable"
				}
			],
			"accessed_at_raw": "Root individually viewed full Figure 2 image and read Efecto Cocuyo target passage, 2026-09-08; SAIME is present in image, not prose. Prior full article audit remains historical."
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "I6-rrPUvtiMBpKpzf8IUp",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; retain SAIME target-list allegation, including Check Point Figure 2. No independent attack or impact confirmed; no merging or deletion.",
			"missing_evidence_items": [
				"autenticación del post original reproducido en Figura 2 y de su fecha/contexto",
				"declaración oficial de SAIME o autoridad competente",
				"medición contemporánea del portal",
				"registros técnicos, vector, duración y recuperación",
				"evidencia de acceso, alteración o datos",
				"atribución autenticada"
			],
			"conflicting_evidence_items": [
				"Efecto Cocuyo encontró SAIME funcional y desconocía si había sido afectado antes; una comprobación puntual posterior no descarta toda interrupción breve previa",
				"El X general incrustado no nombra SAIME",
				"Check Point no nombra SAIME en el texto principal, pero su Figura 2 sí muestra subdominios de SAIME; no constituye medición independiente o confirmación técnica."
			],
			"analyst_notes": [
				"Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente las dos fuentes.",
				"Root corrigió la limitación del owner: el embed oficial exacto 1818821197213147366 sí renderizó cuenta, texto, fecha y cita en T3; no nombra SAIME.",
				"Efecto Cocuyo: página/pasaje completo y extracción autenticada existente inspeccionados; aporta lista y contradicción funcional.",
				"Check Point: extracción completa existente reutilizada; no aporta SAIME específico.",
				"Las filas SAIME de 2017 y 2026 son eventos distintos; no hay duplicado exacto.",
				"Candidato de eliminación: sí, porque no hay evidencia de un incidente SAIME más allá de una lista y la única comprobación lo encontró funcional. Se conserva sin borrar pendiente de aprobación explícita.",
				"Root follow-up, 2026-09-08: Figure 2 individually viewed and contains SAIME subdomains; previous no-target-artifact conclusion superseded. Efecto Cocuyo point-in-time functional result is not proof of no earlier impact. Preserve all source/chronology/actor relationships and low confidence. Prior recommendation: deletion_candidate_unverified_target_list_only; retain pending explicit approval with no confirmed incident or impact"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "ZERY3QpFnFaM1xKZ0gt0x",
		"vals": {
			"review_recommendation": "excluded/duplicate_record; Root individually reconciled follow-up on 2026-09-08. Duplicate of IbISe63LmwqifGSslOdws: the sources describe the same presidencia.gob.ve unavailability episode observed on 1 and 2 August 2024, with no evidence of another event on 29 August. Excluded from the main count; the record, sources and relationships are preserved without deletion or merging. No physical deletion or evidence merge.",
			"analyst_notes": [
				"un propietario exacto Luna/xhigh revisó individualmente el incidente y sus cuatro fuentes; Root volvió a inspeccionar el grafo, cada página, metadato, tarjeta social y medio antes de aplicar cambios",
				"Root comparó la fila contra las 360 entradas y confirmó identidad de víctima, dominio, periodo y fuente El Estímulo con la fila canónica IbISe63LmwqifGSslOdws",
				"CNN y Resolver se extrajeron mediante Firecrawl autenticado, un crédito cada uno; Check Point y El Estímulo reutilizaron extracciones exactas ya inspeccionadas. Firecrawl fue ayuda de lectura, no prueba automática",
				"las seis figuras de Check Point, los heroes, la captura CNN de Presidencia y la diapositiva oficial reproducida por Resolver fueron abiertas e inspeccionadas individualmente",
				"el host T3 actual devolvió que no había automatización disponible. Los cuatro estados de El Estímulo habían sido renderizados visiblemente en Batch 122; los dos estados CNN no se marcaron browser-verified y no son prueba target-specific",
				"You.com permaneció pausado después del HTTP 402 payment_required; no se reintentó sin saldo y no se utilizó el postprocesador X de 30 créditos",
				"no se eliminó ninguna fila; este duplicado requiere autorización explícita del usuario",
				"Root follow-up, 2026-09-08: new registry disposition excluded/duplicate_record supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: deletion_candidate_exact_duplicate of canonical incident IbISe63LmwqifGSslOdws; retain corrected until explicit user approval; no separate 29 August event"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "ItKOkD4lOVEbH6puUooMj",
		"vals": {
			"review_recommendation": "excluded/duplicate_record; Root individually reconciled follow-up on 2026-09-08. Duplicate of v42LSGfpbVEBlqV9138Mb: both records describe the same Cyber Hunters claim and observation of unavailability of the public cicpc.gob.ve site on 2 August 2024. Excluded to prevent double-counting, with sources and relationships preserved. No DDoS, intranet access, data leak or separate 17 August event is established. No physical deletion or evidence merge.",
			"analyst_notes": [
				"El owner exacto gpt-5.6-luna/xhigh/Fast auditó sólo este incidente y sus tres fuentes; Root reconcilió de nuevo el grafo, páginas, archivos y medios.",
				"El owner encontró los X incrustados no disponibles. Root los volvió a abrir y los tres renderizaron; además recuperó y renderizó el post específico 1819230517708882210 citado dentro del retuit.",
				"Root abrió ambas imágenes CICPC del post: portal archivado y error de conexión. No muestran intranet, credenciales, datos o causa.",
				"Firecrawl autenticado verificó Red Uno y El Estímulo individualmente. La extracción reciente del mismo URL Check Point se reutilizó para ahorrar créditos y se contrastó de nuevo con el navegador/archivo.",
				"Los archivos contemporáneos preservan las tres páginas. Los URL normalizados de El Estímulo y Check Point están compartidos con row 153 y numerosas filas de campaña.",
				"Esta fila es candidata fuerte a fusión/eliminación; no se borra sin aprobación explícita.",
				"Root follow-up, 2026-09-08: new registry disposition excluded/duplicate_record supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: strong_merge_or_deletion_candidate_with_v42LSGfpbVEBlqV9138Mb; if retained limit to 2-Aug public-site availability claim; no intranet, credentials, data leak, DDoS or 17-Aug event"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "O740EjEPPUgOUv0LihwoI",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. Contemporary sources describe a Farmatodo payment-channel disruption on 27 June 2024, and several outlets allege hacking. The operational contingency is reported, but there is no Farmatodo confirmation, forensic evidence, access, ransomware or verifiable attribution. The associated post only asks whether everything is okay; it does not claim responsibility. Kept pending for insufficient cyber evidence, without asserting Medusa, nationwide scope or data impact. No physical deletion or evidence merge.",
			"analyst_notes": [
				"un propietario Luna/xhigh revisó individualmente el incidente y todas las fuentes; Root reconcilió cada página, post y medio sustantivo antes de aplicar cambios",
				"Sumarium, antes excluido por un 403 histórico, ahora renderizó y respondió HTTP 200; es la fuente original de observación y Aporrea es una copia acreditada, no corroboración independiente",
				"Root inspeccionó en T3 los estados exactos de @x00x01x01, @tecnochui y @Naldoxx; HTTP no se aceptó como prueba de X",
				"las imágenes de La Red y Sumarium son fotografías ilustrativas de autopago; Diario 2001 usa una imagen genérica; Tecnochui muestra una captura del post ambiguo de x01x00",
				"los otros registros de Farmatodo de 2017 y 2025 son eventos distintos y no duplicados",
				"Firecrawl se usó de forma selectiva para descubrir y extraer páginas exactas; You.com permaneció deshabilitado tras su respuesta HTTP 402 por saldo prepago agotado; no se versionaron secretos ni respuestas crudas",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: retain_reported_payment_outage_cyber_cause_unconfirmed_deletion_candidate_if_verified_cyber_only"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "6fGx1zfSylVhFQbf8ODGM",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. Anonymous Venezuela claimed on 1 August 2024 that CyberHuntersOp had taken down app.venapp.com. The post documents the allegation, but its image shows a Firebase “Invalid Dynamic Link” response, not proof of downtime or DDoS. There is no independent measurement, telemetry, VenApp confirmation or demonstrated causality. Kept pending for insufficient evidence, without finding the claim false. No physical deletion or evidence merge.",
			"analyst_notes": [
				"el propietario Luna/xhigh de reemplazo revisó individualmente el incidente y su única fuente; el primer propietario quedó atascado y fue interrumpido sin resultado, por lo que no cuenta",
				"Root corrigió el 31 de julio almacenado: el time element exacto del mensaje 196 es 1 de agosto a las 10:44:58 UTC / 06:44:58 VET",
				"el título anterior añadía DDoS aunque la publicación solo decía derribado y no presentaba método o telemetría",
				"propietario y Root renderizaron el Telegram y la imagen; ambos inspeccionaron en T3 el único X exacto visible, que pertenece a un mensaje adyacente sobre mpprijp.gob.ve y no aporta evidencia de VenApp",
				"no existe otro incidente o fuente VenApp en las 360 filas; el registro de Carabobo es otra víctima de la misma campaña",
				"el primer token Firecrawl agotado devolvió HTTP 402; con la nueva clave, propietario y Root realizaron una extracción exacta independiente HTTP 200 cada uno, una cache miss y una cache hit, ambas con creditsUsed=1",
				"You.com permanece sin reintento después de su propio HTTP 402 payment_required por saldo agotado; claves y respuestas crudas siguen fuera del repositorio",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: retain_unverified_actor_claim_deletion_candidate_if_verified_only_policy"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "qkl4sB9dwLXkDRlrWlHfg",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. VenariX published a specific hacking allegation against sisgeccom.org.ve. The sole image shows an individual Cloudflare visitor block, not access, alteration, exfiltration, DDoS or general unavailability. No original alleged-actor claim, SISGECCOM confirmation, independent measurement or technical evidence was recovered. The allegation remains pending verification, without a finding that it is false. No physical deletion or evidence merge.",
			"analyst_notes": [
				"El owner Luna de reemplazo inspeccionó la fuente exacta, su imagen completa, el dominio y la búsqueda de corroboración.",
				"Root renderizó visiblemente la tarjeta oficial exacta y examinó la imagen a resolución completa; no se aceptó curl, HTTP u oEmbed como prueba.",
				"No hay duplicado entre los 360 registros.",
				"El incidente se conserva como candidato de eliminación hasta recibir aprobación explícita del usuario.",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: deletion_candidate_pending_user_approval"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "iDKUp2AqJZ74hN_hRyyTQ",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. On 1 August 2024, CW+ published a Plataforma Patria takedown report attributed to unidentified social media. It provides no primary post, portal capture, independent measurement or Patria confirmation. Its images and embedded posts do not support this target; Check Point’s carteramovil.gob.ve figure concerns a different service. The claim remains pending for insufficient evidence, without asserting downtime, DDoS, access or data impact. No physical deletion or evidence merge.",
			"analyst_notes": [
				"un propietario exacto Luna/xhigh revisó individualmente el incidente y sus dos fuentes; Root volvió a inspeccionar el grafo, ambas páginas, los metadatos y todos los medios antes de aplicar cambios",
				"Root consultó las 360 filas: no existe un duplicado del mismo objetivo/evento; los otros registros Patria corresponden a acceso/datos de 2017 y 2023, phishing de 2025 y un reclamo diferente de octubre de 2025",
				"Root usó el token Firecrawl actual una sola vez para CW+: HTTP 200, 23642 caracteres, cache miss, un crédito. La extracción exacta de Check Point y sus seis figuras se reutilizaron para evitar gasto redundante",
				"el propietario intentó T3 preview_status/open y el host no estaba disponible. Los estados 1818829517265240138 y 1818978794264576064 no se marcaron browser-verified; su contenido visible en el embed tampoco nombra Patria",
				"You.com no se reintentó después del HTTP 402 payment_required; Firecrawl X postprocessor de 30 créditos no se utilizó; secretos y respuestas crudas permanecen fuera del repositorio",
				"no se eliminó ninguna fila; este registro requiere autorización explícita si se decide aplicar una política de incidentes verificados",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: retain_as_unverified_media_report; deletion candidate under a verified-only inclusion policy; no automatic deletion or merge"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "auiyx7h1shYu4_2vVqrYG",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. On 9 August 2024, VenariX published an INPC/BCV hacking allegation attributed to Anonymous, without a primary claim, identified affected asset or technical evidence. The attached image concerns the separate 21-April GlorySec claim against BCV; it does not establish the alleged August event. El Estímulo does not mention this target. Kept pending for insufficient evidence, without asserting DDoS, access, alteration or affected data, or inferring a duplicate. No physical deletion or evidence merge.",
			"analyst_notes": [
				"Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente ambas fuentes.",
				"Root corrigió la limitación del owner: el embed oficial exacto sí renderizó cuenta, texto, fecha y adjunto; Show more abrió el texto completo y señaló que la cuenta está suspendida.",
				"El adjunto de 486x686 fue inspeccionado y sólo muestra la tarjeta VenariX del reclamo GlorySec/BCV de abril.",
				"La extracción completa existente de El Estímulo se reutilizó; no contiene INPC, BCV o Banco Central.",
				"Los casos BCV de abril, 13 de agosto y 17 de agosto son reclamos separados; no son duplicados de este reporte INPC del 9 de agosto.",
				"Candidato de eliminación: sí, porque no hay evidencia de un incidente más allá del reporte de tercero. Se conserva pendiente de aprobación explícita.",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: deletion_candidate_third_party_target_claim_only; retain pending explicit approval with no confirmed cyber incident"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "7jYdB8McRD6ph_fz_jilY",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. Radio Miraflores reproduces a ministerial mention of BCV in an aggregate list of organizations allegedly affected by cyberattacks. The concrete payment problem described concerns Banco de Venezuela, a different entity. The sources establish no discrete technical event, attack date, method, actor or BCV-specific impact. Kept pending for insufficient evidence; neither falsity nor identity with another record has been established. No physical deletion or evidence merge.",
			"analyst_notes": [
				"El owner exacto gpt-5.6-luna/xhigh/Fast auditó sólo este incidente y sus dos fuentes almacenadas; Root reconcilió el grafo y cada fuente.",
				"Una Luna/xhigh/Fast adicional auditó sólo la fuente candidata de Radio Miraflores antes de que Root la incorporara; Root inspeccionó también la página, dos imágenes y archivo.",
				"Firecrawl autenticado se usó individualmente en las tres páginas; los textos y metadatos se verificaron contra el navegador y archivos, no se aceptaron automáticamente.",
				"No existe URL de X en las tres fuentes finales; la puerta de renderizado X no aplica a esta fila.",
				"Los dos URL almacenados eran únicos; Radio Miraflores no estaba vinculado. Sus archivos preservan el mismo carácter agregado.",
				"Cinco filas comparten la víctima BCV. La de 13 de agosto es un reclamo Cyber Hunters distinto; esta fila es candidata a consolidación o eliminación porque no define un evento independiente.",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: conditional_deletion_or_consolidation_candidate; retain temporarily as aggregate report only; remove DDoS, outage and Anonymous assertions; no deletion without explicit approval"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "rmgcCKxmUpw_legsLYCb9",
		"vals": {
			"review_recommendation": "excluded/no_incident_described; Root individually reconciled follow-up on 2026-09-08. Only a permalink attributed to @AnonGTReloaded and a local label for an alleged DDoS against tienda.movistar.com.ve remain. X’s official card again displays “Not found” in the browser; no original text, image, claim or independent corroboration was recovered. No recovered source content describes this incident. Retained as excluded provenance, without finding it false or deleting the record or URL. No physical deletion or evidence merge.",
			"analyst_notes": [
				"El owner Luna de reemplazo inspeccionó la única fuente, la tarjeta oficial, el perfil, archivos públicos, el dominio actual y la imagen de marca de la víctima.",
				"Root inspeccionó la tarjeta oficial renderizada Not found y su DOM; no se aceptó curl, HTTP u oEmbed como prueba.",
				"No hay duplicado entre los 360 registros.",
				"El incidente se conserva como candidato de eliminación hasta recibir aprobación explícita del usuario.",
				"Root follow-up, 2026-09-08: new registry disposition excluded/no_incident_described supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: deletion_candidate_pending_user_approval"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "tbguardians-antv-2017-07-31",
		"vals": {
			"review_recommendation": "pending_verification/insufficient_evidence; Root individually reconciled follow-up on 2026-09-08. PanAm Post included ANTV among allegedly hacked or inaccessible portals on 31 July 2017, without a domain, capture, exact actor claim, measurement or independent corroboration. El Pitazo had documented the non-operational website in December 2016; that alternative does not prove continuous downtime or rule out another event in 2017. The allegation remains pending verification, without confirming attack, cause, impact or falsity. No physical deletion or evidence merge.",
			"analyst_notes": [
				"El propietario Luna abrió y evaluó por separado las tres fuentes almacenadas; la raíz inspeccionó Freedom House y El Pitazo y documentó sus limitaciones actuales con Espacio Público y PanAm Post.",
				"Propietario y raíz abrieron en navegador renderizado los estados 891995297479405568, 891937065792831488 y 891996363097026560: el primero contiene una broma sin objetivo, el segundo reclama únicamente CNE, y el tercero renderiza Not found.",
				"El propietario abrió el perfil x.com/antv y vio una cuenta suspendida; no se pudo establecer que fuera la cuenta organizacional relevante ni cuándo se suspendió.",
				"No existe duplicado entre los 360 incidentes; los otros registros del 31 de julio son objetivos distintos.",
				"Este incidente es candidato fuerte a eliminación por falta de evidencia target-specific, pero no fue eliminado y requiere aprobación explícita del usuario.",
				"Root follow-up, 2026-09-08: new registry disposition pending_verification/insufficient_evidence supersedes earlier editorial disposition/recommendations, without erasing historical findings. See followups-ledger-20260908.md and this incident's dedicated owner packet for fresh versus historical source checks. Prior recommendation: deletion_candidate_pending_user_approval"
			]
		}
	},
	{
		"table_name": "incident_verifications",
		"key_name": "incident_id",
		"id": "h_NN8qpojaznBv2BaSF-Q",
		"vals": {
			"review_recommendation": "excluded/no_incident_described; Root individually reconciled follow-up on 2026-09-08. The LeakBase URL preserves only the slug “14-m-venezuela-citizen-full-data”; the original thread was not recovered and the page shows the forum seizure. The DOJ notice confirms that operation, not the existence, origin, authenticity or impact of the alleged Venezuelan dataset. The local date is inherited, not a verified publication date. With no source content describing the incident, it remains excluded provenance, without declaring the vanished claim false or deleting evidence. No physical deletion or evidence merge.",
			"analyst_notes": [
				"Owner exacto Luna/xhigh/Fast cli-284-r2, sesión 01a055ff-a1f0-7a62-83f2-71488a586266, auditó sólo la fila 284; helper cli-284-source-r8, sesión 01a059fc-62a2-7393-8a23-590fc9d637a4, auditó sólo su fuente. Root reconcilió independientemente URL, banner, archivo, fuente oficial, traducciones y duplicados.",
				"Root abrió la URL exacta directamente y mediante Firecrawl autenticado; ambas rutas muestran sólo el banner de incautación. No se recuperó captura previa del hilo.",
				"El comunicado oficial DOJ confirma incautación y preservación de posts del foro, pero no este reclamo venezolano.",
				"You.com autenticado no encontró la publicación ni corroboración target-specific. No existe fuente X/Twitter.",
				"Se invalidan 18 traducciones cambiadas y se preservan las relaciones/canónicos compartidos. Título, slug, víctima-dataset y URL son únicos.",
				"Root follow-up, 2026-09-08: new registry disposition supersedes earlier editorial recommendation, not historical findings. Root opened the exact URL in the browser (seized-page title) and read the official DOJ notice; owner inspected exact response content. Prior recommendation: conditional deletion candidate because no incident content beyond a descriptive URL slug is recoverable; retain only as an explicitly unverified historical listing until the user authorizes deletion"
			]
		}
	}
] $patch$::jsonb)
 AS p(table_name text,key_name text,id text,vals jsonb);
CREATE TEMP TABLE followup_english(id text,field text,english text,PRIMARY KEY(id,field)) ON COMMIT DROP;
INSERT INTO followup_english SELECT * FROM jsonb_to_recordset($english$ [
	{
		"id": "ZERY3QpFnFaM1xKZ0gt0x",
		"field": "registry_reason",
		"english": "Duplicate of IbISe63LmwqifGSslOdws: the sources describe the same presidencia.gob.ve unavailability episode observed on 1 and 2 August 2024, with no evidence of another event on 29 August. Excluded from the main count; the record, sources and relationships are preserved without deletion or merging."
	},
	{
		"id": "ItKOkD4lOVEbH6puUooMj",
		"field": "registry_reason",
		"english": "Duplicate of v42LSGfpbVEBlqV9138Mb: both records describe the same Cyber Hunters claim and observation of unavailability of the public cicpc.gob.ve site on 2 August 2024. Excluded to prevent double-counting, with sources and relationships preserved. No DDoS, intranet access, data leak or separate 17 August event is established."
	},
	{
		"id": "IVfFcoFxxwxCkZ9zYcpSj",
		"field": "registry_reason",
		"english": "Anonymous Venezuela published a claim that www.psuv.org.ve had been taken down on 10 August 2024. The message and two images in the Telegram group document the claim, but do not independently establish unavailability, causality, duration, DDoS or defacement. The other sources provide context or a different database-extraction allegation. Kept separate from hAsK2KN8_jZWSVyXbT7bv: the evidence is insufficient to identify both as the same event."
	},
	{
		"id": "IVfFcoFxxwxCkZ9zYcpSj",
		"field": "description",
		"english": "On 10 August 2024, the Anonymous Venezuela Telegram channel claimed that www.psuv.org.ve had been taken down by #CyberHuntersOp and #Anonymous. The message group includes two images: a PSUV page with overlaid marks and a check panel showing 403 errors and timeouts. These are channel-supplied images with unverified measurement time, authenticity and reproducibility; they do not by themselves establish downtime, causality, DDoS or defacement. No PSUV confirmation or corroborated duration was found. The other three sources provide general context or a different early-August database-extraction allegation; they do not support the originally described 20-August defacement, subdomains or nel00d alias. hAsK2KN8_jZWSVyXbT7bv represents the 4-August report of alleged database extraction, not this 10-August availability claim. There is insufficient evidence to merge them."
	},
	{
		"id": "VNvbd-yqaglj6w9jKrcrN",
		"field": "registry_reason",
		"english": "The exact 17-August 2024 @White_Hunters post only publishes BANFANB’s domain and a generic GIF; it describes no attack, outage, unauthorized access or impact. An earlier Paginaweb.app assertion does not establish that this post describes an incident. The 3-August BANFANB record is related context, not a proven duplicate. The record and all its evidence remain outside the main count."
	},
	{
		"id": "VNvbd-yqaglj6w9jKrcrN",
		"field": "description",
		"english": "On 17 August 2024, @White_Hunters published “Permisito señores” with BANFANB’s domain and a generic GIF. The post does not claim DDoS, downtime, access, defacement or impact. Efecto Cocuyo reported BANFANB in an earlier target list but found its portal operational and could not determine whether it had previously been affected. Paginaweb.app published broad speculative assertions without an artifact or primary source. No official or technical confirmation was found. The 3-August BANFANB allegation belongs to a different publication chain; sharing a target and contextual sources does not establish a duplicate. This post remains excluded provenance, without merging or deletion."
	},
	{
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"field": "registry_reason",
		"english": "Retained as an allegation of hacks against alternative Palpitar Trujillano Instagram accounts in December 2022. The outlet, Espacio Público and IPYS document the allegation and reported account losses, but do not establish unauthorized access, method, compromised credentials or common authorship. The initial Meta suspension and possible DNS blocking of Noticia y Punto are separate out-of-scope events; they remain as context, not grounds for this pending admission."
	},
	{
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"field": "title",
		"english": "Palpitar Trujillano reported hacks and loss of Instagram accounts (December 2022)"
	},
	{
		"id": "zyDNUoQJEOExpIjuG2rSY",
		"field": "description",
		"english": "Palpitar Trujillano reported that alternative Instagram accounts were hacked, removed or became unavailable on 15, 20 and 25 December 2022. The outlet’s posts and statements, Espacio Público’s interview and IPYS’s report document the allegation and reported sequence, but do not establish unauthorized access, method, compromised credentials, Meta telemetry, affected internal data or the perpetrators’ identity. Separate out-of-scope context: Meta suspended the main account after third-party reports on 10 December, and IPYS reported possible DNS blocking of noticiaypunto.com on Cantv, Digitel and Movistar networks. No common operation or cause is inferred."
	},
	{
		"id": "O740EjEPPUgOUv0LihwoI",
		"field": "registry_reason",
		"english": "Contemporary sources describe a Farmatodo payment-channel disruption on 27 June 2024, and several outlets allege hacking. The operational contingency is reported, but there is no Farmatodo confirmation, forensic evidence, access, ransomware or verifiable attribution. The associated post only asks whether everything is okay; it does not claim responsibility. Kept pending for insufficient cyber evidence, without asserting Medusa, nationwide scope or data impact."
	},
	{
		"id": "6fGx1zfSylVhFQbf8ODGM",
		"field": "registry_reason",
		"english": "Anonymous Venezuela claimed on 1 August 2024 that CyberHuntersOp had taken down app.venapp.com. The post documents the allegation, but its image shows a Firebase “Invalid Dynamic Link” response, not proof of downtime or DDoS. There is no independent measurement, telemetry, VenApp confirmation or demonstrated causality. Kept pending for insufficient evidence, without finding the claim false."
	},
	{
		"id": "qkl4sB9dwLXkDRlrWlHfg",
		"field": "registry_reason",
		"english": "VenariX published a specific hacking allegation against sisgeccom.org.ve. The sole image shows an individual Cloudflare visitor block, not access, alteration, exfiltration, DDoS or general unavailability. No original alleged-actor claim, SISGECCOM confirmation, independent measurement or technical evidence was recovered. The allegation remains pending verification, without a finding that it is false."
	},
	{
		"id": "iDKUp2AqJZ74hN_hRyyTQ",
		"field": "registry_reason",
		"english": "On 1 August 2024, CW+ published a Plataforma Patria takedown report attributed to unidentified social media. It provides no primary post, portal capture, independent measurement or Patria confirmation. Its images and embedded posts do not support this target; Check Point’s carteramovil.gob.ve figure concerns a different service. The claim remains pending for insufficient evidence, without asserting downtime, DDoS, access or data impact."
	},
	{
		"id": "auiyx7h1shYu4_2vVqrYG",
		"field": "registry_reason",
		"english": "On 9 August 2024, VenariX published an INPC/BCV hacking allegation attributed to Anonymous, without a primary claim, identified affected asset or technical evidence. The attached image concerns the separate 21-April GlorySec claim against BCV; it does not establish the alleged August event. El Estímulo does not mention this target. Kept pending for insufficient evidence, without asserting DDoS, access, alteration or affected data, or inferring a duplicate."
	},
	{
		"id": "7jYdB8McRD6ph_fz_jilY",
		"field": "registry_reason",
		"english": "Radio Miraflores reproduces a ministerial mention of BCV in an aggregate list of organizations allegedly affected by cyberattacks. The concrete payment problem described concerns Banco de Venezuela, a different entity. The sources establish no discrete technical event, attack date, method, actor or BCV-specific impact. Kept pending for insufficient evidence; neither falsity nor identity with another record has been established."
	},
	{
		"id": "rmgcCKxmUpw_legsLYCb9",
		"field": "registry_reason",
		"english": "Only a permalink attributed to @AnonGTReloaded and a local label for an alleged DDoS against tienda.movistar.com.ve remain. X’s official card again displays “Not found” in the browser; no original text, image, claim or independent corroboration was recovered. No recovered source content describes this incident. Retained as excluded provenance, without finding it false or deleting the record or URL."
	},
	{
		"id": "I6-rrPUvtiMBpKpzf8IUp",
		"field": "registry_reason",
		"english": "Efecto Cocuyo reported SAIME in a target list, and Check Point reproduced an image listing siic.saime.gob.ve subdomains with X marks. This documents a target allegation, not a verified attack or impact. The portal was functional during a later journalistic check, which does not rule out a brief earlier interruption. Independent measurements, technical evidence and authenticated attribution are missing; the claim remains pending, without declaring it false."
	},
	{
		"id": "I6-rrPUvtiMBpKpzf8IUp",
		"field": "description",
		"english": "On 7 August 2024, Efecto Cocuyo reported SAIME among targets mentioned by accounts presenting themselves as Anonymous during #OpVenezuela. The portal was functional when the outlet checked it, without establishing whether it had previously been affected. On 13 August, Check Point reproduced in Figure 2 an image labeled AnonHuntersLatam listing siic.saime.gob.ve subdomains with X marks. The figure documents the target list; it does not authenticate the original claim, the marks’ technical meaning, measurement, impact date, downtime, access, DDoS, alteration or exposed data. The general X post embedded by Efecto Cocuyo does not name SAIME. Kept pending for insufficient evidence; the later functional check does not rule out a brief earlier interruption."
	},
	{
		"id": "tbguardians-antv-2017-07-31",
		"field": "registry_reason",
		"english": "PanAm Post included ANTV among allegedly hacked or inaccessible portals on 31 July 2017, without a domain, capture, exact actor claim, measurement or independent corroboration. El Pitazo had documented the non-operational website in December 2016; that alternative does not prove continuous downtime or rule out another event in 2017. The allegation remains pending verification, without confirming attack, cause, impact or falsity."
	},
	{
		"id": "h_NN8qpojaznBv2BaSF-Q",
		"field": "registry_reason",
		"english": "The LeakBase URL preserves only the slug “14-m-venezuela-citizen-full-data”; the original thread was not recovered and the page shows the forum seizure. The DOJ notice confirms that operation, not the existence, origin, authenticity or impact of the alleged Venezuelan dataset. The local date is inherited, not a verified publication date. With no source content describing the incident, it remains excluded provenance, without declaring the vanished claim false or deleting evidence."
	}
] $english$::jsonb)
 AS p(id text,field text,english text);

-- Ignore only execution timestamps in the input fingerprint, allowing content
-- replay of the two prior deltas. All row content/provenance is guarded.
-- Within-transaction preservation below compares full untouched rows.
DO $$ DECLARE t record; data jsonb; fingerprint text; n bigint; BEGIN
 IF (SELECT count(*) FROM pg_tables WHERE schemaname='public')<>16 THEN RAISE EXCEPTION 'Unexpected table inventory'; END IF;
 FOR t IN SELECT * FROM jsonb_to_recordset($baseline$ [{"name":"attackers","n":87,"hash":"89983f70370ccb390f2746a195b99bc30a648e1e9fc83eea6c11a36a0d6d32eb"},{"name":"incident_attackers","n":373,"hash":"5822cee3ee31d8a6c5f9ee8cdfcf0e6b2592b49447dc5553aa883f9a5d036cd2"},{"name":"incident_chronology_events","n":717,"hash":"45c65249c27ee1f49d87eb8411853b4d1b060378955f0cc50c0a10da2aad6936"},{"name":"incident_classifications","n":362,"hash":"c29f1e1095f563c2126225b0e0c58b3624f5b2c98eb11e68dae9ef7bcb4519f3"},{"name":"incident_date_summaries","n":360,"hash":"8b62c9357c5c892429aeea9ce39f10ee12b0cec2956f4d6eaf5205d371efb971"},{"name":"incident_evidence_sources","n":1411,"hash":"f6a54ada48adbd3f1feec1821f34399e7359bf24ae4090c18e0f0b44ade0b864"},{"name":"incident_impacts","n":360,"hash":"394dd7dee94bce1116ad8434720a732ba25607f1a7345fb9a145d5a4942e3896"},{"name":"incident_severity_assessments","n":360,"hash":"2525513dbd47e844c27615873d9ccee01b808f52995e0e05a0ea7d665dc9c030"},{"name":"incident_submissions","n":0,"hash":"4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945"},{"name":"incident_vectors","n":361,"hash":"6d95afdf0db8dea611ddc76c36b4e8a6a617b62dbf1b6e9e09810dc0de9782de"},{"name":"incident_verifications","n":360,"hash":"7247cde7795cf93059dedd9a243e7eae1629942ffb5246dd14b003c61f75ff75"},{"name":"incident_victims","n":372,"hash":"d564f4077f87face2a50025eb1cff806c3c6072c4dc9a521e3fc5fe49d1892dd"},{"name":"incidents","n":360,"hash":"f2166df4f065b3cd1b8318c962290e7fe5b3c485ccd7c43b0837d8ff6caf1f50"},{"name":"record_correction_reports","n":0,"hash":"4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945"},{"name":"record_translations","n":1207,"hash":"97c1468daa24c09b6d26557f988baaff4d61369d0b313b556852a91f077d6387"},{"name":"victims","n":261,"hash":"716da1969fa1738dcc091ba4172642fbf2d14047db73700319617e24dc24ca85"}] $baseline$::jsonb) AS b(name text,n bigint,hash text) LOOP
  EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),''[]'') FROM public.%I r',t.name) INTO data;
  INSERT INTO followup_before VALUES(t.name,data);
  SELECT count(*),encode(sha256(convert_to(coalesce(jsonb_agg(v ORDER BY v::text COLLATE "C"),'[]')::text,'UTF8')),'hex')
   INTO n,fingerprint FROM (SELECT r-ARRAY['created_at','updated_at','accessed_at','registry_decided_at','verified_at'] AS v FROM jsonb_array_elements(data) r) x;
  IF n<>t.n OR fingerprint<>t.hash THEN RAISE EXCEPTION 'Unexpected baseline: %',t.name; END IF;
 END LOOP;
 IF (SELECT count(*) FROM followup_patch WHERE table_name='incidents')<>15 THEN RAISE EXCEPTION 'Expected 15 explicit incident decisions'; END IF;
END $$;

DO $$ DECLARE p record; assignments text; n bigint; BEGIN
 FOR p IN SELECT * FROM followup_patch ORDER BY table_name,id LOOP
  SELECT string_agg(format('%I=src.%I',key,key),', ' ORDER BY key) INTO assignments FROM jsonb_object_keys(p.vals) key;
  EXECUTE format('UPDATE public.%I dst SET %s,updated_at=transaction_timestamp()%s FROM jsonb_populate_record(NULL::public.%I,$1) src WHERE dst.%I=$2',
   p.table_name,assignments,CASE WHEN p.table_name='incident_evidence_sources' THEN ',accessed_at=transaction_timestamp()' ELSE '' END,p.table_name,p.key_name)
   USING p.vals,p.id;
  GET DIAGNOSTICS n=ROW_COUNT;
  IF n<>1 THEN RAISE EXCEPTION 'Expected one row for %/%',p.table_name,p.id; END IF;
 END LOOP;
END $$;
UPDATE incidents SET registry_decided_at=transaction_timestamp()
 WHERE id IN (SELECT id FROM followup_patch WHERE table_name='incidents');

INSERT INTO record_translations(id,record_type,record_id,field_name,source_locale,target_locale,source_hash,source_text,translated_text,provider)
 SELECT 'followups-20260908-'||e.field||'-'||i.id,'incident',i.id,e.field,'es','en',
 encode(sha256(convert_to(to_jsonb(i)->>e.field,'UTF8')),'hex'),to_jsonb(i)->>e.field,e.english,'editorial'
 FROM followup_english e JOIN incidents i ON i.id=e.id;

DO $$ DECLARE t record; p record; after_rows jsonb; before_normal jsonb; after_normal jsonb; actual jsonb; BEGIN
 FOR p IN SELECT * FROM followup_patch LOOP
  EXECUTE format('SELECT to_jsonb(r) FROM public.%I r WHERE %I=$1',p.table_name,p.key_name) INTO actual USING p.id;
  IF NOT actual @> p.vals THEN RAISE EXCEPTION 'Applied values mismatch %/%',p.table_name,p.id; END IF;
 END LOOP;
 FOR t IN SELECT * FROM followup_before LOOP
  EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),''[]'') FROM public.%I r',t.table_name) INTO after_rows;
  IF t.table_name='record_translations' THEN
   IF jsonb_array_length(after_rows)<>1227 OR NOT after_rows @> t.rows THEN RAISE EXCEPTION 'Translation preservation failed'; END IF;
  ELSE
   SELECT coalesce(jsonb_agg(v ORDER BY v::text COLLATE "C"),'[]') INTO before_normal
   FROM (SELECT r-COALESCE((SELECT ARRAY(SELECT jsonb_object_keys(ap.vals))||ARRAY['updated_at']||
    CASE WHEN ap.table_name='incidents' THEN ARRAY['registry_decided_at'] WHEN ap.table_name='incident_evidence_sources' THEN ARRAY['accessed_at'] ELSE ARRAY[]::text[] END
    FROM followup_patch ap WHERE ap.table_name=t.table_name AND r->>ap.key_name=ap.id),ARRAY[]::text[]) AS v FROM jsonb_array_elements(t.rows) r) x;
   SELECT coalesce(jsonb_agg(v ORDER BY v::text COLLATE "C"),'[]') INTO after_normal
   FROM (SELECT r-COALESCE((SELECT ARRAY(SELECT jsonb_object_keys(ap.vals))||ARRAY['updated_at']||
    CASE WHEN ap.table_name='incidents' THEN ARRAY['registry_decided_at'] WHEN ap.table_name='incident_evidence_sources' THEN ARRAY['accessed_at'] ELSE ARRAY[]::text[] END
    FROM followup_patch ap WHERE ap.table_name=t.table_name AND r->>ap.key_name=ap.id),ARRAY[]::text[]) AS v FROM jsonb_array_elements(after_rows) r) x;
   IF after_normal IS DISTINCT FROM before_normal THEN RAISE EXCEPTION 'Unapproved change in %',t.table_name; END IF;
  END IF;
 END LOOP;
 IF (SELECT count(*) FROM record_translations tr JOIN followup_english e ON tr.id='followups-20260908-'||e.field||'-'||e.id
  JOIN incidents i ON i.id=e.id WHERE tr.source_text=to_jsonb(i)->>e.field AND tr.translated_text=e.english
  AND tr.source_hash=encode(sha256(convert_to(tr.source_text,'UTF8')),'hex'))<>20 THEN RAISE EXCEPTION 'Translation content/hash mismatch'; END IF;
 IF (SELECT jsonb_object_agg(registry_status,n) FROM (SELECT registry_status,count(*) n FROM incidents GROUP BY registry_status) s)<>
  '{"included":332,"pending_verification":13,"excluded":15}'::jsonb THEN RAISE EXCEPTION 'Status counts mismatch'; END IF;
 IF jsonb_build_object('incidents',(SELECT count(*) FROM main_registry_incidents),'sources',(SELECT count(*) FROM registry_incident_evidence_sources),
  'events',(SELECT count(*) FROM registry_incident_chronology_events),'victims',(SELECT count(DISTINCT victim_id) FROM registry_incident_victims),
  'attackers',(SELECT count(DISTINCT attacker_id) FROM registry_incident_attackers))<>'{"events":655,"sources":1307,"victims":247,"attackers":80,"incidents":332}'::jsonb THEN RAISE EXCEPTION 'Public counts mismatch'; END IF;
 IF EXISTS(SELECT 1 FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace AND NOT convalidated) THEN RAISE EXCEPTION 'Unvalidated FK'; END IF;
 IF EXISTS(SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources s ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL)
  OR EXISTS(SELECT 1 FROM incident_vectors c LEFT JOIN incident_evidence_sources s ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL)
  OR EXISTS(SELECT 1 FROM incident_attackers c LEFT JOIN incident_evidence_sources s ON s.id=c.claim_source_id AND s.incident_id=c.incident_id WHERE c.claim_source_id IS NOT NULL AND s.id IS NULL)
  THEN RAISE EXCEPTION 'Dangling or cross-incident evidence reference'; END IF;
END $$;
COMMIT;
