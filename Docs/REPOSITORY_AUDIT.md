# Repository Audit — Initial Baseline

**Repository:** `auraecosystem/Web4`  
**Branch audited:** `main`  
**Baseline commit:** `596ee0c01efc36bed18738c96aeef85e9c72d8d6`  
**Audit type:** Static Git tree and selected source-file inspection  
**Scope limitation:** This is not a local filesystem scan, dependency installation, build, runtime test, or security penetration test.

## Repository state

- Default branch: `main`.
- Repository visibility: public.
- The connected GitHub account reports administrative, maintain, push, pull, and triage permissions.
- Branch listing showed `main` and `actionlock/pin-actions`; both were reported as unprotected at the time of inspection.
- The ActionLock pull request #1 was merged on 2026-12-28. Its workflow changes pin the four GitHub Pages actions to full commit SHAs.
- The repository has a GitHub Pages workflow and a separate GitLab Pages configuration.

## Confirmed findings

### 1. Documentation links do not match the current tree

`Docs/Web4-standard.mdx` references paths including `STATUS.md`, `demo/`, `simulations/`, `web4-standard/core-spec/`, `docs/proof/`, and `whitepaper/`. These paths were not present in the recursive `main` tree inspected for this audit.

**Impact:** Readers can be directed to missing files and cannot reliably distinguish current implementation from material that exists elsewhere.

**Action:** Reconcile every relative link and label each referenced external project or missing artifact explicitly. Do not invent replacement content.

### 2. Root README is only an architecture diagram

The current root `README.md` contains a small Web4-to-Hardbound diagram and no practical navigation, implementation status, build instructions, or links to the actual files in this repository.

**Impact:** The landing page overstates the clarity of the repository's current implementation boundary.

**Action:** Provide a factual repository overview and link to the detailed architecture and audit documents.

### 3. Hardbound and LMLM paths are placeholders

- `Hardbound/Readme.md` is one byte.
- `lmlmodel/Seriki/Qwen` is one byte.
- `var/lib/rancher/k3s/agent/etc/kubelet.conf.d` is one byte.

**Impact:** These paths do not demonstrate a working runtime, model, or K3s configuration.

**Action:** Keep them classified as placeholders until an owner supplies the intended artifacts. Do not infer that model weights or runtime code are present.

### 4. Cargo manifest is not a valid package/workspace manifest

The root file is named lowercase `cargo.toml` and contains only:

```toml
[dependencies]
web4-core = "0.2.0"
web4-trust-core = "0.2.0"
```

It has no `[package]` or `[workspace]` section and no associated Rust source target was visible in the inspected tree.

**Impact:** Standard Cargo tooling will not treat this file as a normal root manifest.

**Action:** Determine whether it is an incomplete dependency note or the beginning of a Rust crate. Do not silently rename it and imply that doing so makes the project buildable.

### 5. `pkgbuild.zig` is not Zig source

The file contains Arch Linux PKGBUILD conventions and builds the separate `auraecosystem/page` project.

**Impact:** Its filename misrepresents its content and its relationship to Web4 is unclear.

**Action:** Confirm whether it is intentionally included before relocating or renaming it.

### 6. `Bash.sh` is not a safe, self-contained setup script

It references `demo/store`, `demo/delegation-ui`, and `simulations`, which were absent from the inspected tree. It also contains `git push origin main`.

**Impact:** Following the file as an executable script may fail or push directly to the default branch.

**Action:** Treat it as unverified command notes. Replace the direct-push workflow with branch-and-PR instructions only after its intended use is confirmed.

### 7. Workspace audit script needs safer traversal and classification

The existing `web4-workspace-audit.ps1`:
- filters directories after recursive enumeration rather than pruning traversal;
- uses exact string membership for manifest names even though the list contains wildcard patterns;
- silently suppresses enumeration errors;
- can include its own output directory in later scans;
- hashes files based on size without excluding likely secret/configuration files;
- does not explicitly skip reparse points.

**Impact:** Results can be noisy, incomplete, or misleading; hashing secret-bearing files is unnecessary.

**Action:** Improve traversal, exclusions, error reporting, wildcard matching, and hash safety while keeping the tool read-only with respect to source files.

### 8. GitHub Pages workflow is SHA-pinned but deploys the repository root

The current `.github/workflows/static.yml` pins checkout, configure-pages, upload-pages-artifact, and deploy-pages to immutable commit SHAs. Its artifact path remains `.`.

**Impact:** The deployment packages the whole repository rather than a dedicated generated documentation site. The correct output path cannot be selected until a site build is defined.

**Action:** Preserve the existing pinned actions. Introduce a documentation build and deploy only its output once the build inputs and output are verified.

### 9. GitLab Pages configuration is separate and old-fashioned

`Public/.gitlab-ci.yml` uses Python 3.7 Alpine and installs Sphinx dependencies at runtime. Its build command assumes a `docs/` directory and copies `docs/html/`.

**Impact:** This configuration does not match the currently observed `Docs/` directory casing and its build inputs were not established.

**Action:** Decide whether GitLab Pages remains supported. If so, make its source path and toolchain explicit and test it independently.

## Security and governance

- The ActionLock PR #1 is merged; do not recreate it.
- The Pages workflow has explicit `contents: read`, `pages: write`, and `id-token: write` permissions.
- Both listed branches were reported unprotected during the audit. Configure protection or rulesets through repository administration after reviewing the desired policy.
- The audit did not inspect Actions secrets, organization settings, collaborator lists, deployed site contents, or private infrastructure.
- No secret values were read or reproduced in this audit.

## Prioritized remediation

| Priority | Work | Acceptance evidence |
|---|---|---|
| P0 | Make repository status and navigation factual | README links resolve and status labels are evidence-based |
| P0 | Harden local audit collection | No secret-content output; exclusions and errors are reported |
| P1 | Reconcile broken documentation links | Every internal link resolves or is explicitly marked external/planned |
| P1 | Define documentation build output | Reproducible build and Pages artifact contains only site output |
| P1 | Clarify Cargo and PKGBUILD artifacts | Ownership and intended toolchain documented |
| P2 | Define Hardbound/LMLM integration contracts | Versioned interfaces and conformance evidence exist |
| P2 | Add protocol conformance tests | CI runs deterministic tests against fixtures |

## Verification still required

This baseline does not claim that Rust packages install, Python examples run, C++ code compiles, governance code passes tests, GitLab Pages builds, or the GitHub Pages deployment succeeds. Those require the relevant source trees, toolchains, dependencies, and CI execution.
