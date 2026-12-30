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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.41.0/warden-0.41.0-macos-arm64.tar.gz"
      sha256 "f8002827e48ed768039b2e810f4fb517cd3fb87e56ed4a0239ae1f2c7dca36b8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.41.0/warden-0.41.0-linux-arm64.tar.gz"
      sha256 "89fe0cb8def4248d86e61c40e9d2221be34327da53e70f2e61b57d2007c86255"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.41.0/warden-0.41.0-linux-amd64.tar.gz"
      sha256 "978c5b2c59343eef5b3ba40985cbf492c0dd90adc53b940c4d5585c7bdfa6b25"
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
