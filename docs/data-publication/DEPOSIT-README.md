# RegistroCiberVE: registro de incidentes de ciberseguridad en Venezuela

Public registry of cybersecurity incidents related to Venezuela, with cited
sources and an evidence level for each incident. Texts are in Spanish.
Website and methodology: https://registrociberve.com/acerca

## Files

| File | Content |
|---|---|
| `registrociberve-dataset.json` | Full dataset: incidents with sources, victims, actors, assets, techniques and campaigns |
| `registrociberve-incidents.csv` | One row per incident (UTF-8, RFC 4180); multi-value columns are JSON arrays |
| `registrociberve.stix.json` | STIX 2.1 bundle |
| `CLASSIFICATION-GUIDE.md` | Codebook: definition of every category and evidence level |
| `LICENSE.txt` | CC BY 4.0 legal text |
| `SHA256SUMS.txt` | Checksums |

`data_modified_at` in the JSON file gives the date of the data. When opening
the CSV in a spreadsheet, import every column as text: some ids start with `-`.

## Limits

- The registry only uses public sources and is not a complete list of incidents.
- Evidence level C means that only the actor's claim, or reports repeating it,
  are available. It does not mean that the incident happened.
- Types, evidence levels, source origins, attribution, assets, techniques,
  campaigns, secondary effects and amounts of data were assigned or reviewed,
  and adjudicated, by artificial intelligence models. The quotes behind assets,
  techniques, secondary effects and amounts are checked automatically.
  Agreement between human coders has not been measured.
- Most incidents have no ATT&CK technique because the sources do not describe
  the method. That does not mean none was used.

## Licence

Registry data: CC BY 4.0. Credit RegistroCiberVE, link the licence and say if
you made changes. Quoted passages and linked documents belong to their owners
and are not covered.

MITRE ATT&CK content keeps its own terms: The MITRE Corporation (MITRE) hereby
grants you a non-exclusive, royalty-free license to use ATT&CK® for research,
development, and commercial purposes. Any copy you make for such purposes is
authorized provided that you reproduce MITRE's copyright designation and this
license in any such copy. "© 2026 The MITRE Corporation. This work is reproduced
and distributed with the permission of The MITRE Corporation."
