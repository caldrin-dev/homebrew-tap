# caldrin-dev/homebrew-tap

The Homebrew tap for these commands. Each formula installs the release's prebuilt
binary for macOS on Apple silicon, and for Linux on x86-64 and arm64.

- [warden](https://github.com/caldrin-dev/warden)'s `warden`, the client agents run
  to ask a warden broker for access:

  ```sh
  brew install caldrin-dev/tap/warden
  ```

- [landfall](https://github.com/pecheriere/landfall)'s `landfall`, the command line
  for landfall's continuous delivery for self-hosters. Its formula arrives with
  landfall's first stable release; release candidates are never published here.

  ```sh
  brew install caldrin-dev/tap/landfall
  ```

Naming the formula in full also tells Homebrew to trust it, which it needs for a
tap outside its own. After that, `brew upgrade` updates the command with
everything else.

## Existing installations

If you already use `pecheriere/tap`, keep that local name for installed
formulae and point the tap at the new upstream. This avoids installing a
second copy of the tap or reinstalling a running service.

```sh
brew tap --custom-remote pecheriere/tap https://github.com/caldrin-dev/homebrew-tap
brew update
```

Use your existing local name in fully qualified commands on that machine.
New installs use `caldrin-dev/tap`. The release signing keys are unchanged.

## What you get

warden's formula pins each archive of a warden release by its SHA-256, and
Homebrew refuses a download that does not match. Those checksums come from the
release's manifest, which warden's maintainer signs with a key that is not on
GitHub. This repository's CI refuses a formula whose checksums are not the signed
ones, checked against its own copy of the keys in
[`release-signers`](release-signers), and one older than the formula it replaces.
It also downloads each archive, refuses one whose checksum is not the manifest's,
and accepts it only if GitHub's build provenance attestation shows that warden's
release workflow built it at the release's tag, on GitHub's runners. The `bump`
workflow makes the same checks before it writes a formula.

To check a binary yourself, follow warden's
[verifying a release](https://github.com/caldrin-dev/warden/blob/main/docs/verifying-releases.md):
the archive Homebrew downloaded is in `brew --cache caldrin-dev/tap/warden`.

landfall's formula is the one its release ships, `landfall.rb`, byte for byte.
CI accepts it only if the release's tag carries a good signature from the key in
[`landfall-release-signers`](landfall-release-signers), this repository's own copy,
and GitHub's build provenance attestation shows that landfall's release workflow
built the file, on GitHub's runners, from the commit that tag names. A stolen
GitHub token could run landfall's release workflow, but it could not sign the tag.
CI also refuses a landfall version older than the formula it replaces or than any
landfall version this tap has had, and another file through which Homebrew could
take something else for landfall's formula. That check and `scope`, below,
together keep anything but the verified formula out of a bump.

## Buildpool

Install the CLI and controller with `brew install caldrin-dev/tap/buildpool`.
The controller command is `buildpool serve`.
The tap watches published stable Buildpool releases on the same schedule as
Warden and Landfall. It verifies the release tag against
[`buildpool-release-signers`](buildpool-release-signers) and checks that the tagged
GitHub Actions build attested its checksum manifest for that commit. It renders
the formula from those checksums, then verifies and tests the formula before
merging. Both the first formula and later updates use this path.

## How a release gets here

1. The maintainer publishes a release: warden's with its signed manifest,
   landfall's from a signed tag. That is the step a person takes.
2. This repository's hourly `bump` workflow reads each project's latest release,
   writes the formula with this repository's scripts and opens a pull request
   here, with auto-merge on. Its token can write to this repository only.
3. CI checks the formula with the scripts and keys from `main`, and installs and
   tests it on each platform. The pull request merges when every required check
   passes. Nobody reviews it first: the checks are the gate.

Changes to an existing formula and Buildpool's verified first formula merge that way.
Any other change merges only if the maintainer signed each of its
commits with a key in [`maintainer-signers`](maintainer-signers): CI's `scope`
check refuses it otherwise. Warden holds the maintainer commit key. Use
a commit-signing grant and `git commit -S -s` with Warden configured as
the Git signer. The grant permits signing during its lifetime. Review
changes to verification policy before merging. Each project still has
its own release keys.

So landfall's first formula is added by hand: `bump` skips landfall until
`Formula/landfall.rb` exists, and its pull request would add a file, which
`scope` refuses. A person, or an agent with the maintainer's commit key, runs
`python3 -I scripts/landfall.py fetch <version> Formula/landfall.rb` for the first
stable release and commits the file, signed. Every later bump is automatic.

## License

MIT or Apache-2.0, at your option, like warden and landfall.

Warden releases through 0.22.0 retain the original formula URLs and
`pecheriere/warden` workflow identity. Later releases use
`caldrin-dev/warden`. The verifier selects one publisher by version and
requires the exact release workflow at the signed tag.
