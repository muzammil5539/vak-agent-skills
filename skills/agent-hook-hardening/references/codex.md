# Codex hooks: fail-closed checklist

- If a hook's output doesn't match the expected schema, the tool call
  runs anyway rather than being blocked — schema mismatches are
  fail-open, not fail-closed.
- Validate your hook's own output against the documented schema before
  shipping it (a unit test that feeds the hook binary's actual output
  through a schema check catches drift early).
- Check Codex's current docs for the exact schema and failure-handling
  behavior before relying on this note — verify, don't assume this is
  still accurate.
