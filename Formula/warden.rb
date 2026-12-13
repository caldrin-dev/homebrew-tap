# Written by this tap's bump workflow for each warden release, from the release's
# signed manifest: https://github.com/pecheriere/homebrew-tap/blob/main/.github/workflows/bump.yml
# This repository's CI checks every checksum here against that manifest.
class Warden < Formula
  desc "Command-line client for the warden approval broker"
  homepage "https://github.com/pecheriere/warden"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.22.0/warden-0.22.0-macos-arm64.tar.gz"
      sha256 "9ad3828ee2bd2d5e43a2f6ffc36eb17f84c0b48c9261c10ab86f3f3edd453baf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.22.0/warden-0.22.0-linux-arm64.tar.gz"
      sha256 "53765e2549395e0f8fbe9beff4fec7f454e4f20f1da8ebcfb96c1f45a2796ced"
    end
    on_intel do
      url "https://github.com/pecheriere/warden/releases/download/v0.22.0/warden-0.22.0-linux-amd64.tar.gz"
      sha256 "b53568ee93f38c916a9b177a5f77d9b70d69023376e99b57302596fe9213ed35"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
