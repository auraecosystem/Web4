# Web4 Repository Architecture

## Repository responsibility

This repository is the protocol and standards home for Web4: identity and presence primitives, trust and witness semantics, resource accounting, action grammar, RDF representation, and the interoperability contracts that connect independent implementations.

It should not become a monolithic home for every application, runtime, wallet, blockchain, browser, or model in the wider ecosystem. Those systems can remain independently versioned and deployed, with explicit compatibility and conformance contracts against this repository.

## Architectural layers

| Layer | Responsibility | Repository policy |
|---|---|---|
| Protocol and specifications | Normative definitions, schemas, protocol messages, versioning | Canonical here |
| Reference primitives | Minimal interoperable implementations and examples | Keep only when they directly validate the specification |
| Conformance | Fixtures, vectors, cross-language tests, compatibility matrix | Canonical here |
| Execution runtimes | Policy enforcement, agent orchestration, execution engines | Separate projects; integrate through versioned interfaces |
| Applications | Wallets, dashboards, browsers, user-facing products | Separate projects |
| Infrastructure | Deployment, cluster operations, production configuration | Separate deployment repositories; never commit live secrets |

## Protocol boundary

The repository README describes Web4 as the protocol layer and Hardbound as an execution/userland layer. The current tree contains a nearly empty `Hardbound/Readme.md`, so the repository does not currently provide evidence of a complete Hardbound implementation.

Treat Hardbound, LMLM, browser integrations, wallet applications, and blockchain implementations as integration targets until their source code, ownership, release process, and compatibility contracts are verified. Do not infer implementation completeness from diagrams or planning documents.

## Current repository map

| Path | Observed content | Assessment |
|---|---|---|
| `Docs/Web4-standard.mdx` | Main protocol narrative and package examples | Primary documentation; reconcile internal links |
| `plugins/web4-governance/` | Governance documentation and Python sketch | Design/reference material; implementation status needs verification |
| `browser/web_applications/commands/` | One C++ header | Isolated browser integration artifact, not a complete browser project |
| `Hardbound/Readme.md` | One-byte file | Placeholder |
| `lmlmodel/Seriki/Qwen` | One-byte file | Placeholder, not model weights or an implementation |
| `web4-workspace-audit.ps1` | PowerShell inventory script | Local workspace tooling |
| `.github/workflows/static.yml` | GitHub Pages deployment | Existing deployment workflow |
| `Public/.gitlab-ci.yml` | GitLab Pages job | Separate CI configuration; reconcile or document its intended use |
| `cargo.toml` | Two dependency declarations | Not a valid Cargo package/workspace manifest as currently written |
| `pkgbuild.zig` | Arch Linux PKGBUILD-style shell content | Misnamed; not Zig source |
| `Bash.sh` | Shell command notes and demo instructions | Contains references to absent paths and a direct push to `main`; do not execute as a setup script |

## Integration contract

Independent projects should integrate through explicit, versioned contracts:

1. Declare the Web4 protocol/specification version supported.
2. Declare package and runtime versions independently.
3. Provide conformance fixtures or tests for the protocol features implemented.
4. Identify unsupported or experimental features.
5. Publish compatibility changes before breaking consumers.
6. Keep application-specific state and deployment secrets outside this repository.

A component is not considered integrated merely because its name appears in documentation or a diagram.

## Repository hygiene principles

- Preserve the existing Git history and keep changes reviewable.
- Do not move, rename, or delete ambiguous artifacts without confirming their owner and purpose.
- Keep credentials, private keys, local environment files, model weights, and runtime state out of Git.
- Use immutable commit SHAs for GitHub Actions and review updates deliberately.
- Give CI the minimum permissions required.
- Deploy generated documentation output rather than uploading the entire source repository when a dedicated site build is available.
- Keep protocol specifications, implementation status, and aspirational roadmap statements clearly separated.

## Near-term sequence

1. Repair the repository landing page and documentation navigation.
2. Reconcile claims and links in `Docs/Web4-standard.mdx` against files that actually exist.
3. Decide whether the Cargo dependency fragment belongs here; create a real package/workspace only when a Rust crate and its API boundary are defined.
4. Rename or relocate the Arch Linux packaging file only after confirming whether the `page` package is intentionally vendored.
5. Replace placeholder files only when their intended content and owner are known.
6. Add conformance fixtures and automated checks before claiming cross-implementation interoperability.
7. Build a documentation site into a dedicated output directory and point Pages at that output.

## Status vocabulary

Use these terms consistently:

- **Specified** — described in a normative or design document.
- **Implemented** — source code exists and can be inspected.
- **Tested** — automated tests exercise the stated behavior.
- **Conformant** — implementation passes the applicable conformance suite.
- **Published** — a versioned artifact is available from a package registry.
- **Deployed** — running in a named environment with operational evidence.

Do not use these statuses interchangeably.
