---
name: policy-review
description: Audit an existing agent access-control policy (YAML ABAC or Cedar) for over-permissive rules, shadowed/dead rules, missing denies, and broad globs. Use when asked to review, audit, or find holes in an agent policy, check a policy file for security issues, or before deploying a policy that controls what an agent can do.
license: MIT
---

# Policy Review

A checklist audit, not an automated prover. Read the whole policy file(s)
before judging any single rule — shadowing and precedence bugs are only
visible across rules, not within one.

## Procedure

1. Read every rule once, end to end, noting `effect`, `action`, `resource`,
   and `priority`/order.
2. Run the checklist in `references/checklist.md` against the set as a
   whole.
3. For each finding: quote the rule(s) involved, state the concrete
   scenario that exploits it (not just "this is broad"), and propose the
   narrower fix.
4. Summarize: pass/fail per checklist item, plus a short list of findings
   ranked by what an attacker or a buggy agent step would reach first.

## The payments-example hole (teaching case)

A policy that permits `action: "read"` on `resource: "payments/*"` broadly,
then adds a narrow `deny` on `payments/card_numbers` specifically, looks
safe — until a new payments table (`payments/bank_accounts`) is added and
inherits the broad permit with no corresponding deny. The fix isn't "add
another deny," it's inverting the default: permit only the specific
sub-resources that are actually needed (`payments/invoices`,
`payments/receipts`), and let anything new under `payments/*` stay denied
until someone explicitly adds it. Every finding of "broad permit + narrow
deny" in a review should raise this same question: what happens when a new
resource appears under the broad permit?

## What this skill does not do

It does not run an SMT/solver property check — if the policy engine
supports one (see `policy-authoring`'s `references/cedar.md`), run that
too; this checklist catches what a careful human read catches, not
every reachable-state violation.
