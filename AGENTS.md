# Repository agent instructions

Follow the dendritic flake-parts conventions in `README.md` and `CLAUDE.md`.
Every `.nix` file below `modules/` is auto-imported as a flake-parts module;
ordinary guest NixOS modules must live outside that tree or be wrapped correctly.
Preserve unrelated changes and never edit generated hardware configurations.
The public flake now exports reusable modules only. Personal host composition,
hardware/accounts/identities and deployment-specific settings live in a separate
private flake using the same dendritic discovery; see `docs/module-layout.md`.
Do not restore public fallback host copies or build private host outputs here.

## Repository-wide privacy

Follow `docs/privacy.md`. Keep live inventory, identities, private endpoints,
unsanitized validation/incident evidence and scanner reports outside the checkout.
Never print matched credential values during review. Preserve required account,
access and generated hardware settings: moving them to private configuration needs
a separately reviewed migration, not placeholder substitutions in working modules.
Documentation cleanup does not remove Git history. No history rewrite, publication,
remote upload or credential validity testing without explicit approval.

## Scope and security

This flake does not deploy an autonomous agent runtime. Keep separate hosting
projects independent of personal-machine configuration; do not add agent services
as a side effect of maintenance. Treat untrusted workloads separately from trusted
host administration, with no inherited personal credentials or host permissions.
Secrets must never enter Git, Nix values/store paths, logs or command arguments.
Evaluation/build success is not proof of runtime security or daemon availability.

## Approval boundary

Read-only inspection and reviewable preparation are allowed. Obtain explicit
approval before privileged inspection, live firewall/network changes, a system
switch, installing/starting services or VMs, provisioning credentials, exposing
listeners, intrusive tests, destructive recovery, or changing unrelated services.
Do not weaken or migrate the desktop firewall/Tailscale setup incidentally.
