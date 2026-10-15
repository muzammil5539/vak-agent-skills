---
name: audit-log-reading
description: Explain a hash-chained JSONL audit log's entry format, manually verify the hash chain for tampering, and produce an evidence summary. Use when asked to read, verify, or summarize an audit log, check whether an audit log has been tampered with, or explain audit log entries to a non-technical reader.
license: MIT
---

# Audit Log Reading

Covers audit logs shaped as JSONL (one JSON object per line) where each
entry commits to the previous one via a hash chain — the same shape VAK's
audit log uses, but the technique applies to any log built this way.

**No CLI tool is assumed here.** This is a manual procedure for when you
have the raw JSONL and want to check it by hand (or script a check
yourself) — not a wrapper around a verifier binary, because none ships yet
for VAK specifically.

## Entry shape

Each line is a JSON object with fields along these lines (exact names vary
by system — read a few real lines first to confirm field names before
writing anything):

- `sequence` / `index` — monotonic entry number.
- `timestamp` — when the entry was recorded.
- `actor` / `principal` — who/what performed the action.
- `action`, `resource` — what was done, to what.
- `decision` — the policy outcome (`permit`/`deny`) if this log doubles as
  a decision record.
- `previous_hash` — hash of the previous entry (or of the previous entry's
  own `previous_hash` plus its content — check which).
- `hash` / `entry_hash` — this entry's own hash, computed over its content
  plus `previous_hash`.

## Manual chain verification

1. Take entry 0 (or whatever the log's defined genesis value is — some
   chains start from a fixed constant, not a real entry; find out which
   before flagging entry 0 as broken).
2. For each subsequent entry `i`: recompute the hash of entry `i-1`'s
   content (using the system's actual hash function — read its docs or
   source for which fields are included and in what order; guessing this
   produces false positives) and confirm it equals entry `i`'s
   `previous_hash`.
3. The first mismatch is where the chain breaks — report that entry's
   index and content, not just "chain broken," since the break point is
   the evidence.
4. If entries were deleted entirely (not altered) rather than tampered in
   place, a hash chain alone may not reveal a gap unless sequence numbers
   are also checked — check `sequence`/`index` for gaps as a separate
   step, don't rely on the hash chain to catch deletion.
5. A **Merkle-proofed** log (one with periodic signed tree heads) can
   additionally prove inclusion of a specific entry against a published
   root — that's a stronger guarantee than the hash chain alone, but
   requires the published root/signature to check against; without it,
   you're only checking internal consistency, not whether the whole log
   was swapped out.

## Evidence summary template

```
Audit log evidence summary
Log: <path/identifier>
Entries examined: <range>
Chain check: <pass | broken at entry N — paste entry N and N-1>
Sequence check: <no gaps | gap between N and N+k>
Merkle root check: <not available | checked against <published root>>
Caveat: this is a manual/internal-consistency check, not a
compliance certification.
```

## What this skill does not do

It does not claim compliance certification (e.g. against a specific
regulation's log-format requirements) — that requires legal review this
skill isn't a substitute for. It also doesn't prove the log wasn't
replaced wholesale unless you have an external, independently-published
root/signature to check against.
