# Workspace Topology Baseline

**Status:** User-supplied directory-tree snapshot, normalized for repository documentation  
**Captured:** 2026-12-29 (conversation date)  
**Scope:** Names and nesting only; no filesystem access, file-content inspection, ownership verification, or existence check was performed.

## Purpose

This baseline records the Windows workspace layout supplied for Web4 planning. It is a map of a development environment, not a proposal to move the entire user profile into this repository. The canonical machine-readable representation is [`inventory/workspace-topology.json`](../inventory/workspace-topology.json).

## Interpretation

The tree contains several different classes of location:

| Area | Observed contents | Treatment |
| --- | --- | --- |
| `Desktop/web4app`, `Desktop/vercel`, `web4.dev`, `webdev-dotnet` | Development and deployment workspace names | Candidate project roots; inspect each repository before integrating |
| `Documents/MyAPI/MyAPI/src` | API source layout: auth, constants, controllers, database/migrations, models, repositories, views | Existing application structure; keep its ownership and runtime independent until integration is confirmed |
| `Documents/aura_papperweb` | Aura Paperweb-named directory | Candidate Aura/Paperweb project; spelling preserved from supplied tree |
| `Desktop/com.workbook.ai` | Workbook AI-named directory | Candidate project root; contents not inspected |
| `Desktop/dlp`, `Desktop/local`, `Downloads/crates.io` | Development/tooling names | Unclassified until inspected |
| `crates.io` | Registry/workspace-named directory | Do not assume it is a Cargo registry clone |
| `Downloads` | Repeats much of Desktop and Documents, plus Unigram folders | Possible copied/downloaded snapshot; not assumed to be synchronized |
| `Unigram.exe` and package-identity folders | Application/package artifacts | Treat as installed/downloaded application data, not source |
| `Contacts`, `Favorites`, `Links`, `Music`, `Pictures`, `Saved Games`, `Searches`, `Videos` | Personal profile locations | Exclude from source control and routine project scans unless explicitly selected |
| `env.var` | Environment/configuration file name | Sensitive by default; never copy its contents into Git or audit reports |
| `HKEY_LOCAL_MACHINESYSTEM...` | Registry-path-like directory names | Preserve as observed names; investigate before treating as real filesystem paths |
| `install.md`, `New folder*`, `gh.io`, `app/enviroment` | Unclassified paths (including original spelling) | Inventory only; do not infer purpose |

## Supplied hierarchy

The canonical JSON retains the complete hierarchy, including repeated paths under `Downloads`. Names such as `cd docs; make html`, `deno run -A npmvite`, `HKEY_LOCAL_MACHINESYSTEMCurrentControlSetServicesW32TimeConfig`, `programmdata`, and `aura_papperweb` are preserved exactly as supplied; they may be folder names, labels, or artifacts of the original listing.

## Safety and handling rules

1. Treat this as a descriptive baseline, not a command to import files.
2. Do not commit `env.var`, credentials, tokens, private keys, local databases, application packages, model weights, caches, or personal profile data.
3. Do not recurse through the entire profile by default. Scan explicit project roots and prune known generated, package, cache, and personal-data directories before traversal.
4. Record inaccessible paths and skipped symlinks/reparse points; never silently present a partial scan as complete.
5. Resolve duplicate-looking Desktop/Downloads trees by comparing actual paths, timestamps, repository remotes, and content hashes only after local inspection. Do not deduplicate based on names alone.
6. Treat the `MyAPI`, Paperweb, Workbook AI, Web4, and other candidate project roots as separate projects until their Git remotes, manifests, and ownership are verified.
7. Do not infer that a directory exists today or that it contains working code solely from this supplied tree.

## Next implementation stage

Run the repository's PowerShell inventory tool against selected project roots—not the whole profile initially. Review its JSON/CSV outputs, then create per-project manifests with verified absolute/relative paths, repository remotes, language/toolchain, build entry points, and test commands. Keep secrets out of all outputs.
