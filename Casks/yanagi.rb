cask "yanagi" do
  version "0.4.3"
  sha256 "7fe4301264061bc28199ddf58643f54752e5ffe38404b3ace78daf1c6cb191e8"

  url "https://github.com/dojou-dev/yanagi/releases/download/v#{version}/Yanagi.zip"
  name "Yanagi"
  desc "Japanese input method for dojou"
  homepage "https://github.com/dojou-dev/yanagi"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  input_method "Yanagi.app"

  uninstall quit:   ["com.topazape.inputmethod.yanagi", "com.dojou-dev.inputmethod.yanagi"],
            script: {
              executable: "Yanagi.app/Contents/Resources/Uninstall Yanagi.app/Contents/Resources/yanagi-tis-disable",
            },
            delete: "/Applications/Uninstall Yanagi.app"

  caveats <<~EOS
    Yanagi connects to dojou via dojou.sock. To install and start dojou:
      brew install --HEAD dojou-dev/tap/dojou
      brew services start dojou

    If upgrading from Yanagi 0.4.1 or earlier, update your Homebrew dojou
    service before relaunching Yanagi:
      brew upgrade --fetch-HEAD dojou-dev/tap/dojou
      brew services restart dojou

    For conversion with the Mozc engine, install and start Mozc Server:
      https://github.com/dojou-dev/mozc-server-macos#readme

    Register Yanagi as an input source:
      open "$HOME/Library/Input Methods/Yanagi.app"

    If quarantine prevents launch, verify the release checksum, then run:
      xattr -dr com.apple.quarantine "$HOME/Library/Input Methods/Yanagi.app"

    Log out and back in, then select Hiragana (Yanagi).
    Switch to another input source before uninstalling.

  EOS
end
