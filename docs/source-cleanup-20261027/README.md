# Victim-site evidence review — 2026-10-27

Audited the local `runtime-kfc-20261013.tar.gz` copy of the October production PGlite runtime (SHA-256 `42f5b61d58987c225c370873878e762b079c5fade3743ce2c098a9bb91e7d43b`), matching the production runbook. The snapshot contains 463 incidents and 2,082 evidence sources, including excluded and pending records. The JSON records its absolute path and per-source details.

- **110 REMOVE**: organization sites, institutional materials and official profile or channel listings whose stored metadata describes general context rather than an incident report.
- **17 KEEP-REVIEW**: first-party articles, notices or incident reports on a linked victim's domain, retained for editorial review.
- **2 additional exact website matches require separate review**: their metadata records potentially altered content observed at the victim homepage. They are not classified for removal because the URLs may serve as direct evidence, although a connection to the incident is unconfirmed.

The snapshot's declared source foreign keys are `incident_attackers.claim_source_id`, `incident_classifications.source_id` and `incident_vectors.source_id`. None of the REMOVE candidates has such a reference. Taking all 110 proposed removals together leaves no affected incident with zero sources or zero sources marked `evidence_purpose = primary`. The JSON records before/after counts per candidate; primary means the explicit evidence-purpose field, not first display position. These checks do not resolve references embedded in free text or JSON, such as verification URLs and supported claims.

The review compared source URLs against both incident-level and entity-level website/domain fields, inspected root URLs and profile listings, and used stored titles, publishers, purposes and relevance descriptions to identify alternative domains and distinguish reports from generic pages. Social network hosts were not treated as victim-owned domains merely because the victim's website is a social profile. Decisions rely on the snapshot's recorded research rather than a fresh retrieval of every page. Alternative domains and identities cannot be exhaustively established from the registry alone; in particular, Laboratorio Vargas pages are excluded because the stored research explicitly leaves the victim's identity unresolved. An article identified as the original content allegedly altered is also excluded from removal. The JSON is a review list, not a deletion script; no production or local registry data was modified.

## Pending release preparation

The approved union contains 123 distinct existing sources. The local preparation
script checks the baseline hash, IDs, foreign keys, strongest source URLs, and
remaining primary sources in one transaction; it removes matching source
translations before the sources and verifies the complete count manifest:

```sh
bun run docs/source-cleanup-20261027/prepare-snapshot.ts /path/to/runtime-kfc-20261013.tar.gz .tmp/runtime-kfc-20261027.tar.gz
```

No source translations, chronology rows, foreign key references, or strongest
source URLs required removal in this baseline. A whole-table text/JSON scan
also found URLs used as victim website metadata and historical analyst notes;
these are retained as identity and provenance, not evidence-source rows.
Source display order can have gaps. The SQL companion applies the same deletion
to a matching PostgreSQL restore for the canonical archive export. Verify that
restore against the original runtime before applying it, and verify all tables
and views against the new runtime with `scripts/check-registry-snapshot.ts`
before importing a new archive table. Neither script contacts production.

The local SSR spot checks covered `bolipuertos-saime-28-30m-2026-08`,
`hogares-patria-claim-2026-05-12`, and
`corpoelec-cpnb-blackhex-metadata-2026-09-24`. All retained evidence URLs
rendered. The removed URLs no longer render as evidence; the Hogares and
Corpoelec homepage URLs still appear as victim website links, as those distinct
identity fields were retained.
