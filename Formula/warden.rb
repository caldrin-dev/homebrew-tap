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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.29.0/warden-0.29.0-macos-arm64.tar.gz"
      sha256 "6e86df82132ebce3a13447c8c10279d6f232b93f45c206500703ea819e21731b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.29.0/warden-0.29.0-linux-arm64.tar.gz"
      sha256 "b45b7d5e85ee4dfd873159f3cfcb72b67af2f27b50ee41e39138bdcddba8762e"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.29.0/warden-0.29.0-linux-amd64.tar.gz"
      sha256 "ff09749075cafc87c5dbcc7074ad9db95d826b1d09fceee2ede631e202c63df5"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
