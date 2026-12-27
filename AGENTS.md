# AGENTS.md

Instructions for coding agents (and humans) working on this tap. The README says
what it is and how a release reaches it.

## This is a public repository

Never commit private infrastructure details: hostnames, addresses, user names,
email addresses. Commit messages and pull request descriptions carry no AI
attribution lines (`Co-Authored-By`, session links, "Generated with").

## Tracking work: beads

Work in this repository is tracked with [beads](https://github.com/gastownhall/beads) (`bd`), prefix `tap-`, not GitHub issues. GitHub issues stay open for outside reports; each one is triaged into a bead and linked. Pull requests name the bead they deliver.

- `bd prime` loads the workflow; `bd ready` lists work with no blockers.
- Create a bead before starting work, claim it (`bd update <id> --claim`) and close it when the change merges.
- No markdown TODO lists: tasks are beads.

The database runs as a local Dolt server that `bd` starts on demand. Its data lives in `.beads/` in the main checkout and is never committed: worktrees use the main checkout's database.

## Layout

| Path | What |
|---|---|
| `Formula/warden.rb` | the formula, written by `scripts/formula.py render`; never edit it by hand |
| `scripts/formula.py` | renders the formula from a release's signed manifest, or checks it, after matching each CLI archive to the manifest and verifying its attestation with `gh`; the `bump` workflow runs it too |
| `release-signers` | the warden-release keys the manifest must be signed with, a copy of those in warden's `docs/release-signers` |
| `scripts/scope.py` | CI's `scope` check: a pull request that does more than bump a formula in its `FORMULAE` needs every commit signed by a key in `maintainer-signers` |
| `maintainer-signers` | the maintainer's commit keys |
| `scripts/shared.py` | what `scripts/buildpool.py` uses to run commands, read git without the user's configuration, parse a signed tag and read a formula's versions |
| `Formula/buildpool.rb` | Buildpool's formula, written by `scripts/buildpool.py`; never edit it by hand |
| `scripts/buildpool.py` | renders Buildpool from the published stable release after verifying the signed tag and attested checksum manifest |
| `buildpool-release-signers` | allowed SSH signing keys for Buildpool release tags |
| `.github/workflows/bump.yml` | every hour, renders each formula from its project's latest release and opens an auto-merging pull request for each that changed, one matrix leg per formula |

## Changes

- A change to the formula's shape goes in `TEMPLATE` in `scripts/formula.py`, in
  two pull requests, because CI checks the formula with the script from the base
  commit: first the script alone, then `python3 -I scripts/formula.py render
  <version> Formula/warden.rb`. `bump` checks out `main`, so the next bump uses the
  new shape anyway.
- When warden's release key changes, update `release-signers` in the same way as
  warden's list: add the new key, and keep the old one only while a formula still
  needs it.
- Buildpool's formula is written by `scripts/buildpool.py` from its published
  stable release. `bump` adds it when it is absent and updates it after that,
  taking the highest stable release whose tag verifies. `scope` passes an unsigned
  pull request that adds it only when the add is that pull request's only change,
  the added formula is a regular file, and `scripts/buildpool.py` and
  `buildpool-release-signers` are regular files on the base. A later bump modifies
  it without the maintainer's signature, like the others; any other change to it
  needs every commit signed by a key in `maintainer-signers`.
- CI's `landfall-manifest` job checks Buildpool's formula: it runs
  `scripts/buildpool.py check-tree` from the base commit, with the base's
  `buildpool-release-signers`, and checks the formula against its release's signed
  tag and attested checksums. On a pull request it does not re-verify a formula
  that is unchanged from the base. The job and `landfall-formula`, which installs
  Buildpool, keep these names because the `main` ruleset requires them.
- Before you push:

  ```sh
  python3 -I -m unittest discover -s scripts -p 'test_*.py'
  python3 -I scripts/formula.py check Formula/warden.rb   # needs gh, logged in
  python3 -I scripts/scope.py . origin/main HEAD
  brew style pecheriere/tap/warden
  brew audit --strict --online pecheriere/tap/warden
  uvx zizmor@1.31.1 .   # when a workflow or the Dependabot config changes
  ```

- Every commit is signed off with `git commit -s`, as in warden: an agent commits
  with it only under the maintainer's configured identity and signing key, and
  only for work the maintainer asked for. The bump commits `bump` makes carry none: a
  person has not made them, and the release they follow is what the maintainer
  approved. `main` takes squash merges only, and commits must be signed.
- Anything but a formula bump needs every commit signed by a key in
  `maintainer-signers`, or `scope` fails. A change to `scripts/`,
  `release-signers`, `buildpool-release-signers`,
  `maintainer-signers` or the workflows changes what lets a bump merge by itself:
  only the maintainer merges one, after reading it. This overrides any general
  rule that lets an agent merge its own pull requests.
- `scope` accepts any commit signed by a listed key, and the workflow's token can
  recreate a signed commit and merge pull requests. So a signed branch or pull
  request based on the current `main` can be landed with the token alone: delete
  signed work you do not mean to land, and keep a series that must land together in
  one pull request.
- Dependabot's pull requests change workflows and carry GitHub's signature, so
  `scope` fails them: check them out, commit the same change signed, and open that
  instead.
- GitHub Actions are pinned to the full commit SHA of a release at least 7 days
  old.

## Setting up the bump

The maintainer does this once, in the repository's settings:

- Create a fine-grained personal access token for this repository only, with
  read and write access to Contents and Pull requests, and no Workflows
  permission. Store it as `HOMEBREW_TAP_TOKEN` in an environment named
  `homebrew-bump` whose deployment rule allows `main` only. Only `bump`'s `propose`
  job uses that environment.
  It opens the pull request, so that its checks run, but does not write the
  formula's commit: `main` requires signed commits, and GitHub signs a commit made
  through the API only for an app, never for a personal token. `propose` writes
  that commit with its own `GITHUB_TOKEN`, which GitHub signs.
- Turn on `allow_auto_merge`, so a bump pull request can merge once its checks
  pass.
- In the `main` ruleset, require branches to be up to date before merging, so the
  formula CI compares with is the one the merge replaces, and require these
  checks: `tests`, `manifest`, `scope`, `formula (macos-arm64)`,
  `formula (linux-amd64)`, `formula (linux-arm64)`, `landfall-manifest`,
  `landfall-formula (macos-arm64)`, `landfall-formula (linux-amd64)`,
  `landfall-formula (linux-arm64)`, `zizmor` and `dependency-review`.

When the token expires, `propose` fails: replace it, then rerun the run.

This repository has no package dependencies, so it has no advisory scan beyond
Dependabot's alerts for its actions.
