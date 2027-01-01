# Review rules

`CLAUDE.md` has the repo rules. These are the faults to look for first.

## Boundary with Core

- Flag a single-cluster capability added here. It belongs in
  [Core](https://github.com/windsorcli/core).
- Flag a redeclared Core facet or schema key, any `$defs`, and a Manager
  component with the name of a Core component.
- Flag a `dependsOn` on a driver-specific Core component. Use the canonical
  names, such as `gateway-resources` and `pki-resources`.

## Volumes and storage classes

- Data loss is Important: a changed volume claim, reclaim policy, or backup,
  or a rename or move that makes Flux prune or recreate stored data.
- Flag a StatefulSet volume claim change that Kubernetes rejects on upgrade.
- An empty `storageClassName` turns off dynamic provisioning. An unset storage
  class MUST leave the field out.
- A new volume MUST follow the storage class default of the schema: `replicated`
  on `topology: ha` with a replicated class, else the cluster default.

## Workloads

- Containers and Jobs MUST NOT set `resources.limits.cpu`.
- A change of a HelmRelease or Kustomization timeout or interval MUST follow
  `kustomize/GUIDELINES.md`.

## Tests

- A test of cluster behavior MUST be a Chainsaw test in `tests/e2e/`, not a
  shell script.
- Flag changed facet behavior with no `.test.yaml` case, and changed Terraform
  behavior with no `.tftest.hcl` case.

## Skip

- The workflow that `claude-code-review.yaml` calls sets the job conditions,
  permissions, concurrency, and credential scan. Do not report one as missing
  from the caller.
- The tables that `task docs:terraform` and `task docs:kustomize` generate in
  the README files. CI checks them for drift.
