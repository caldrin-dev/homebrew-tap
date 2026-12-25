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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.31.0/warden-0.31.0-macos-arm64.tar.gz"
      sha256 "a439877905243dedee1fe3396c78f4232187e948f29e1a3af8bd2c0bc24f3356"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.31.0/warden-0.31.0-linux-arm64.tar.gz"
      sha256 "76088c0182201d9579dc3a6ec2e7d0f74270a837b6a97b1502d476b3b7d8ad6c"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.31.0/warden-0.31.0-linux-amd64.tar.gz"
      sha256 "0918af76ba2562d77787a855c14269cf7835f5f1bbc8744eec15eb055099b235"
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
