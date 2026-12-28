# Web4

**Web4 is the protocol and interoperability layer for identity, trust, memory, resource accounting, and agent-to-agent coordination.** This repository is the home for its specifications, reference material, and conformance work.

The architecture separates protocol rules from the systems that execute them:

```text
Applications, agents, browsers, wallets
                 |
                 v
       Web4 integration contracts
                 |
                 v
      Web4 protocol and standards
                 |
                 v
   Independent runtimes and services
   (for example, Hardbound integrations)
```

A project is not considered implemented or integrated merely because it appears in a diagram or document. See the architecture and audit documents for the current repository boundary and observed state.

## Start here

- [Web4 standard](Docs/Web4-standard.mdx) — the main protocol narrative.
- [Repository architecture](Docs/ARCHITECTURE.md) — repository responsibilities, system boundaries, and integration expectations.
- [Initial repository audit](Docs/REPOSITORY_AUDIT.md) — static findings, risks, and work still requiring verification.
- [Workspace topology baseline](Docs/WORKSPACE_TOPOLOGY.md) — user-supplied Windows workspace map and handling rules.
- [Workspace topology JSON](inventory/workspace-topology.json) — machine-readable directory snapshot.

## Repository map

| Path | Purpose |
| --- | --- |
| `Docs/` | Protocol narrative, architecture, and audit documentation |
| `plugins/web4-governance/` | Governance-related reference material |
| `browser/` | Browser integration artifacts |
| `Hardbound/` | Hardbound integration placeholder/reference path |
| `lmlmodel/` | Model-related placeholder/reference path |
| `.github/workflows/` | GitHub Actions workflows |
| `web4-workspace-audit.ps1` | Read-only local workspace inventory tool |

Some paths currently contain sketches or placeholders rather than complete implementations. Check the audit before relying on them.

## Implementation status

This repository is evolving. Treat claims according to the evidence available:

- **Specified** — described by a specification or design document.
- **Implemented** — inspectable source code exists.
- **Tested** — automated tests exercise the behavior.
- **Conformant** — an implementation passes the relevant conformance suite.
- **Published** — a versioned artifact is available from a package registry.
- **Deployed** — running in a named environment with operational evidence.

Do not infer tested, conformant, published, or deployed status from a specification alone.

## Development and verification

There is not yet a verified, repository-wide build command or conformance test suite. Do not assume that the root `cargo.toml`, `pkgbuild.zig`, or `Bash.sh` provides a working build or setup path; their current limitations are documented in the [initial audit](Docs/REPOSITORY_AUDIT.md).

Before adding implementation claims, include the relevant source, reproducible build or test instructions, and evidence from CI or a local test run.

## Contribution and safety

1. Work on a dedicated feature or fix branch.
2. Keep changes focused and explain the motivation and verification performed.
3. Open a pull request for review; do not push directly to `main`.
4. Do not merge a pull request until its diff, checks, and required reviews have been inspected.
5. Never commit credentials, private keys, local environment files, model weights, or runtime state.
6. Pin third-party GitHub Actions to reviewed immutable commit SHAs.

**Repository governance note:** Branch protection and required-review enforcement must be configured in GitHub repository settings. Documentation alone does not enforce these controls.

## Scope

Web4 defines protocol-level contracts. Independent runtimes, applications, wallets, browsers, and model services should remain independently versioned and integrate through explicit, versioned interfaces and conformance evidence. This keeps the protocol interoperable without turning this repository into an unreviewable monorepo.
