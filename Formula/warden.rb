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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.24.0/warden-0.24.0-macos-arm64.tar.gz"
      sha256 "5d68888fb6999acc1960c7cdc2a68fb057ea26bde1d0ba2307735f5d66067e30"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.24.0/warden-0.24.0-linux-arm64.tar.gz"
      sha256 "7eaeffd7891fa9854f3e8da51734e27d1549c4836cb37d3a2d33a8528d138f29"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.24.0/warden-0.24.0-linux-amd64.tar.gz"
      sha256 "69813bae603f7df27f823191be169aabf88d6705e659f15da0cd424bfe602e60"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
