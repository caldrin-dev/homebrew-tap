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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.1/warden-0.47.1-macos-arm64.tar.gz"
      sha256 "5719b11bb31a31ed9f85a9ad40f9edd04b63a41305b9343559f069fd4484bfc6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.1/warden-0.47.1-linux-arm64.tar.gz"
      sha256 "bf76cf2cc9bd151ae993f27e05ac862eeb95b65b63a3f217eb2c590f63713ecc"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.47.1/warden-0.47.1-linux-amd64.tar.gz"
      sha256 "65c05d7b9dadb75f064deab29b5d906ab09bf7a37126aac406e17f838d4baaa8"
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
