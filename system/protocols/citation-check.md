# Protocol: Citation Check

Read this file at the start of every task cycle before acting.

## Who Uses This Protocol

research-lead (PI), literature-specialist.

## Steps for Every Bib Entry

For each entry in `references.bib` before filing a deliverable:

1. Open the URL or DOI in the entry
2. Confirm: title matches exactly (ignore punctuation differences)
3. Confirm: author list matches (order and names)
4. Confirm: year matches

## On Mismatch

Mark the entry `CITATION-HALLUCINATED` in a comment, remove it from the bib, and log:

```
[TIMESTAMP] [agent-name] [ANOMALY] CITATION-HALLUCINATED: [author year] — [brief description of mismatch]
```

## On Inaccessible URL/DOI

Mark the entry `CITATION-UNVERIFIED`, flag it to PI, and log:

```
[TIMESTAMP] [agent-name] [ANOMALY] CITATION-UNVERIFIED: [author year] — URL/DOI inaccessible
```

Do not include unverified or hallucinated citations in the final deliverable.
