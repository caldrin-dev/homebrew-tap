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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.33.0/warden-0.33.0-macos-arm64.tar.gz"
      sha256 "18cffbd8ce4a1152397be02e80fdb1658025ef16af8d4c13980f3ac67eda354f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.33.0/warden-0.33.0-linux-arm64.tar.gz"
      sha256 "cde93771a0ca2ab67db9c48957c85a6dc8ead8173aebbbadf8ca4a579bd01038"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.33.0/warden-0.33.0-linux-amd64.tar.gz"
      sha256 "8d8dfb8ca0f65e94da9eb144806d5ac2f7f6a6f4aea937acf92eec5d0fad9b9f"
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
