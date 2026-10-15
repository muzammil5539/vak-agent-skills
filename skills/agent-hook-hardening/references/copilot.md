# Copilot CLI / coding agent hooks: fail-closed checklist

- Copilot's agent hook surface and failure-handling defaults are less
  documented publicly than Claude Code/Cursor/Gemini — treat any specific
  claim here as unverified until checked against current GitHub docs.
- The same general principles apply regardless of host specifics: find
  the explicit fail-closed setting (if one exists), set it, and test the
  fail path directly rather than trusting the config key's presence.
- If no fail-closed option is documented for a given hook event, treat
  that hook as fail-open by default and say so explicitly in any review —
  don't imply enforcement that isn't actually configurable.
