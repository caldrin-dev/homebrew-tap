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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.22.1/warden-0.22.1-macos-arm64.tar.gz"
      sha256 "ffbe491af16cb2241166b2b1f46569ada11b5d56fb3352ad0a426008f6dcc2bc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.22.1/warden-0.22.1-linux-arm64.tar.gz"
      sha256 "6c87ced85a1fdfe5bbcb541b495880d3b5bbc6e0e0766ed00e4a52594e0d3d9f"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.22.1/warden-0.22.1-linux-amd64.tar.gz"
      sha256 "8c3feb1b4e42c21825f18025b9398535e57a1f3cb37d38b826bbd517a95a2fa3"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
