# Writing a policy VAK loads

Checked against VAK 0.4.0. VAK reads policies from the files listed in
`policy.policy_paths` in its config (YAML or JSON). Two formats:

- `format: yaml` (the default): the rule list below.
- `format: cedar`: real Cedar files, validated against VAK's schema
  (`policies/cedar/vak.cedarschema` in the VAK repo). Needs a build with the
  `cedar` feature.

## The YAML rule list

```yaml
version: "1.0"
rules:
  - id: forbid-restricted          # appears in the audit log as the policy_id
    effect: forbid                 # permit | forbid
    principal: "*"
    action: "*"
    resource: "*"
    conditions:
      - "resource.restricted == true"
    description: "Tools in security.blocked_tools never run"

  - id: permit-calculator
    effect: permit
    principal: "Agent::*"
    action: 'Action::"Tool::execute"'
    resource: 'Tool::"calculator"'
```

What VAK does with it:

- **Default deny.** A tool call no permit matches is refused ("No matching
  permit rule").
- **Forbid wins.** Any matching forbid beats every permit, whatever the order.
- **A file that fails to load denies everything.** So does a forbid whose
  condition can't be evaluated. A permit whose condition can't be evaluated
  doesn't grant.
- **Patterns** are exact, `*`, `prefix*` or `*suffix`. Nothing else: `a*b`
  and `**` are matched literally.

A tool call is checked as:

| Part | Value |
|---|---|
| principal | `Agent::"<agent id>"`, attributes `id`, `internal` and any set on the agent's record |
| action | `Action::"Tool::execute"` |
| resource | `Tool::"<tool name>"`, attributes `restricted` (in `security.blocked_tools`), `internal` (a built-in tool), `owner`, and `external` when labels are on |

Conditions are `<operand> <op> <operand>`, ANDed, with `== != < <= > >=`.
Operands: `principal.<attr>`, `resource.<attr>`, `context.<field>`, bare
`principal` or `resource` (their ids), or a literal (`true`, a number, a
quoted string). An unknown attribute is an error, not `false`, so a typo
can't widen access.

## The settings around the rules

These sit next to the rules in the same config file and run whatever the
rules say:

```yaml
policy:
  policy_paths: ["./rules.yaml"]
  constitution: true          # built-in safety rules run first; deny only
  # The next two need the `reasoner` feature. The `vak` command has it; a
  # library build without it rejects them as a config error.
  datalog: true               # built-in Datalog rules; deny only
  prompt_injection:           # heuristic detector
    risk_threshold: 0.5       # escalate (refused) at or over
    block_threshold: 0.8      # deny at or over
  min_assurance:
    "deploy_*": enforced      # these tools run only if an enforced guard passed them
security:
  allowed_tools: ["calculator", "data_processor"]   # outer allowlist
  blocked_tools: ["shell"]                          # always refused
```

The guards only ever deny or abstain; none of them grants a call the rules
refused. `blocked_tools` is checked before the rules.

## Test it before you ship it

With the `vak` command:

```bash
vak check -c vak.yaml calculator '{"operation":"add","operands":[1,2]}'   # exit 0: allowed
vak check -c vak.yaml shell '{"command":"ls"}'                            # exit 3: refused, with the rule id
```

`vak check` asks the rules and the tool lists only: it doesn't run the tool,
write the log, or run the guards. To test guard settings, use `vak run` on a
harmless tool such as `calculator`; a guard refusal exits 3 with a
`guard.<name>` policy id and is recorded in the audit log. Write one `vak check` line per rule, including one call each
rule should refuse, and keep them as a script next to the policy.
