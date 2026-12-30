# Scope review: `3P32wC-JM5wnfqAxAuFJI` (row 77)

Review date: 2026-09-08 UTC. This is a local, read-only scope review. The
current database graph and all 14 attached source rows were re-read locally;
the source-level browser work below is explicitly carried forward from Root's
complete inspection on 2026-08-31 (not represented as a fresh fetch). The
prior audit's exact X/browser and media gates are therefore used rather than
repeating challenge-prone source requests.

## Scope decision

**English status/recommendation: `excluded` / `outside_scope`.** The strongest
supported description is selective or intermittent DNS/HTTP access filtering
by or across Venezuelan network operators, with reported loss of access to two
news sites. OONI's measurements are useful evidence of anomalies, but they do
not establish a malicious attack against either site, an unauthorized access
attempt, theft, malware, or DDoS. The observed operator/network surface is not
evidence of the administrative decision-maker or a cyber attacker.

**Estado/recomendación en español: `excluded` / `outside_scope`.** La
evidencia permite conservar, como contexto histórico, una interferencia de
acceso DNS/HTTP selectiva o intermitente y una pérdida de disponibilidad
reportada. No documenta acceso no autorizado o intento de acceso, robo,
malware ni DDoS contra los medios. La censura o el filtrado administrativo de
operadores no debe relabelarse como ataque cibernético sólo porque produjo
indisponibilidad.

This is not a copyright or platform-moderation case. It is outside the current
predicate because the documented event is operator censorship/access filtering,
not malicious third-party activity against a system, service, account or data.
No separately supported attack is present in this record. Do not use
`pending_verification`: that state is for an insufficiently supported event
that is otherwise in scope.

## Fresh local graph check

The read-only Docker database `registrociberve-incident-audit`, database
`incident_registry_scope_test`, returned 360 incidents with status counts of
352 `included`, 2 `pending_verification`, and 6 `excluded`; it has 1,411
evidence rows, 717 chronology rows and 1,199 translation rows. Row 77 is still
stored as `included` / `registry_criteria_met`, with the previous reason
stating that inclusion does not confirm every claim. No database write is
authorized or made by this packet.

The complete row currently contains:

- Two direct victims: Armando.info (`armando.info`) and El Pitazo
  (`elpitazo.net`), both private communication-media organizations.
- Four chronology events: El Pitazo's 1 August report; Armando.info testing on
  13 August; the OONI publication on 16 August; and the 17–22 August El Pitazo
  measurement period reported retrospectively.
- One facilitator relation, “Operadoras venezolanas de Internet,” with CANTV,
  Movistar Venezuela, Digitel and Movilnet as aliases. Its own record says
  these are observed implementation/transit surfaces, not a single malicious
  actor or the administrative decision-maker.
- Primary classification `availability / selective_isp_blocking` and primary
  vector `web`, both medium confidence and sourced to OONI. The impact records
  service disruption, availability, systems and people impact, but no
  confidentiality/integrity/data compromise, exposed data, credentials,
  financial loss or CVE.
- Verification is `retain_with_corrections` with OONI as strongest source,
  while explicitly listing the missing decision-maker/order, raw measurements,
  duration and any access/alteration/extraction evidence. Under the later user
  scope rule, that evidentiary record is an out-of-scope disposition, not a
  reason to retain the incident as an unconfirmed attack.

There are no incident-local translation rows for the incident, its chronology,
classification, vector, impact, severity, verification or the 14 sources.
The six current translations are shared identity fields only: four English
translations for the operator-attacker `profile_summary` and
`known_attack_vectors[0..2]`, plus `industry` for each of the two victims.
They do not add incident evidence or change the scope result.

## Individual source review

All 14 rows below are attached in the local graph. Availability, content,
identity, date and quality are based on the historical source gate unless
marked otherwise. “Supports” means supports the narrow report of access
interference or its publication, not an in-scope malicious attack.

