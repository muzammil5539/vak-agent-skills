# VAK audit log format

Checked against VAK 0.4.0 (`src/kernel/types.rs`, `src/kernel/audit_log.rs`,
`src/audit/transparency.rs`). Re-check against the source for other versions.

## Entries

One JSON object per line. Every tool call writes a **decision entry**; a call
that was allowed and ran writes an **outcome entry** after it.

| Field | Meaning |
|---|---|
| `audit_id` | UUID of the entry |
| `timestamp` | RFC 3339 time the entry was made |
| `agent_id`, `session_id` | who made the call |
| `action` | the tool name |
| `decision` | `{"decision": "allow", "reason", "constraints"}` or `{"decision": "deny", "reason", "violated_policies"}` |
| `guards`, `label` | present only when guards ran or labels are on |
| `outcome` | outcome entries only: `decision_leaf` (index of its decision entry), `success`, `result_sha256`, `execution_time_ms` |
| `previous_hash` | the previous entry's `hash`; absent on entry 0 |
| `hash` | SHA-256 over the length-prefixed fields above, hex |

A denied call has a decision entry and no outcome entry. An outcome entry
whose `decision_leaf` doesn't point at an `allow` decision for the same call
is a finding.

## Merkle tree

- Leaf `i` is entry `i` (0-based, file order).
- Leaf hash: `SHA-256(0x00 || hash)`, where `hash` is the entry's hex string
  as ASCII bytes.
- Node hash: `SHA-256(0x01 || left || right)`, split as RFC 9162 section 2.1.
- A signed tree head is Ed25519 over
  `"vak-tree-head-v1\n" || size (u64 big-endian) || timestamp_ms (u64 big-endian) || root (32 bytes)`.

## Receipts

`vak run` and `Kernel::execute` return a receipt with the call's result:

```json
{"decision_leaf": 0, "outcome_leaf": 1,
 "tree_head": {"head": {"root": "<hex>", "size": 2},
               "public_key": "<hex>", "signature": "<hex>", "timestamp_ms": 1797011812715}}
```

It says: the decision at `decision_leaf` and the outcome at `outcome_leaf`
are in the log of `size` entries whose root the key signed. Check that the
public key is the one you expect from outside the receipt; the receipt
carries a copy only for convenience.

## Check without the CLI

Needs Python 3 and the `cryptography` package for the signature.

```python
import hashlib, json, struct, sys
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

def h(b): return hashlib.sha256(b).digest()

def root(leaves):                       # RFC 9162 Merkle tree hash
    n = len(leaves)
    if n == 0: return h(b"")
    if n == 1: return h(b"\x00" + leaves[0])
    k = 1
    while k * 2 < n: k *= 2
    return h(b"\x01" + root(leaves[:k]) + root(leaves[k:]))

log, receipt_file, expected_key = sys.argv[1], sys.argv[2], sys.argv[3]
entries = [json.loads(line) for line in open(log)]
receipt = json.load(open(receipt_file))
receipt = receipt.get("response", receipt).get("receipt", receipt)
head = receipt["tree_head"]
size = head["head"]["size"]

for i, e in enumerate(entries[1:size], 1):           # the chain
    assert e.get("previous_hash") == entries[i - 1]["hash"], f"chain breaks at entry {i}"
assert root([e["hash"].encode() for e in entries[:size]]).hex() == head["head"]["root"], "root differs"
assert head["public_key"] == expected_key, "receipt signed by another key"
message = (b"vak-tree-head-v1\n" + struct.pack(">QQ", size, head["timestamp_ms"])
           + bytes.fromhex(head["head"]["root"]))
Ed25519PublicKey.from_public_bytes(bytes.fromhex(expected_key)).verify(
    bytes.fromhex(head["signature"]), message)       # raises if forged
d, o = entries[receipt["decision_leaf"]], entries[receipt["outcome_leaf"]]
assert d["decision"]["decision"] == "allow" and o["outcome"]["decision_leaf"] == receipt["decision_leaf"]
print(f"ok: {size} entries, decision {receipt['decision_leaf']} -> outcome {receipt['outcome_leaf']}")
```

Run it as `python3 check.py audit.jsonl receipt.json <public-key-hex>`. It
accepts a bare receipt, a `ToolResponse`, or `vak run` output.

What it doesn't do: recompute each entry's `hash` from its fields (that
depends on Rust's exact serialization). So an entry whose fields were edited
but whose `hash` was left alone passes this script; `vak audit verify`
catches it. An entry rewritten together with its `hash` is caught here by the
signed root, but only inside the signed size: entries after it are covered by
no signature yet.
