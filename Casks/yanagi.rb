cask "yanagi" do
  version "0.3.0"
  sha256 "sha256:3d385b124a904f96ba9acf4038f4a3877dc2e2fc742a1e75a314600d105430ce"

  url "https://github.com/topazape/yanagi/releases/download/v#{version}/Yanagi.zip"
  name "Yanagi"
  desc "Japanese input method for Mozc Server"
  homepage "https://github.com/topazape/yanagi"

  depends_on arch: :arm64
  depends_on macos: :ventura

  input_method "Yanagi.app"

  uninstall quit:   "com.topazape.inputmethod.yanagi",
            script: {
              executable: "Yanagi.app/Contents/Resources/Uninstall Yanagi.app/Contents/Resources/yanagi-tis-disable",
            },
            delete: "/Applications/Uninstall Yanagi.app"

  caveats <<~EOS
    Set up Mozc Server separately: https://github.com/topazape/mozc-server-macos#readme
    After installing or upgrading, open the installed Yanagi.app to register the input source:
      open "$HOME/Library/Input Methods/Yanagi.app"
    If quarantine prevents launch, verify the release checksum, then run:
      xattr -dr com.apple.quarantine "$HOME/Library/Input Methods/Yanagi.app"
    Substitute your configured input method directory if it differs from the default.
    Open Yanagi again, log out and back in, and select Hiragana (Yanagi).
    Switch to another input source before uninstalling.
  EOS
end
