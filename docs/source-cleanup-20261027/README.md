# Victim-site evidence review — 2026-10-27

Audited the local `runtime-kfc-20261013.tar.gz` copy of the October production PGlite runtime (SHA-256 `42f5b61d58987c225c370873878e762b079c5fade3743ce2c098a9bb91e7d43b`), matching the production runbook. The snapshot contains 463 incidents and 2,082 evidence sources, including excluded and pending records. The JSON records its absolute path and per-source details.

- **110 REMOVE**: organization sites, institutional materials and official profile or channel listings whose stored metadata describes general context rather than an incident report.
- **17 KEEP-REVIEW**: first-party articles, notices or incident reports on a linked victim's domain, retained for editorial review.
- **2 additional exact website matches require separate review**: their metadata records potentially altered content observed at the victim homepage. They are not classified for removal because the URLs may serve as direct evidence, although a connection to the incident is unconfirmed.

The snapshot's declared source foreign keys are `incident_attackers.claim_source_id`, `incident_classifications.source_id` and `incident_vectors.source_id`. None of the REMOVE candidates has such a reference. Taking all 110 proposed removals together leaves no affected incident with zero sources or zero sources marked `evidence_purpose = primary`. The JSON records before/after counts per candidate; primary means the explicit evidence-purpose field, not first display position. These checks do not resolve references embedded in free text or JSON, such as verification URLs and supported claims.

The review compared source URLs against both incident-level and entity-level website/domain fields, inspected root URLs and profile listings, and used stored titles, publishers, purposes and relevance descriptions to identify alternative domains and distinguish reports from generic pages. Social network hosts were not treated as victim-owned domains merely because the victim's website is a social profile. Decisions rely on the snapshot's recorded research rather than a fresh retrieval of every page. Alternative domains and identities cannot be exhaustively established from the registry alone; in particular, Laboratorio Vargas pages are excluded because the stored research explicitly leaves the victim's identity unresolved. An article identified as the original content allegedly altered is also excluded from removal. The JSON is a review list, not a deletion script; no production or local registry data was modified.

## Release preparation

The final reviewed list has **135 removals**: 123 from round 1, less four
restored entries, plus 16 round-2 additions (including two INTECH sources).
The five third-party items in `reviewer-decisions.json` (CONATEL, VECERT,
VenCERT, Dark Web Informer and WIKA) are retained by user decision. The decisions and exact IDs are recorded in
`reviewer-decisions.json` and `final-removal-ids.json`.

The base is the actual Oct 17 production runtime `runtime-intech-20261017`,
SHA-256 `46620781007aa14d83aa2b160c957fe402f611ed7b3f81cc46593ea8d551ef27`.
Prepare the release runtime with:

```sh
bun run docs/source-cleanup-20261027/prepare-snapshot.ts /path/to/runtime-intech-20261017.tar.gz .tmp/runtime-kfc-20261027.tar.gz
```

The SQL companion uses a single transaction and checks the reviewed IDs, source
foreign keys, translations, strongest source URLs, primary-source coverage, and
text/JSON references across base tables including chronology. URL mentions are
reported: shared URLs remain in victim identity fields, analyst notes, and other
source records. No matching source translations or chronology rows were deleted.
No affected incident loses its last source or primary source. The script reloads
the output and compares row counts and content hashes for every base table,
excluding the approved deletions from the baseline. The full before/after counts
and table hashes are in `snapshot-diff.json`; only the source table changed.
## Production release — 2026-10-27

Released with user authorization through `release-20261027.ts`, run with a
temporary, scoped Appwrite API key. The key was revoked after the release and
confirmed rejected (HTTP 401).

1. The rows from `runtime-intech-20261017` were transformed and compared with the
   live `registry_intech_20261017` archive: 9,016 rows, zero drift. The target
   lacks exactly the 135 approved source rows and changes nothing else.
2. Created private table `registry_kfc_20261027`. All 8,881 rows were imported
   and verified payload by payload.
3. Uploaded `runtime-kfc-20261027` to `database-backups`, downloaded it again and
   matched SHA-256 `00f8d776…ed33`.
4. Set `APPWRITE_SNAPSHOT_FILE_ID` and `APPWRITE_ARCHIVE_TABLE_ID`. Built
   deployment `6ae0698a551cd0ca9631` (91 s), then activated it.
5. Live checks: `/api/incidents` reports 390 incidents and 1,662 public sources.
   Spot-checked incident pages render without the removed URLs, and the
   Contraloría homepage source is still present. `registry_intech_20261017`,
   `incident_submissions` and `record_correction_reports` are unchanged.

Rollback: reactivate deployment `6ad38c780902accaf59c`. Its Oct 17 snapshot is
embedded. If rebuilding, restore the two Site variables to
`runtime-intech-20261017` and `registry_intech_20261017`.
