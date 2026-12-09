cask "mozc-server-macos" do
  version "3.35.6354,2b9916deb8204f121a91e6ddad7bf88f0567d706"
  sha256 "d0a0d7aa3fad97192edab7a12437881628a6572d5e0ff1b2148e05f954572a04"

  url "https://github.com/topazape/mozc-server-macos/releases/download/mozc-#{version.csv.second}/mozc-server-macos-arm64.tar.gz"
  name "Mozc Server for macOS"
  desc "Standalone Mozc conversion server"
  homepage "https://github.com/topazape/mozc-server-macos"

  depends_on arch: :arm64

  launch_agent_template = "mozc-server-macos-arm64/org.mozc.inputmethod.Japanese.Converter.plist.in"
  launch_agent_path = "#{Dir.home}/Library/LaunchAgents/com.github.topazape.mozc-server-macos.plist"

  preflight_steps do
    configure = <<~'SH'
      set -eu
      label=org.mozc.inputmethod.Japanese.Converter
      if [ -e "/Library/Input Methods/Mozc.app" ] ||
         [ -e "/Library/LaunchAgents/$label.plist" ] ||
         [ -e "$HOME/Library/Input Methods/Mozc.app" ] ||
         [ -e "$HOME/Library/LaunchAgents/$label.plist" ] ||
         launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1; then
        echo "An existing Mozc installation or loaded LaunchAgent was found. See the README before installing." >&2
        exit 1
      fi

      plutil -replace Program -string "$2" "$1"
      plutil -lint "$1"
    SH
    run "/bin/bash", args: ["-c", configure, "mozc-configure", "{{staged_path}}/#{launch_agent_template}",
                            "{{appdir}}/MozcConverter.app/Contents/MacOS/MozcConverter"]
  end

  app "mozc-server-macos-arm64/MozcConverter.app"
  artifact launch_agent_template, target: launch_agent_path

  caveats <<~EOS
    MozcConverter.app is ad-hoc signed and has no Apple notarization.
    Before starting Mozc Server, run:

      xattr -dr com.apple.quarantine "/Applications/MozcConverter.app"

    If you changed the app installation directory, use the actual path.

    To start serving requests in this login session, register the LaunchAgent:

      launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.github.topazape.mozc-server-macos.plist"

    Stop the job before upgrading or uninstalling:

      launchctl bootout "gui/$(id -u)/org.mozc.inputmethod.Japanese.Converter"
  EOS
end
