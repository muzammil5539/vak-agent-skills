// Minimal default-deny Cedar policy set for a coding agent.
// Cedar has no default-permit mode: anything unmatched is already denied.
// forbid always overrides permit, regardless of rule order.

forbid (
    principal,
    action == Action::"read",
    resource
) when {
    resource.path like "*.env*"
};

forbid (
    principal,
    action == Action::"exec",
    resource
) when {
    resource.command like "git push --force*"
};

permit (
    principal == Agent::"code-assistant",
    action == Action::"read",
    resource
) when {
    resource.path like "repo/*" &&
    resource.size_bytes < 10485760
};

permit (
    principal == Agent::"code-assistant",
    action == Action::"exec",
    resource
) when {
    resource.command like "npm test*"
};
