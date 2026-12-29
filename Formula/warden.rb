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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.39.0/warden-0.39.0-macos-arm64.tar.gz"
      sha256 "05c831f28327b283281bc03196f7ba9fee27ecf73dc3eafe5647a652a0b2e9da"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.39.0/warden-0.39.0-linux-arm64.tar.gz"
      sha256 "5fafc00b7632d59778a7603bc54863be69b5aa62e6fd9963e578c4849c5043aa"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.39.0/warden-0.39.0-linux-amd64.tar.gz"
      sha256 "08410143b9a419f7b747211cb801237ba7e5b311660eae19c95ba33ab3776d3a"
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
