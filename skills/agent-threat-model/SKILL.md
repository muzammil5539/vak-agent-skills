---
name: agent-threat-model
description: Walk an AI agent's tools, data flows, and trust boundaries to produce a threat model and a proposed default-deny policy outline. Use when asked to threat-model an agent, assess what an agent could do wrong, find attack surface in an agent's tool access, or before writing a policy for a new agent deployment.
license: MIT
---

# Agent Threat Model

Framework-agnostic: this applies to any tool-calling agent (Claude Code,
Cursor, a custom LangChain/LangGraph agent, an MCP-connected assistant),
regardless of what enforces policy underneath. Three ideas carry the whole
analysis:

- **Default deny** — assume no tool call is permitted until justified.
- **Mediation** — every tool call should pass through *something* that can
  say no, not just the model's own judgment.
- **Record-before-act** — for anything hard to undo, the intent should be
  logged before it executes, not only after (so there's evidence even if
  execution crashes or is interrupted).

## Procedure

1. **Enumerate tools.** List every tool/function the agent can call,
   including ones reachable indirectly (an MCP server, a shell that can
   invoke other binaries, a code-execution tool that can import network
   libraries).
2. **Trace data flows per tool.** For each tool: what data goes in (user
   input, file contents, prior tool output — note which of these could be
   attacker-controlled, e.g. a fetched web page or a file the agent didn't
   author), what comes out, and where the output goes next (back to the
   model? to a file? to a network call?).
3. **Mark trust boundaries.** A boundary is any point where data crosses
   from a domain the user/operator controls into one they don't (reading
   an external URL, running agent-generated code, accepting output from
   another agent). List each boundary explicitly — most incidents are a
   skipped boundary, not a broken control at a boundary everyone saw.
4. **For each tool, ask the four questions** in
   `assets/template.md`: can this be used irreversibly? can its input be
   attacker-influenced? can its output influence a later privileged
   action (the classic indirect-injection path — data from one tool
   shaping a *different* tool's arguments)? is there a cheaper tool that
   accomplishes the same legitimate task with less reach?
5. **Produce the policy outline**: for each tool, a draft `permit`/`deny`
   stance and the condition that would need to hold for a permit (see the
   `policy-authoring` skill for turning this into an actual policy file).

## Fill in the template

Use `assets/template.md` directly — don't skip straight to prose. The
template's columns are what make gaps visible; a narrative threat model
tends to hide the tool nobody thought to list.

## What this skill does not do

It doesn't write the enforcement policy itself (that's `policy-authoring`)
or audit an existing one (`policy-review`) — it produces the inputs those
need.
