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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.26.0/warden-0.26.0-macos-arm64.tar.gz"
      sha256 "1e7eaa012bfe73a7530377d49199dc9ef64fb0e982a51e319ba1faa6d4457277"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.26.0/warden-0.26.0-linux-arm64.tar.gz"
      sha256 "1a078d6c2ecd1e516e0f9b33d8beb7eda5fdea08a047d5d478f434d1e8733a5a"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.26.0/warden-0.26.0-linux-amd64.tar.gz"
      sha256 "d87452bde02abfcda5269f18f485ef703db0da2e834a7161f1f6fe09534e5b24"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
