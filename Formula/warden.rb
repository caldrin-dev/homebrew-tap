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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.0/warden-0.47.0-macos-arm64.tar.gz"
      sha256 "1cc0e74680a70ee75096aed720cebd2a7f9f16a00954ae6d5c32d713ea1ff6e6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.0/warden-0.47.0-linux-arm64.tar.gz"
      sha256 "fe0850f90c065ff357235dddcbddf31d7f7ec775e5402d746c7e9fcb1f47b1b7"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.0/warden-0.47.0-linux-amd64.tar.gz"
      sha256 "b24b8c2fec105677c90c807d43674bdfd24a8b27fe6769753ffde9edc3e27631"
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
