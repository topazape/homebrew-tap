class Dojou < Formula
  desc "Local gRPC proxy for the Mozc conversion server"
  homepage "https://github.com/dojou-dev/dojou"
  head "https://github.com/dojou-dev/dojou.git", branch: "main", using: :git

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos
  depends_on "dojou-dev/tap/mozc-server-macos"

  def install
    ENV["CGO_ENABLED"] = "0"

    system "go", "build", *std_go_args, "./cmd/dojou"
  end

  service do
    run [opt_bin/"dojou", "serve"]
    keep_alive true
  end

  test do
    assert_match "usage: dojou serve", shell_output("#{bin}/dojou 2>&1", 2)
  end
end
