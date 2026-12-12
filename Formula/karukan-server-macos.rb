class KarukanServerMacos < Formula
  desc "Standalone Karukan conversion server for Apple Silicon"
  homepage "https://github.com/dojou-dev/karukan-server-macos"
  url "https://github.com/dojou-dev/karukan-server-macos/releases/download/karukan-9e98d966d2481d2aefe9910416ce78778462fca6/karukan-server-macos-arm64.tar.gz"
  version "0.1.0"
  sha256 "f9d6c004719301835d089ab713d0b81201382e677c8686bbf24b39e3acee14a7"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "bin/karukan-imserver"
    pkgshare.install "licenses", "build-info.txt", "smoke.py"
  end

  test do
    system "/usr/bin/python3", pkgshare/"smoke.py", bin/"karukan-imserver"
  end
end
