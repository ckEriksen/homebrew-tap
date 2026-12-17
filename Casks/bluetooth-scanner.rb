cask "bluetooth-scanner" do
  # BT-4ouc.5: Homebrew Cask for the Fjordtext Mac app.
  #
  # NOTE (notarization blocker, 2026-12-16): the hard prerequisite of BT-4ouc.5
  # is a signed + NOTARIZED .dmg hosted on a stable URL (GitHub Releases), produced
  # by BT-4ouc.3. At HEAD that artifact does not exist yet: PR #1659 (merged) built
  # an UNSIGNED .dmg and notarization is a pending owner action (no notarytool
  # keychain profile; see platform/mac/PACKAGING.md "Notarization"). The url/sha256
  # below therefore point at the unsigned validation build (v1.0.0). When the
  # notarized .dmg is published to a GitHub Release, update url, version and sha256
  # here and re-verify with `brew install --cask bluetooth-scanner` (no --no-quarantine).
  #
  # The packaged app bundle is named Fjordtext.app at HEAD (platform/mac/build.gradle
  # packageName = 'Fjordtext'), not 'Bluetooth scanner.app' as the bead's DESIGN
  # block assumed. The `app` stanza below reflects the real bundle name.

  version "1.0.0"
  sha256 "72630578920f60d305808341805ecc27596c14b626a53cae01379f8e05810c34"

  url "https://github.com/ckEriksen/fjordtext/releases/download/v1.0.0/Fjordtext-1.0.0.dmg"
  name "Bluetooth scanner"
  desc "GUI app to discover and list Bluetooth devices, both paired and nearby"
  homepage "https://github.com/ckEriksen/fjordtext"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "Fjordtext.app"

  zap trash: [
    "~/.bluetooth-scanner/", # SQLite database (see platform/mac/README.md "Tøm databasen")
    "~/Library/Caches/no.cke.fjordtext",
    "~/Library/Preferences/no.cke.fjordtext.plist",
  ]
end