| # / source and language | Availability and actual content | Date, identity and quality | Supported scope / verdict |
|---|---|---|---|
| 1. [`gt73j56U-AbET1mL2h1R6`](https://latamjournalismreview.org/articles/ipys-venezuela-reports-selective-blocking-of-news-sites-el-pitazo-and-armando-info-by-internet-providers/) (EN) | Full live article rendered in Chromium on 2026-08-31. Reports IPYS's selective/intermittent blocking of both outlets, El Pitazo's victim-stated approximate 50% visit reduction, and the named network operators. DDoS statements are separate context in the article. | Paola Nalvarte / LatAm Journalism Review (Knight Center), 22 Aug 2018; medium-quality secondary report. | Supports public reporting and attributed impact; no independent telemetry, order, attacker or qualifying attack. **Partial support; outside scope.** |
| 2. [`piIijtuAGVrVUFMOdKWyX`](https://latamjournalismreview.org/es/articles/ipys-venezuela-reporta-bloqueos-selectivos-de-proveedores-de-internet-a-los-sitios-periodisticos-el-pitazo-y-armando-info/) (ES) | Full Spanish live article rendered on 2026-08-31. Same material as source 1, including the distinction between access blocking and separately reported DDoS events. | Paola Nalvarte / Latam Journalism Review, 22 Aug 2018; medium secondary. | Preserves the Spanish account but is a language duplicate, not independent corroboration. Supports access-interference reporting only. **Partial support; outside scope.** |
| 3. [`XZBQzZy2gdIazSAdEcxx2`](https://www.caracaschronicles.com/2018/08/21/double-attack-against-armando-info/) (EN) | Full live article rendered. Reports blocking of Armando.info based on IPYS/OONI/Venezuela Inteligente, but combines it with unrelated judicial pressure; the padlock hero and promotional video are not telemetry. | Gustavo Hernández A. / Caracas Chronicles, 21 Aug 2018; medium secondary. | Supports circulation of the blocking report only. The categorical headline, legal material and media do not prove an attack, actor or censorship order. **Partial support; outside scope.** |
| 4. [`NU92Yd2aqqB10V21YoVkU`](https://www.caracaschronicles.com/2018/08/13/the-government-blocks-el-pitazo-for-a-third-time/) (EN) | Full live article rendered. Reports El Pitazo's third block in 11 months, domain changes and the director's statement that operators and Conatel did not explain the reason. | Gustavo Hernández A. / Caracas Chronicles, 13 Aug 2018; medium secondary. | Supports El Pitazo chronology and absent official explanation. “The government” in the headline is not proof of a decision-maker or malicious attack. **Partial support; outside scope.** |
| 5. [`zN01W6q_nLuzj8in6MoSH`](https://efectococuyo.com/la-humanidad/armando-info-sufre-bloqueos-por-htpp-desde-operadores-privados-y-cantv/) (ES) | Full live article rendered. Reproduces IPYS's statement that 10 of 22 Armando.info tests showed HTTP blocking and names CANTV, Movistar and Digitel; the body has a “13 de enero” typo for 13 August and mentions the 31 July DDoS as prior context. | Ronny Rodríguez Rosas / Efecto Cocuyo, 15 Aug 2018; medium secondary. | Supports the contemporary IPYS claim, preserving its numerical conflict with OONI's later 21-row/seven-failure table. No attack telemetry or attribution. **Partial support; outside scope.** |
| 6. [`audit-src-3P32wC-JM5wnfqAxAuFJI-7`](https://ooni.org/post/venezuela-internet-censorship/) (EN) | Full technical report, methodology, tables and limitations rendered. OONI documents persistent DNS anomalies for three El Pitazo domains across CANTV, Digitel, Movistar and Movilnet; for Armando.info it lists 21 results on 13 August, seven CANTV HTTP failures and 14 accessible results, including three from CANTV. No block page was detected; OONI notes false positives/non-uniform coverage and says intentional blocking of Armando.info remained unclear. | OONI / IPYS Venezuela / Conexión Segura y Libre, 16 Aug 2018; Tor section updated 19 Oct 2018; high-quality primary technical research. | Strongest evidence for network anomalies and the limits of the blocking inference. It does not establish unauthorized access, theft, malware, DDoS, malicious intent or a responsible operator. Tor material and other cards are separate context. **Supports access filtering only; outside scope.** |
| 7. [`audit-src-3P32wC-JM5wnfqAxAuFJI-8`](https://elpitazo.net/pitazo-radio/audio-sofisticado-bloqueo-informatico-impide-acceso-a-el-pitazo/) (ES) | The exact page returned Cloudflare 403 on the historical check, but its complete indexed body was recovered. The official SoundCloud item was visible and played to 14 seconds; the linked DNS YouTube page was visible but playback was anti-bot gated. | Redacción El Pitazo, 2 Aug 2018; high-quality first-party victim statement, with current access limitation. | Supports the victim's report that domains were inaccessible since the night of 1 August and that providers/Conatel gave no explanation. The audio and tutorial are not independent telemetry. **Supports reported blocking only; outside scope.** |
| 8. [`audit-src-3P32wC-JM5wnfqAxAuFJI-9`](https://prodavinci.com/bloqueado-por-tercera-vez-portal1-el-pitazo/) (ES) | Full live page rendered. Reports César Batiz's account of the 1 August DNS block, affected ABA/Digitel/Movistar access, and partial Inter access; the logo image has no technical value. | Prodavinci, 3 Aug 2018; medium-quality contemporary secondary interview. | Supports El Pitazo's start/domains/networks and the absence of an identified order; no independent measurements or attack method. **Partial support; outside scope.** |
| 9. [`audit-row77-efecto-2019`](https://efectococuyo.com/la-humanidad/ipys-efecto-cocuyo-y-el-pitazo-afectados-por-nuevos-episodios-de-bloqueos-digitales/) (ES) | Full live retrospective article rendered. Its generic `ERR_CONNECTION_RESET` illustration has no date/target and was rejected as telemetry. | Shari Avendaño / Efecto Cocuyo, 19 Jun 2019 (visible update 27 Jul 2023); medium secondary/context. | Specifically corrects the 625/692 figure: it attributes 17–22 August 2018 attempts to El Pitazo, not Armando.info. The 2019 event is separate and the source is downstream of IPYS. **Supports chronology correction only; outside scope.** |
| 10. [`audit-row77-x-armando-1027628606581817344`](https://x.com/ArmandoInfo/status/1027628606581817344) (ES) | Exact official X card was rendered in Chromium; no attached card media. The linked ESET VPN tutorial page was visible but playback was anti-bot gated. | `@ArmandoInfo`, 9 Aug 2018 18:52:06.882 UTC; high-quality primary victim statement. | Says readers had access problems and recommends a VPN, but gives no network, method, duration, attack or actor. **Supports perceived access loss only; outside scope.** |
| 11. [`audit-row77-x-elpitazo-1031243048586539008`](https://x.com/ElPitazoTV/status/1031243048586539008) (ES) | Exact official X card rendered; no attached media. | `@ElPitazoTV`, 19 Aug 2018 18:14:37.009 UTC; high-quality primary victim statement. | Says the portal had been blocked for more than two weeks and that reporting would use allied outlets. Supports perceived duration/editorial mitigation, not technical cause or attack. **Supports access-loss report only; outside scope.** |
| 12. [`audit-row77-x-vesinfiltro-1028975238216916993`](https://x.com/vesinfiltro/status/1028975238216916993) (ES) | Exact official X card rendered; its one image was inspected and is a general VPN/Tor-evasion instruction, not target telemetry. | `@vesinfiltro`, 13 Aug 2018 12:03:08.883 UTC; medium-quality researcher timeline statement. | Says the group was studying an *apparent* Armando.info block in CANTV. The deliberately preliminary wording supports an investigation start, not a confirmed attack or intent. **Timeline support only; outside scope.** |
| 13. [`audit-row77-x-ipys-1029165159535849472`](https://x.com/ipysvenezuela/status/1029165159535849472) (ES) | Exact official X card rendered; no media. | `@ipysvenezuela`, 14 Aug 2018 00:37:49.654 UTC; medium-quality primary partner statement. | Claims OONI, Venezuela Inteligente and IPYS detected “censorship” of Armando.info by private/state operators. It supplies no underlying data and is stronger than OONI's later caveat. **Supports attributed censorship claim only; outside scope.** |
| 14. [`audit-row77-x-ipys-1029165505406558209`](https://x.com/ipysvenezuela/status/1029165505406558209) (ES) | Exact official X card rendered; no media. | `@ipysvenezuela`, 14 Aug 2018 00:39:12.116 UTC; medium-quality primary partner statement. | States that 10/22 tests showed HTTP blocking across CANTV, Movistar and Digitel. This is the primary source for that figure, which conflicts with OONI's 21-result/seven-failure table; it does not establish an attack. **Supports attributed measurement claim only; outside scope.** |

### Source-set conclusion

The source set is internally useful for a bounded historical account: El Pitazo
reported loss of access from 1 August; Armando.info reported access problems;
OONI measured DNS/HTTP anomalies; IPYS published a conflicting summary; and
secondary outlets reproduced those accounts. The sources do not move beyond
network-level filtering/censorship into an in-scope attack predicate. “Blocked,”
“censorship” and “sophisticated blocking” are descriptions or source claims,
not proof of malicious third-party access, exploitation, malware, theft or
DDoS.

## DDoS separation and duplicates

The June 29–30 El Pitazo DDoS, the 31 July Armando.info DDoS reference, and the
November El Pitazo DDoS are not evidence for this August DNS/HTTP event. The
prior audit detached the June and November DDoS source relationships and removed
the 31 July DDoS chronology item from this row; their separate source/incident
history must remain separate. In particular, a DDoS sentence quoted by a media
source does not convert the access-filtering episode into DDoS.

The prior all-360-record comparison found no duplicate for this row. Row 75's
El Pitazo DDoS and row 82's March 2019 Armando.info DDoS remain distinct. No
merge, deletion, source retirement or new incident is proposed.

## Reconciliation action

Root should reconcile the current stored `included` status to
`excluded` / `outside_scope` under the 2026-09-08 user clarification, while
preserving this source history and the detached DDoS records. No production,
Appwrite, deployment, database write, deletion or new incident action was
performed by this review.

## Root adjudication and fresh source checks

Root accepts the scope recommendation, with two precision corrections: the
stored reason code remains `outside_scope` in both languages, and OONI does
identify the networks on which filtering was measured. That does not identify
the administrative decision-maker or establish unauthorized compromise of the
publishers. The scope exclusion is not a finding that censorship was lawful,
harmless, or fabricated.

On 2026-09-08 Root freshly read the canonical OONI report and its separate
El Pitazo and Armando.info findings. It supports ISP-layer filtering, with
weaker conclusions for Armando.info. The previously detached DDoS evidence
must not be used to change this event's nature.

Root also individually rendered all five attached exact posts in a dedicated
Chromium tab using `https://platform.twitter.com/embed/Tweet.html?id=ID`.
This was actual browser-visible post content, not HTTP/oEmbed reachability.

| Exact post ID | Fresh browser result and supported content |
|---|---|
| `1027628606581817344` | Visible `@ArmandoInfo`, 9 August 2018: access problems and VPN advice; no intrusion claim. |
| `1031243048586539008` | Visible `@ElPitazoTV`, 19 August 2018: extended access blocking and publication through partner outlets. |
| `1028975238216916993` | Visible `@vesinfiltro`, 13 August 2018: investigation of apparent CANTV blocking. The quoted-post image was visually inspected and contains generic VPN/Tor advice, not incident telemetry. |
| `1029165159535849472` | Visible `@ipysvenezuela`, 13 August 2018 local display: attributed censorship report, not evidence of site compromise. |
| `1029165505406558209` | Visible `@ipysvenezuela`, 13 August 2018 local display: the 10/22 HTTP-blocking claim, still distinguished from OONI's different table. |

The other eight web-source rows retain explicitly historical availability
checks from the completed audit. Their recorded contents were reviewed for
this scope decision; no fresh reachability is asserted for those eight rows.
No source metadata, URL, content field, evidence relationship, or earlier audit
decision is overwritten by this follow-up. See the root follow-up ledger for
the separately recorded local disposition transaction and validation.
