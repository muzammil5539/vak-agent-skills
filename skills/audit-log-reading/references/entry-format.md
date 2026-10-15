# Notes on tamper cases

Common ways a log is altered, and what each looks like when checking:

- **In-place edit of an old entry's content** — its `hash` no longer
  matches recomputed content; also every `previous_hash` after it is now
  wrong (chain breaks at the very next entry, not at the edited one).
- **Entry deleted** — hash chain can still look internally consistent if
  the attacker also recomputed everything after the gap; this is only
  caught by cross-checking against an external copy, a published Merkle
  root, or a monotonic sequence number that now has a surprising jump.
- **Entry appended out of order / backdated timestamp** — chain hash can
  still be valid; only a timestamp-monotonicity check catches this. Check
  whether `timestamp` is strictly increasing alongside `sequence`.
- **Whole log replaced from some point forward** — internally consistent
  by construction; only an externally-published root/signature (Merkle
  signed tree head, or a copy held elsewhere) can catch this. State this
  limitation in any evidence summary rather than implying a hash chain
  alone rules it out.
