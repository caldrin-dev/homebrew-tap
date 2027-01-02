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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.49.0/warden-0.49.0-macos-arm64.tar.gz"
      sha256 "0892d4fdbec79127aa236b0f02fb6c7f18d1d1657a74f4675824d52d057bd1a7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.49.0/warden-0.49.0-linux-arm64.tar.gz"
      sha256 "d8206742efc7cbf51a204e28039c52a1e5fef5c8c7d1aa5c8b70b834eb152a5a"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.49.0/warden-0.49.0-linux-amd64.tar.gz"
      sha256 "f2df0db5b959983935e288167656138ee83e96e4b54b05d19ac7127c56fe6256"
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
