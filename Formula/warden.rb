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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.34.0/warden-0.34.0-macos-arm64.tar.gz"
      sha256 "fa788892b577678ec639ba2f8b7db16f15cf1b638c51c32f01cbcb1696a8cdbe"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.34.0/warden-0.34.0-linux-arm64.tar.gz"
      sha256 "03c9ba2994f0b7ef5d16c876de5ec7c377d44fc0aacb16541f4053018fec9ec5"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.34.0/warden-0.34.0-linux-amd64.tar.gz"
      sha256 "559df9897ac0d4c47f5c9f56ee1411de394b259cb5f43d8b6ea2e592ad8d1e6b"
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
