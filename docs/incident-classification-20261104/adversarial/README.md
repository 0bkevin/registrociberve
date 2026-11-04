# Adversarial review of the classification (2026-11-04)

After the first classification pass, every one of the 464 records was re-checked by independent Codex reviewers. Their instruction was to find what was wrong, working from the sources themselves rather than the stored notes. The orchestrator then adjudicated every proposed change.

## Rejected first attempt

The first round used `gpt-6-luna` with 39 incidents per reviewer, and it was discarded in full. The reviewers wrote one identical or templated justification per batch, copied stored dossier text instead of reading the sources, and proposed zero changes across about 350 incidents. Their outputs are not used anywhere.

## Verifiable-evidence round (used)

23 reviewers (`gpt-6.1-sol`, 20–21 incidents each) worked under two rules, with every output required to pass `validate_v2.py`:

- **Fetching.** Reviewers could only fetch sources through `fetch.py`, which saves the visible page text and the HTTP status.
- **Quotes.** Every source claimed as "checked" needed a quote that the validator found **verbatim in the saved page** and **not** in the stored dossier. "Unreachable" sources had to be genuine failed fetches.

The validator also enforced the following:

- For A, B and D levels, the decisive sources had to be fetched.
- At least two sources per incident had to be attempted.
- Justifications had to be at least 150 characters, never duplicated across incidents, and never copied from the dossier.
- All GUIDE rules applied: official RSIT pairs, evidence-level support, and attribution constraints.

A second pass of 3 reviewers (`ROLES_INSTRUCTIONS.md`, `validate_roles.py`) then applied the GUIDE §5 forum-seller rule to all 142 remaining `perpetrator` links on data-leak and intrusion incidents, each decision backed by a verbatim quote.

## Adjudication

Every proposal was read and ruled on. The rulings are in `adjudication/`, and `changelog.json` records each applied, rejected or overridden change with its reason.

| | Count |
|---|---|
| Accepted | 163 |
| Rejected | 4 |
| Partially applied | 1 |
| Role decisions applied | 79 links |
| Role decisions overridden | 5 (Guacamaya, TeamHDP/Bancamiga, Cypher404x, TerroahOver/TerroahGroup) |
| RSIT availability subtypes normalised | 64 |

The four rejections:

- **Padrón.** The quote concerned his legal case, not the takeover.
- **El Pitazo 2019.** The downgrade rested only on an HTTP 429 response.
- **CICPC.** The orchestrator read the live El Estímulo page, which states it checked the outage.
- **2019 blackout.** The cyber cause is the disputed part of the record, so D stays.

Rules settled during this review are now part of GUIDE.md:

- availability subtype definitions;
- the forum-seller rule;
- preserved-words, monitor and disputed-cause rules (§8).

## Result (public scope of the 2026-10-27 base, 390 incidents)

| | First pass | After review |
|---|---|---|
| A · Confirmado | 72 | 74 |
| B · Corroborado | 44 | 43 |
| C · No verificado | 271 | 272 |
| D · Disputado | 3 | 1 |
| Sin determinar | 23 | 10 |
| Victim/authority sources | 114 | 191 |

## Final round (production base, 470 records)

The final round covered every record in the production runtime: 24 batches of 19–20 incidents, plus 3 entity batches covering 303 victims and 114 actors. It again used `gpt-6.1-sol` at high effort, with `INSTRUCTIONS_FINAL.md` / `ENTITY_INSTRUCTIONS.md`. Every output had to pass `validate_final.py` / `validate_entities.py`, with the same verbatim-quote rules as above. Each reviewer also received the settled GUIDE rules and the first-round rulings, so that it could challenge them rather than repeat them.

The orchestrator read every proposal with its quotes and ruled on each one (`adjudication/adj-final-NN.json`, `adj-entities.json`). Where the evidence was doubtful, the orchestrator reread the source pages itself. `merge_final.py` applied the rulings once, on top of the first-round decisions, and recorded every action in `changelog-final.json`.

| | Count |
|---|---|
| Accepted | 122 |
| Accepted with modification | 5 |
| Rejected | 10 (7 incidents, 3 entities) |

The main corrections:

- **Evidence levels.**
  - Levels now follow the §8 preserved-words rule strictly. BANAVIH and PDVSA fell to C because the minister's list of attacked institutions only appears in paraphrase ("según la ministra").
  - BANFANB stays A. The orchestrator retrieved the full Correo del Orinoco Nº 4.887 from the Wayback Machine (the live PDF returns 522), and it quotes Padrino López verbatim naming the bank.
  - BCV and CFG stay A on verbatim quotes, and Presidencia and the CANTV IP hijack on the minister's own broadcast words.
  - Movilnet's GSM outage became D: the minister blamed cyberattacks, while Movilnet's president blamed fibre cuts.
  - The Air Force leak became B, because TecMundo examined the documents itself.
- **Source origins.** Corrected in 68 records, mostly third-party pages that preserve the victim's or the authority's own words.
- **Attribution.**
  - 21 claim-backed links were added: Anonymous on Conviasa (the minister's own words) and on TSJ, and Cyber Hunters on CICPC, among others.
  - Bases were moved to `media_report` where the actor's own claim was never recovered (PSUV, SENCAMER, Portillo).
  - KFC/iDaddy became perpetrator, because the seller claims the breach.
- **RSIT.** Palpitar's secondary DNS-blocking row belonged to Noticia y Punto and was deleted. Movistar's DDoS reference became undetermined, because nothing about the claim can be recovered.

The rejections reapply settled rules:

- **Availability subtype.** `ddos` needs the victim, an authority or the claimant to say DDoS. A monitor's label is not enough (CNVE24 and two VenariX cases).
- **Claimed takedowns.** An actor-claimed takedown stays `dos`, not `outage` (TVES).
- **Perpetrator role.** A poster who boasts of the breach stays perpetrator (TerroahOver/CANTV). So does an actor claiming responsibility (BCV medical records).
- **Paraphrase.** Indirect speech is not preserved words (Luis Carlos Díaz).
- **Entity sectors.** These follow the described activity. Three entity proposals were rejected on this basis.

Follow-ups are in `adjudication/followups-final.md` and in `../editorial-flags.md`.

## Files

The review tooling (the page fetcher, the quote validators and the one-off merge scripts) worked on local packets and a page cache that are not committed: they hold third-party page text. The instruction files keep the reviewers' commands as they were given. The outcome of every run is recorded in the reviews, rulings and changelogs below.

- `reviews/`: the 23 v2 reviews, the 3 role reviews, the 24 final reviews (`review-final-NN.json`) and the 3 entity reviews, with their quotes.
- `adjudication/`: every ruling, plus `followups*.md`. `changelog.json` and `changelog-final.json`: each applied, rejected or modified change with its reason.
- `reviews/new-incidents-20261102.json`: classification of the 6 incidents added to production on 2026-11-02, with verified quotes. The final production-scope figures are in `../README.md`.
- Editorial follow-ups (possible duplicates, missing actor links) are listed in `../editorial-flags.md`.
