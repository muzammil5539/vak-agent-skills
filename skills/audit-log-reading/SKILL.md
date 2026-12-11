---
name: audit-log-reading
description: Read and verify a tamper-evident agent audit log (a hash-chained JSONL file, a Merkle-tree log with signed tree heads, or VAK's audit log and receipts), find where tampering happened, and write an evidence summary. Use when asked to read, verify, or summarize an audit log or a VAK receipt, check whether an audit log has been tampered with, or explain audit log entries to a non-technical reader.
license: MIT
---

# Audit Log Reading

Two designs are common, and many logs use both:

- **Hash chain.** Each entry stores the hash of the entry before it. Editing
  an entry breaks the chain from that point on. On its own it can't show
  that the whole log was swapped for another internally consistent one.
- **Merkle tree with signed tree heads** (RFC 9162, as in Certificate
  Transparency). Every entry is a leaf; the log signs `(size, root)`. Anyone
  holding a signed head can check that an entry is in the log, and that a
  later log still contains everything the earlier head covered.

Read a few real lines before you write anything: field names vary by system.

## VAK logs

VAK's log (`audit.log_path`, JSONL; or SQLite for `.db` files) uses both.
`references/vak-format.md` has the exact entry fields, hash and leaf
definitions, and a stand-alone Python check.

If the `vak` command is available, use it first. It verifies every hash, the
chain and the tree in one pass:

```bash
vak audit verify --log audit.jsonl                # exit 0 ok, 5 tampered
vak audit head --log audit.jsonl --key audit.key  # sign the current head
vak receipt verify receipt.json --log audit.jsonl --public-key <hex>
```

`receipt verify` is the check an outside party can run: it needs only the
log, the receipt and the public key, not the signing key.

Without the CLI, `references/vak-format.md` shows how to recompute the Merkle
root and check the tree head signature in Python. That proves the entry
hashes are the ones the key signed. It doesn't re-derive each entry's hash
from its fields; only VAK's own verifier does that.

## Any hash-chained log, by hand

1. Find the genesis rule: some chains start from a fixed constant, some
   leave `previous_hash` empty on entry 0. Check before calling entry 0
   broken.
2. For each entry `i`, check that `previous_hash` equals entry `i-1`'s
   `hash`. Recompute `hash` only if you know exactly which fields go in and
   how they're encoded (read the system's source); guessing gives false
   alarms.
3. Report the first entry that fails, with it and the entry before it pasted
   in. The break point is the evidence.
4. Check sequence numbers or ids for gaps, and timestamps for going
   backwards, as separate steps: a chain recomputed after a deletion looks
   intact. `references/entry-format.md` lists the tamper patterns.
5. A whole-log replacement is only caught against something held outside
   the log: a signed tree head, a receipt, or a copy kept elsewhere. Say so
   in the summary when you had none.

## Evidence summary template

```
Audit log evidence summary
Log: <path/identifier>
Entries examined: <range>
Chain check: <pass | broken at entry N; entries N-1 and N pasted below>
Sequence and time check: <no gaps | gap between N and N+k>
Merkle root / signed head: <not available | matches head of size S signed by <key>>
Receipts checked: <none | list, each pass/fail>
Caveat: an internal-consistency and signature check, not a
compliance certification.
```

## What this skill does not do

It doesn't certify compliance with any regulation's logging rules; that
needs legal review. It can't prove a log wasn't replaced wholesale without a
signed head, receipt or copy kept outside the log.
