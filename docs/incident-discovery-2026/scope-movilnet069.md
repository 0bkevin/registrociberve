# Revisión de alcance: Movilnet GSM y cortes de fibra (fila 69)

**Incidente:** `OsFmNS2GkwW0_LCeDJBr9`<br>
**Fila:** 69<br>
**Víctima:** Telecomunicaciones Movilnet, C.A. (`movilnet.com.ve`)<br>
**Revisión:** 2026-09-08 UTC<br>
**Base consultada:** contenedor local de sólo lectura `registrociberve-incident-audit`, base `incident_registry_scope_test`, usuario `postgres`.

Esta es una revisión editorial de alcance de un solo registro. No se hizo una
escritura en la base de datos, despliegue, importación, alta de incidente,
eliminación ni cambio de fuentes. La inspección completa de los seis artículos
se documenta abajo; donde la disponibilidad actual cambió, se distingue el
contenido recuperado en la auditoría anterior de la accesibilidad actual.

## Disposición recomendada

| Campo | Valor actual local | Recomendación | Motivo breve |
|---|---|---|---|
| `registry_status` | `included` | **`pending_verification`** | Existe una denuncia oficial y específica de que acciones hostiles afectaron la plataforma GSM, pero no hay evidencia técnica independiente. |
| `registry_reason_code` | `registry_criteria_met` | **`insufficient_evidence`** | La evidencia permite registrar una alegación de actividad maliciosa de terceros, no certificar su mecanismo, autoría ni relación con los cortes físicos. |

### Estado recomendado en español

**`pending_verification` / `insufficient_evidence`.** El ministro Hugbel Roa,
según el informe contemporáneo de AFP, afirmó que «acciones terroristas» habían
afectado la plataforma GSM de Movilnet, dejando sin comunicación a siete de sus
trece millones de usuarios; el mismo reporte también menciona nueve cortes de
fibra óptica. Esa es una alegación específica de actividad maliciosa de
terceros contra un servicio, por lo que no debe tratarse como una simple falla
genérica ni como sabotaje físico aislado. Sin embargo, las seis fuentes son
reproducciones periodísticas de declaraciones y no aportan telemetría,
peritaje, registros del operador, evidencia de intrusión o un reclamo del actor
que vincule GSM o la fibra con The Binary Guardians. La alegación es apta para
mantener el expediente bajo verificación, pero la evidencia es insuficiente
para `included`.

La recomendación no confirma que ocurriera un ciberataque. Tampoco afirma que
los nueve cortes fueran falsos o que necesariamente fueran parte del mismo
hecho: su relación causal con la interrupción GSM permanece desconocida.

### Recommended status in English

**`pending_verification` / `insufficient_evidence`.** In the contemporary AFP
report, Science and Technology Minister Hugbel Roa alleged that “terrorist
actions” affected Movilnet’s GSM platform and left seven of thirteen million
users without communication; the same report separately mentioned nine fiber
cuts. That is a specific allegation of malicious third-party activity against
a service, so this record is not merely a generic outage or physical-sabotage
case. Nevertheless, all six attached sources are journalistic reproductions of
official or secondary claims. None supplies independent telemetry, operator
logs, forensic evidence of unauthorized access, or an actor claim tying GSM or
the fiber cuts to The Binary Guardians. The allegation is otherwise in scope
and should remain pending, but the supporting evidence is insufficient for
`included`.

This recommendation does not confirm that a cyberattack occurred. It also does
not find that the nine cuts were false or necessarily part of the same event;
their causal relationship to the GSM interruption remains unknown.

The separate 7 August 2017 Binary Guardians website campaign must not be used
to fill this evidentiary gap. The campaign records concern public websites, and
the attached AFP copies explicitly separate those website claims from the GSM
service report. The distinct `tbguardians-movilnet-web-2017-08-07` record remains
separate and is not merged into this incident.

## Local record and complete graph

The read-only database contains 360 incidents, 1,411 evidence sources, 717
chronology rows, 261 victim entities, 372 incident-victim links, 87 attacker
entities, 373 incident-attacker links, 362 classifications, 361 vectors, 360
impacts, 360 severity assessments, 360 verifications and 1,199 translation
rows. Status totals are 352 `included`, 2 `pending_verification` and 6
`excluded`. Row 69 is currently stored as `included` with
`registry_reason_code=registry_criteria_met`; the proposed disposition above
is not applied by this packet.

The incident-local graph currently contains:

