cask "arbor" do
  version "0.1.5"
  sha256 "263bd40948fe9bc0b2e83f0a69f6c5ec29c17db4918797e5ebe9e8d2a1ed7f8d"

  url "https://github.com/alexroussel/Arbor/releases/download/v#{version}/Arbor_#{version}_universal.dmg"
  name "Arbor"
  desc "Visual Git client"
  homepage "https://alexroussel.github.io/Arbor/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "Arbor.app"

  uninstall quit: "dev.arbor.desktop"

  zap trash: [
    "~/Library/Application Support/dev.arbor.desktop",
    "~/Library/Caches/dev.arbor.desktop",
    "~/Library/Preferences/dev.arbor.desktop.plist",
    "~/Library/WebKit/dev.arbor.desktop",
  ]

  caveats <<~EOS
    Arbor is not notarized by Apple yet, so macOS blocks its first launch.
    To allow it, open Arbor once, then click "Open Anyway" in
      System Settings > Privacy & Security
    or run:
      xattr -dr com.apple.quarantine "#{appdir}/Arbor.app"

    Arbor needs Git 2.40 or later: the Xcode Command Line Tools provide it
    (xcode-select --install), or brew install git.
  EOS
end
