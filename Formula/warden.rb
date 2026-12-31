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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.44.0/warden-0.44.0-macos-arm64.tar.gz"
      sha256 "62685ed52f7684123209f7e5ce35fa24a78fcbc959606fc674b45c2ca5bea616"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.44.0/warden-0.44.0-linux-arm64.tar.gz"
      sha256 "399cd4861c036872b7937157f4ba85a9f37c2ad8dcff58d38de0d092691e92e6"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.44.0/warden-0.44.0-linux-amd64.tar.gz"
      sha256 "e2e63dda786aeff2eda2de62666d4593a646dc769480cc887e2d24856224e55a"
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