| Relation/table | Rows and current content |
|---|---|
| `incidents` | One row. Title: “Autoridades reportaron una interrupción de Movilnet que afectó a siete millones de usuarios y nueve cortes de fibra óptica en Venezuela”. The description correctly says Roa reported a 9 August GSM interruption affecting seven of thirteen million users, nine fiber cuts affecting internet in seven states, and an investigation; it expressly says mechanism, authorship, causal linkage and connection to the website campaign are unproven. |
| `incident_victims` | One direct victim: Movilnet, state-owned wireless communication service, `criticality=essential`, `public_service=true`. |
| `incident_attackers` | One placeholder relation, `Actor desconocido`, role `unknown`, attribution `unknown`, with no claim source. Its summary says the official “foreign agents” allegation identifies no perpetrator and that the Binary Guardians claim concerns the separate website campaign. No actor should be invented. |
| `incident_classifications` | Primary `availability / telecommunications_service_outage`, confidence `medium`, sourced to the Phys.org AFP copy. Rationale limits the finding to the reported service interruption and says cyber mechanism, causal link to fiber and perpetrator are unestablished. |
| `incident_vectors` | Primary `unknown`, confidence `low`. The stored detail keeps open cyber, configuration/infrastructure failure, physical damage and other causes and says the relationship among reported events is unknown. |
| `incident_impacts` | `service_disrupted=true`, `availability_impacted=true`, `service_availability_impacted=true`, `people_impacted=true`, `systems_impacted=true`; no exfiltration, data leak, personal/payment/credential data, financial loss or CVE. Affected systems are the reported GSM platform, fiber network and internet connectivity. The seven-million figure is a reported subscription/user count, not verified distinct people; no duration or recovery is established. |
| `incident_severity_assessments` | `high`, functional impact `degraded_critical`, information impact `unknown`, recoverability `unknown`, scope `multiple_systems`, critical-service impact `degraded`, public-confidence impact `significant`, confidence `medium`. The rationale bases this on the official reported scale while noting absent duration, recovery, mechanism, causal linkage and independent measurement. |
| `incident_date_summaries` | `primary_timeline_date=2017-08-09`, confidence `medium`; `publicly_reported_at=2017-08-10`; `official_statement_date=2017-08-10`; no attacker-claimed date or probable start date. |
| `incident_verifications` | `has_official_statement=true`; strongest URL is the complete AFP copy at Phys.org; recommendation currently `retain_with_corrections`. Missing items are independent GSM telemetry, duration/recovery, technical cause, independent verification of the nine cuts, causal relation among GSM/fiber/web events and technical attribution. Conflicts note that four rows are AFP-family reproductions, IT Security Guru strengthens causality without support, and the sources move among GSM, fiber and websites without demonstrating one technical event. |
| `incident_chronology_events` | Three rows: 7 Aug website campaign as explicitly separate context; 9 Aug reported GSM interruption and nine cuts; 10 Aug Roa's statement with the figures and foreign-agent allegation. |

The actor placeholder and the separate 7 August chronology row are useful
uncertainty/context fields; neither supports attributing this service event to
The Binary Guardians.

## Translation state

There are no current incident-local translations for the incident, its six
sources, three chronology events, classification, vector, impact, severity,
date summary or verification. Two shared entity translations are attached to
the graph:

- victim `nsJiYI-lxx-kfwdxrrbMA`, field `industry`: `servicios de comunicación inalámbrica` → `wireless communication services` (`deepl`, Spanish to English);
- unknown actor `UFclUDqtixWulbmulGaQ-`, field `profile_summary`: “No se identificó un actor confiable para este reclamo…” → “No trusted actor was identified for this claim…” (`deepl`, Spanish to English).

Neither translation adds evidence or changes the scope assessment. No
translation row is deleted or edited in this review.

## Individual attached-source review

All six evidence rows are retained in the local graph. “Supports” below means
supports publication of the official allegation or historical context, not
independent proof of a cyber mechanism. Sources 1–4 are one AFP wire family;
they are not four independent confirmations.

