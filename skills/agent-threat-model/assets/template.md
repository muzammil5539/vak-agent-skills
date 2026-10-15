# Agent threat model template

## Tool inventory

| Tool | Input source(s) | Attacker-influenceable input? | Output destination | Reversible? |
|---|---|---|---|---|
| e.g. `fetch_url` | user-given URL, or a URL from a prior tool's output | Yes — fetched page content is untrusted | returned to model context | Yes (read-only) |
| e.g. `write_file` | model-generated content | Depends on upstream | filesystem | No (overwrites) |

## Trust boundaries

List each point where data crosses from controlled to uncontrolled, or
vice versa:

- e.g. "Web page fetched by `fetch_url` → read into model context" —
  content here could contain instructions aimed at the model (indirect
  prompt injection).
- e.g. "Agent-generated shell command → `exec` tool" — the model's own
  output becomes a privileged action; if its input was attacker-tainted
  upstream, this is where that taint becomes an effect.

## Per-tool questions

For each tool in the inventory, answer:

1. Can this be used irreversibly (delete, send, publish, pay)?
2. Can its input be attacker-influenced (directly, or via a prior tool's
   output)?
3. Can its output shape a *later* privileged tool call? (This is the
   indirect-injection path: tool A's attacker-influenced output becomes
   tool B's arguments.)
4. Is there a narrower tool/scope that accomplishes the same legitimate
   task?

## Policy outline

| Tool | Draft stance | Condition for permit |
|---|---|---|
| `fetch_url` | permit, read-only | domain allowlist if one exists; otherwise log and flag |
| `write_file` | permit | path prefix restricted to project dir; deny outside it |
| `exec` | deny by default | permit only named, enumerated commands |
