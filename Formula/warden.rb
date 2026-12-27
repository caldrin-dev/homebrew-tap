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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.38.0/warden-0.38.0-macos-arm64.tar.gz"
      sha256 "e041c843d2e2311f44445762d4367c137ca8e2735b23846890845119650efedf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.38.0/warden-0.38.0-linux-arm64.tar.gz"
      sha256 "84b07120a0cf2416f473f7ab606681043b8f43145f3d3db8094f7958a600d5ef"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.38.0/warden-0.38.0-linux-amd64.tar.gz"
      sha256 "c5a8d6f7f9c2018b404b604f479a1fb347361b0523c50b4aa99bc3e8fafe43ff"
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