| # / evidence ID and source | Accessibility and actual content | Identity, date and quality | Scope result and limitations |
|---|---|---|---|
| 1. `9HNwgN4jxCxUcy1R3sn-q` — [AFP via Phys.org](https://phys.org/news/2017-08-cyberattack-millions-mobile-venezuela.html) | The live page was readable in full. It says the government reported a “massive cyberattack” that also left seven million mobile users without service; quotes Roa that “terrorist actions” affected Movilnet GSM on Wednesday; reports nine fiber cuts affecting internet in seven states; and says foreign agents allegedly helped. It separately says The Binary Guardians claimed attacks on government, Supreme Court and National Assembly websites. | AFP via Phys.org; displayed 10 August 2017. Medium-quality complete contemporary wire report; strongest accessible copy of the official allegation. | Strongest public account that a government official made a specific GSM cyberattack allegation. It is not operator telemetry, a forensic report or independent confirmation; it does not prove that the website claim caused GSM/fiber effects. |
| 2. `eatKvpxanBj1WCPysOgUw` — [AFP via SecurityWeek](https://www.securityweek.com/cyberattack-leaves-millions-without-mobile-phone-service-venezuela/) | Live page read in full. It repeats the same AFP account and quote: seven of thirteen million GSM users affected, nine fiber cuts in seven states, “foreign agents,” and an investigation. It describes The Binary Guardians’ claim as attacks on websites. | By AFP on SecurityWeek; 11 August 2017, 03:14 AM ET. Medium-quality secondary host carrying the same AFP wire. | Supports that the allegation was publicly circulated, but is not an independent count, investigation or technical source. The same URL is reused as context in the separate 7 August Movilnet website record; that reuse does not link the two events. |
| 3. `_wKBBVsYWa094AoPTcfxl` — [Runrun.es / AFP](https://runrun.es/noticias/322148/ciberataque-a-movilnet-dejo-sin-telefonia-celular-a-siete-millones-de-usuarios/) | The current exact URL returns an anti-bot/challenge body rather than the article in ordinary extraction. The prior replacement-owner review inspected the complete Spanish page, which reproduces the official GSM interruption, seven-million figure and nine-cut report. | Runrun.es / Agence France-Presse; 10 August 2017. Medium-quality Spanish secondary copy; same AFP family as sources 1, 2 and 4. | Useful language copy of the official allegation, but current access is limited and it adds no independent measurement, operator statement or technical causality. |
| 4. `ujXe1DqOUc8PmIXKCgK0a` — [AFP via Inquirer Technology](https://technology.inquirer.net/65921/venezuela-politics-cyberattack-internet-communications) | The current page returns HTTP 403. The stored [Wayback capture](https://web.archive.org/web/20190920230827id_/https://technology.inquirer.net/65921/venezuela-politics-cyberattack-internet-communications) was recovered in the prior complete review and preserves the AFP body, including GSM, seven million, nine cuts and the separated website claim. The page displayed 11 August while JSON-LD gave 10 August UTC. | AFP via Inquirer Technology; JSON-LD 10 August 2017, displayed page date 11 August 02:54. Medium-quality wire reproduction; same AFP family. | Archive preserves publication content but supplies no new evidence. Current 403 and the local/display date difference must remain explicit. |
| 5. `VUZHtz8sahTRbhY4TB_AD` — [IT Security Guru](https://www.itsecurityguru.org/2017/08/16/venezuelas-public-telcos-collapse-under-cyber-attack/) | The full article was inspected in the completed review; its accessible text is a short digest saying CANTV and Movilnet fiber/mobile services were “switched off” by a continued, concerted cyberattack, broadly attributed to The Binary Guardians, and that many `.ve` websites were blocked. It links “View Full Story” to Rapid TV News; that upstream is dead/does not preserve the claimed details. | The Gurus / IT Security Guru; 16 August 2017. Low-quality late digest, dependent on an unavailable upstream, with no published telemetry or first-party record. | Retain only as low-confidence context. Its stronger causal and attribution language must not override AFP’s actual attribution of the claims or be used to connect the GSM/fiber event to the website campaign. |
| 6. `G-0kxWVw8o6vHUFN7ASKT` — [PTI via Oneindia (stored URL)](https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2525632.html) | The exact stored URL currently returns HTTP 200 but redirects to an unrelated Utkal Express derailment article; it no longer exposes the stored incident. The prior replacement-owner review inspected the historical PTI article represented by this row, which repeats the official seven-million GSM claim, nine cuts, foreign-agent allegation and separate website campaign. A current Oneindia search result exposes the same article under a different numeric URL, `2519572`, indicating URL/ID drift rather than fresh support for the attached URL. | PTI via Oneindia; 11 August 2017, 09:30 IST. Medium-quality wire reproduction when historically available. | Preserve the row as historical provenance with the URL-drift limitation. It is not current live support and is not independent technical evidence; no content from the unrelated current redirect should be attributed to this incident. |

### Evidence-family conclusion

The six rows give three evidentiary layers: (1) one AFP account copied by four
hosts, (2) a PTI copy of the official account, and (3) a later IT Security Guru
digest dependent on a dead upstream. Together they establish that an official
GSM cyberattack allegation was publicly reported. They do not establish the
actual cyber mechanism, unauthorized access, malware, DDoS, operator telemetry,
perpetrator or causal unity with the physical cuts. The strongest source’s
language is itself attributed to the government; “government said” is not a
technical finding.

## Separation from related CANTV/Movilnet records and duplicate check

The read-only inventory contains 16 records whose title or victim graph refers
to CANTV/Movilnet, including this row, and 29 records dated 7 August 2017. The
comparison found no duplicate for row 69:

- `tbguardians-movilnet-web-2017-08-07` concerns a reported public-website
  campaign target. Its own graph says no source proves that
  `movilnet.com.ve` was unavailable, defaced or technically affected. The AFP
  GSM article is attached there only as later context.
- `tbguardians-cantv-2017-08-07` concerns a reported CANTV portal fall during
  the website campaign. Its graph separately records the 9 August CANTV/NIC.ve,
  fiber and Movilnet statements and expressly does not transfer those effects
  to the portal record.
- Earlier CANTV/Movilnet records (2011 data claim, 2014 website defacement and
  2016 CANTV denial-of-service report) have different dates, surfaces and
  claims. Later phishing, account/data claims, CANTV route anomaly and other
  2024–2026 records are also distinct.
- The 7 August chronology row in this incident is correctly labeled separate
  context. It must not be converted into evidence that The Binary Guardians
  caused the 9 August GSM interruption or fiber cuts.

No duplicate, merge candidate, deletion candidate or source-retirement action
is proposed. Preserve the six evidence rows and the uncertainty fields while
changing only the eventual registry disposition in a separately authorized
local correction.

## Final scope conclusion

### Español

**Reclasificar localmente a `pending_verification` / `insufficient_evidence`.**
La fuente AFP completa y sus copias PTI/AFP documentan una acusación oficial
concreta de actividad maliciosa contra la plataforma GSM, suficiente para no
excluir el registro como simple interrupción genérica o daño físico. La
evidencia no alcanza `included`: no hay telemetría, peritaje, logs del operador,
prueba de acceso o mecanismo, reclamo específico de The Binary Guardians ni
relación causal demostrada entre GSM, los cortes y los sitios web. El digest de
IT Security Guru es tardío, dependiente de un enlace muerto y demasiado fuerte
para sostener atribución. Mantener el expediente con sus seis fuentes y
separarlo de la campaña web del 7 de agosto.

### English

**Locally reclassify to `pending_verification` / `insufficient_evidence`.** The
complete AFP report and the PTI/AFP copies document a concrete official
allegation of malicious activity against the GSM platform, so the record should
not be excluded as a generic interruption or physical damage alone. The
evidence does not reach `included`: there is no telemetry, forensic report,
operator log, access proof, mechanism, specific The Binary Guardians claim or
demonstrated causal link among GSM, the cuts and the websites. IT Security
Guru’s late digest depends on a dead upstream and is too strong to support
attribution. Preserve the record and all six sources, separately from the
7 August website campaign.

No production or database correction is performed by this packet.

## Root adjudication: accepted with one source-URL repair

Root independently read the AFP report and accepts `pending_verification` /
`insufficient_evidence`, preserving the distinction between GSM, physical cuts,
and the separate website campaign.

Root also confirmed the owner's source-6 warning in a real browser: the stored
URL with numeric ID `2525632` redirects to
`https://www.oneindia.com/india/utkal-express-derailment-trains-on-meerut-line-cancelled-or-diverted-till-6pm-2525632.html`,
an unrelated Indian railway article. The current
[correct article, ID `2519572`](https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2519572.html)
was opened and read: PTI, 11 August 2017, 09:30 IST, reproducing the GSM/fiber
allegation and distinguishing the website claim. Its representative image is
not incident proof. This is a URL repair, not new independent corroboration.

The local correction will retain source ID `G-0kxWVw8o6vHUFN7ASKT`, its title,
date, quality and claim limits, replace only the incorrect URL and access
metadata, and append the previous URL and the inspection finding to
`traceability`. An unrelated URL is not mislabeled as an archived copy.
No source or incident is deleted. The root follow-up ledger records the actual
local transaction and validation separately from this read-only owner proposal.
