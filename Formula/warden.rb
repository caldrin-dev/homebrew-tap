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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.23.0/warden-0.23.0-macos-arm64.tar.gz"
      sha256 "11648973bb67b260d40f4d26f4be2bc810a91aa87c7fb6b77e5a68253c12140a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.23.0/warden-0.23.0-linux-arm64.tar.gz"
      sha256 "84c31d3c957532d9c222ed486241f86abe194c6d95ec35496df0efd350518abf"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.23.0/warden-0.23.0-linux-amd64.tar.gz"
      sha256 "66e2615490d2297442162a5e40254c9c046e821617cf9e993fce2c26692688c7"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
