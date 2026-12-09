cask "mozc-server-macos" do
  version "3.35.6354,2b9916deb8204f121a91e6ddad7bf88f0567d706"
  sha256 "d0a0d7aa3fad97192edab7a12437881628a6572d5e0ff1b2148e05f954572a04"

  url "https://github.com/topazape/mozc-server-macos/releases/download/mozc-#{version.csv.second}/mozc-server-macos-arm64.tar.gz"
  name "Mozc Server for macOS"
  desc "Standalone Mozc conversion server"
  homepage "https://github.com/topazape/mozc-server-macos"

  depends_on arch: :arm64

  app "mozc-server-macos-arm64/MozcConverter.app"

  caveats <<~EOS
    MozcConverter.app is ad-hoc signed and has no Apple notarization.
    Before starting Mozc Server, run:

      xattr -dr com.apple.quarantine "/Applications/MozcConverter.app"

    If you changed the app installation directory, use the actual path.
  EOS
end
