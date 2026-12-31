# Written by this tap's bump workflow for each warden release, from the release's
# signed manifest: https://github.com/pecheriere/homebrew-tap/blob/main/.github/workflows/bump.yml
# This repository's CI checks every checksum here against that manifest.
class Warden < Formula
  desc "Command-line client for the warden approval broker"
  homepage "https://github.com/caldrin-dev/warden"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.45.0/warden-0.45.0-macos-arm64.tar.gz"
      sha256 "749ce09327c914700bafd363d3bb30c12489f24f47fb0a3a275db20ed9c97875"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.45.0/warden-0.45.0-linux-arm64.tar.gz"
      sha256 "7041b027de2fb64c2ae2e96b52a0714f30f43aa0500be42b6e5428bf1e0b4800"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.45.0/warden-0.45.0-linux-amd64.tar.gz"
      sha256 "3ea3ae62ac8fb6379930362a0386b0a5e9d9a266fd94b347bf91ef2d3911260b"
    end
  end

  def install
    bin.install "warden"
    pkgshare.install "claude-plugin"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
