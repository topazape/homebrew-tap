cask "yanagi" do
  version "0.3.0"
  sha256 "3d385b124a904f96ba9acf4038f4a3877dc2e2fc742a1e75a314600d105430ce"

  url "https://github.com/topazape/yanagi/releases/download/v#{version}/Yanagi.zip"
  name "Yanagi"
  desc "Japanese input method for Mozc Server"
  homepage "https://github.com/topazape/yanagi"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  input_method "Yanagi.app"

  uninstall quit:   "com.topazape.inputmethod.yanagi",
            script: {
              executable: "Yanagi.app/Contents/Resources/Uninstall Yanagi.app/Contents/Resources/yanagi-tis-disable",
            },
            delete: "/Applications/Uninstall Yanagi.app"

  caveats <<~EOS
    Yanagi requires dojou and Mozc Server.

    Set up Mozc Server:
      https://github.com/topazape/mozc-server-macos#readme

    Install and start dojou:
      brew install --HEAD topazape/tap/dojou
      brew services start dojou

    Register Yanagi as an input source:
      open "$HOME/Library/Input Methods/Yanagi.app"

    If quarantine prevents launch, verify the release checksum, then run:
      xattr -dr com.apple.quarantine "$HOME/Library/Input Methods/Yanagi.app"

    Log out and back in, then select Hiragana (Yanagi).
    Switch to another input source before uninstalling.

  EOS
end
