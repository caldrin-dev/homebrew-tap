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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.48.0/warden-0.48.0-macos-arm64.tar.gz"
      sha256 "fd999a9f8c12c5eb19ecd920228522366e61a1f4d43b0a588616c56f0e3a6551"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.48.0/warden-0.48.0-linux-arm64.tar.gz"
      sha256 "1f80d0bfbc929846ecf7b68bca109af19d0120d7fe1ddfa17220a8519089ffc6"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.48.0/warden-0.48.0-linux-amd64.tar.gz"
      sha256 "e0028ca8e33272902ca4eb71d92dbd311ba3fd27b80eb5b387d9d5db76d6d5b0"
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
