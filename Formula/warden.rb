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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.1/warden-0.32.1-macos-arm64.tar.gz"
      sha256 "38e297b5d44ff991b9f11c6586acf8dc66ae3366c5c088cad4cb3e9d9e27b48f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.1/warden-0.32.1-linux-arm64.tar.gz"
      sha256 "4e2db0410cf91941fce1a338403a67d9a746bed38e32a6245459397ec8903832"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.1/warden-0.32.1-linux-amd64.tar.gz"
      sha256 "5deb16c0683b89b6acb608f2d7027ee35acd79101ef254e91e868ae51614209b"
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
