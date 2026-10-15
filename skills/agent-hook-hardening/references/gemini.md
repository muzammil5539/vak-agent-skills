# Gemini CLI hooks: fail-closed checklist

- Malformed hook output defaults to **allow** — if your hook crashes or
  prints something the host can't parse as a valid decision, the tool
  call proceeds.
- Make the hook's own output format validation a first step inside the
  hook itself (fail fast, exit with the documented "deny" signal) rather
  than relying on the host to reject malformed output safely.
- Test this directly: deliberately break the hook's output and confirm
  the tool call is refused, not allowed.
