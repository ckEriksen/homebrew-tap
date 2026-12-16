# ckEriksen/homebrew-tap

Homebrew tap for the Fjordtext Mac app ("Bluetooth scanner"). Distributes the app via
`brew install --cask bluetooth-scanner` **on top of** the notarized .dmg (not a
replacement), as specified by bead **BT-4ouc.5**.

## Install

```bash
brew tap ckEriksen/tap
brew install --cask bluetooth-scanner
```

The Cask (`Casks/bluetooth-scanner.rb`) points at a versioned .dmg published as a
GitHub Release asset in `ckEriksen/fjordtext`. Homebrew sets the quarantine
attribute on install, so Gatekeeper evaluates the app — the .dmg **must** be signed
and notarized (and stapled) or launch will be blocked. This is exactly what
BT-4ouc.3 produces.

## How a new version is published (release procedure)

1. **BT-4ouc.3 (follow-up: notarization)** builds, signs, notarizes and staples the
   `.dmg` (`platform/mac/PACKAGING.md`, "Notarization"). The notarized .dmg is the
   hard prerequisite of BT-4ouc.5.

2. Publish the notarized .dmg to a GitHub Release in `ckEriksen/fjordtext`, e.g.
   tag `v1.0.1`, asset `Fjordtext-1.0.1.dmg`. The release URL must be stable
   (`https://github.com/ckEriksen/fjordtext/releases/download/<tag>/<asset>`).

3. Bump the Cask so `url`, `version` and `sha256` match the new release:
   - manually, edit `Casks/bluetooth-scanner.rb`, or
   - via the CI workflow: trigger `repository_dispatch` with event type
     `fjordtext-release` (payload `tag`) from `ckEriksen/fjordtext`, or run the
     "Bump bluetooth-scanner Cask" workflow manually (`workflow_dispatch`). The
     workflow downloads the .dmg, computes its sha256, updates the Cask, commits
     and pushes. It needs two secrets:
     - `FJORDTEXT_PAT` — a PAT with read access to `ckEriksen/fjordtext` (to
       fetch the release and download the .dmg asset).
     - `GITHUB_TOKEN` — supplied automatically by GitHub Actions; it pushes the
       bumped Cask back to this same repo (`ckEriksen/homebrew-tap`).

4. Verify:
   ```bash
   brew tap ckEriksen/tap
   brew install --cask bluetooth-scanner
   ```
   The app must launch **without** a Gatekeeper block (confirming notarization).
   Do **not** use `--no-quarantine` for this check.

## Uninstall / zap

`brew uninstall --cask bluetooth-scanner` removes the app, and the `zap` stanza removes
app data:

- `~/.bluetooth-scanner/` — SQLite database
- `~/Library/Preferences/no.cke.fjordtext.plist`
- `~/Library/Caches/no.cke.fjordtext`

## Keeping the Cask in sync

`livecheck` uses `strategy :github_latest` against the Cask's `url`, so
`brew livecheck bluetooth-scanner` reports when a newer release exists. The sha256
must still be recomputed for the new asset (see step 3).

## Status / blockers (as of 2026-12-16, HEAD of fjordtext3)

- The hard prerequisite is **not met at HEAD**: PR #1659 (merged) built an UNSIGNED
  `.dmg` and launch-verified it, but notarization is a pending owner action
  (no `notarytool` keychain profile; see `platform/mac/PACKAGING.md`). No notarized
  .dmg exists and no GitHub Release exists in `ckEriksen/fjordtext`.
- The Cask in this branch therefore points at the unsigned validation build
  (`v1.0.0`, sha256
  `72630578920f60d305808341805ecc27596c14b626a53cae01379f8e05810c34`) purely to
  validate the Cask structure. It MUST be re-pointed at the notarized .dmg when
  BT-4ouc.3's follow-up publishes it, and `brew install --cask` re-verified without
  `--no-quarantine`.
- The packaged app bundle is named `Fjordtext.app` at HEAD
  (`platform/mac/build.gradle`, `packageName = 'Fjordtext'`), not
  `Bluetooth scanner.app` as the bead's DESIGN block assumed. The `app` stanza
  reflects the real bundle name.
