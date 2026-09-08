# Individual incident admission review template

Use one completed packet per candidate incident. Discovery lists are not completed
reviews. A source may establish that a claim was published without establishing
that the alleged compromise happened. Never download exposed personal data to
prove a breach.

## Assignment and disposition

- Candidate key and proposed stable incident ID:
- Dedicated incident owner (Luna/xhigh), assignment/review dates:
- Verdict: propose included / propose pending verification / duplicate /
  excluded (outside scope) / reject for another documented reason.
- Root review: pending / accepted / rejected, date and reason:
- Database action: none unless explicitly recorded otherwise.

## Event and scope

- Proposed Spanish title and description, with attribution/uncertainty preserved:
- Affected organization/entity, aliases, country and Venezuelan connection:
- Incident date/range, first disclosure date and source publication dates:
- Incident type; attack vector and impact only where supported:
- Attribution, evidence confidence and unresolved questions:
- Why this is a specific cyber incident within the requested date window:
- Specific malicious third-party activity or attempt against a system, service,
  account or data, and the source supporting it (actor identity may be unknown):
- Scope gate: policy enforcement, copyright complaints, moderation, suspensions
  and takedowns alone do not qualify, even when abusive reporting is alleged.
  Identify any separately supported attack; do not infer it from lost access.
- If policy/moderation-only: disposition `excluded`, reason `outside_scope`,
  preserve this packet and do not propose a new main-registry entry. Reserve
  `pending_verification` for insufficiently supported in-scope attack claims.

## Duplicate check

Record searches against all 360 existing records, not only the public included
list. Compare entity aliases/domains, event chronology, actor, affected service,
claimed data and reused sources. Identify nearest existing IDs and explain
whether the candidate is a separate event or an update to an existing one.

## Individual source reviews

Repeat the following for **each** proposed source; use distinct source keys.

- Source key and exact canonical URL:
- Publisher/account identity and primary/secondary quality:
- Publication date, event date if different, and access date:
- Accessibility and inspection method (opened text / actual browser / archive):
- Actual content and exactly which claim it supports:
- Limitations, contradictions and what it does not prove:
- Archive or independent corroboration (exact URLs, or none):
- X/browser result: exact visible post text/account/date/media, or unavailable;
  not applicable for other sites. Search snippets/HTTP status are not inspection.
- Source verdict: supports / partial support / contradicts / unavailable /
  irrelevant. A blocked source cannot be marked verified.

## Proposed admission data

Map supported facts to the existing schema: incident title/description, entity
association, classifications, dates/chronology, impact, verification and evidence
sources. Leave unsupported quantities/vectors/attribution unknown. Explain the
proposed registry status and decision reason separately from evidence confidence.
Do not assign incident severity merely from an attacker claim or tracker label.

## Root reconciliation

Root checks the key original source(s), evidence coverage, dates, Venezuelan
scope, duplicate comparison and consistency of proposed database fields. Record
the inspected URLs/artifacts and any rejected or revised worker conclusions.
This is editorial reconciliation, not another full discovery/research pass.
