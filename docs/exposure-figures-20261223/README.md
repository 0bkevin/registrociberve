# How much data was exposed, and who says so (2026-12-23)

The registry could not answer "how much data has been leaked?". The field for
it, `exposed_record_count`, was empty in every incident, and the flag for a
claimed theft was true in only 146 incidents although 171 are data leaks. This
package records each amount with who gives it and corrects the flags.

It applies to the runtime that production served on 2026-12-23
(`runtime-intt-confirmation-20261223`, SHA-256 `eca6e34a…`, 536 public
incidents). **It has not been published to Appwrite.**

## Results

| Basis | Incidents | Records | Counting possible repeats once |
|---|---|---|---|
| Claimed | 107 | 597,696,192 | 331,039,111 |
| Counted by a third party | 4 | 26,591,696 | 26,591,696 |
| Confirmed by the victim or an authority | 1 | 30,000 | 30,000 |

- The median claim is 280,000 records. The ten largest are 65 % of the total.
- Ten claims about the national identity registers add up to 243 million, some
  eight times the population of Venezuela (about 28.6 million in 2026, UN
  estimate). That is why the full sum cannot be read as people.
- The only confirmed amount is Yummy's: names and photos of about 30,000 drivers.
- Seven figures stay out of every total, and thirteen count files.

| Flag | Before | After |
|---|---|---|
| Theft claimed | 146 | 231 |
| Exposure confirmed | 1 | 5 |

Confirmed exposures: Cashea, Yummy, Krece, Kontigo and Fibex. In Fibex the
company confirmed that a read-only account let an outsider see customer data,
not that they were extracted.

## Method

1. **Candidates.** 254 of the 536 public incidents: every data leak and
   ransomware case, and any other whose text mentions data. A text search over
   the other 282 found only statements that no data were involved.
2. **Two AI passes.** The second coded every dossier without seeing the first,
   under `coding/INSTRUCTIONS.md`. `coding/validate.ts` checks that each quote is
   verbatim. The first pass recorded one amount per incident.
3. **Agreement.** Of 114 incidents where either pass had an amount other than
   files, both gave the same one in 83 (73 %). The second pass was right in most
   of the other 31: the first had missed cases or taken another claim's figure.
4. **Adjudication.** `adjudication.json` keeps each decision with its reason, the
   overlap groups and the theft flags that do not follow the coding. An AI made
   it; no person has coded or reviewed these figures, and the agreement above is
   not a measure of reliability between human coders.

Why it is built this way:

- Privacy Rights Clearinghouse counts, for each event, the largest amount
  reported, warns that its figures are exposures and not unique people, and
  gives its 2026 total with and without one claim that nobody has verified
  ([report](https://privacyrights.org/sites/default/files/pdfs/2026-Midyear-Data-Breach-Report.pdf)).
- VERIS separates confirmed from potential disclosure and warns against double
  counting ([attributes](https://verisframework.org/attributes.html)).
- Edwards, Hofmeyr and Forrest use the median because breach sizes have a heavy
  tail ([WEIS 2015](https://www.cs.unm.edu/~forrest/publications/weis-data-breaches-15.pdf)).

## Limits

- An overlap group says that claims describe the same database or population. It
  does not prove that the data are the same, and claims outside any group may
  still overlap. The second total is a more careful sum, not a floor.
- 124 of the 231 claims of theft give no usable amount, so every total misses
  data that nobody quantified.
- Records of different incidents are not alike: a row may be a person, a
  purchase or a network connection.

## Files and commands

| File | Content |
|---|---|
| `coding/coded-first.json`, `coding/coded-second.json` | The two passes |
| `adjudication.json` | Decisions, overlap groups and flags, with reasons |
| `figures.json` | Final data, written by `build.ts` |
| `prepare-snapshot.ts` | Applies migration 0016 and the data to the runtime, and proves that nothing else changes |

```sh
bun docs/exposure-figures-20261223/build.ts INPUT.tar.gz
bun docs/exposure-figures-20261223/prepare-snapshot.ts INPUT.tar.gz OUTPUT.tar.gz
```

If production serves a newer runtime, `prepare-snapshot.ts` stops: update its
input hash, run `build.ts` against the new runtime, code the new incidents and
write the manifest again with `WRITE_MANIFEST=1`.
