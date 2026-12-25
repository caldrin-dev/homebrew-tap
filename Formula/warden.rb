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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.0/warden-0.32.0-macos-arm64.tar.gz"
      sha256 "db8fd01240030a053a4a988a84b31ac35b98fd6b4dd1962791867ad92f96f6fd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.0/warden-0.32.0-linux-arm64.tar.gz"
      sha256 "db1da78839686c338a80199a2d558245edfba80af9fa16dd22eb576bd498aebd"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.32.0/warden-0.32.0-linux-amd64.tar.gz"
      sha256 "51ca3c4cae372f7ac47cba54efcc5ad06a9042cc764417ebe5fcc099301e78dc"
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
