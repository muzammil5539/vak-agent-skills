# Cursor hooks: fail-closed checklist

- Hooks default open on error. Set `"failClosed": true` in the hook
  configuration explicitly for any hook whose job is to block an unsafe
  action.
- Confirm the setting's current field name against Cursor's own docs
  before relying on this note — hook schemas change between releases.
- Same bypass class as other hosts applies: a hook matched to one tool
  name doesn't cover a different tool that can produce the same effect.
  Check Cursor's tool-matching syntax for a "match everything" option and
  prefer it for security-relevant hooks.
