# Coding instructions: how much data, and who says so

One JSON object per incident, in the order of the dossier file. Read the whole
dossier (title, description, impact, evidence reason and every source) before
coding. Use only what the dossier says: no web search, no prior knowledge.

```json
{
	"id": "incident id",
	"theft_claimed": true,
	"theft_confirmed": false,
	"theft_quote": null,
	"figures": [
		{
			"basis": "claimed",
			"amount": 58153,
			"unit": "records",
			"evidence_location": "source",
			"source_id": "source id, or null for description and impact",
			"quote": "verbatim passage that contains the figure",
			"in_total": true,
			"note": null
		}
	]
}
```

## `theft_claimed` and `theft_confirmed`

- `theft_claimed`: someone (actor, seller, monitor, outlet, victim) says that
  data was taken, published, offered or exposed in this incident. An encrypted
  network, a defacement or a hijacked account without any mention of data is
  `false`. A threat to publish data the actor says it holds is `true`.
- `theft_confirmed`: the **victim or an authority** says that data left or was
  exposed to outsiders in this incident. A confirmed attack, a precaution, "we
  are investigating" or an independent check of the data is not enough. When
  `true`, copy the sentence into `theft_quote`.

## `figures`

At most one row per `basis` and `unit`. An empty list is a valid, common answer.

**`basis`: who stands behind the amount**

| Value | Use when |
|---|---|
| `confirmed` | The victim or an authority states this amount. |
| `counted` | A third party that had the data itself counted, indexed or verified this amount. Repeating the seller's figure, or checking a sample, is not counting. |
| `claimed` | Anything else: the actor or seller says it, or a monitor or outlet repeats it. |

**`unit`: what is counted**

| Value | Use for |
|---|---|
| `records` | records, rows, lines, entries, tuples, "datos" |
| `people` | persons, citizens, customers, employees, drivers, users as individuals |
| `accounts` | user accounts, credentials, mailboxes, e-mail addresses |
| `files` | documents, PDFs, images, archives |

**`amount`**

1. The size of the whole data set, not of a sample, a first batch or a preview.
2. If sources give different sizes for the same data set, take the **largest**
   within that basis and unit, and say so in `note`.
3. "More than", "about" and "at least" X are X. For a range, take the upper end
   when `claimed` and the lower end when `counted` or `confirmed`.
4. Add parts only when one source lists them as separate parts of one data set
   (for example V- and E- ids). Never add figures of different sources.
5. Convert "58.2K", "4,15 millones" or "2M+" to an integer. If another passage
   gives the exact figure, use the exact one.

**Not a figure:** gigabytes and other sizes; prices; the victim's total number
of customers when nobody says that all of them were taken; figures of another
incident mentioned as background; numbers of sites, institutions or attacks;
views and followers.

**`in_total`**: `false` when the amount covers several countries and the
Venezuelan part is not given, or when the dossier says that the figure is
ambiguous or cannot be a count. Explain in `note`. Otherwise `true`.

**`quote`**: copied character by character from one field of the dossier (one
claim, one title, the description or the impact), as short as possible, and it
must contain the figure.
