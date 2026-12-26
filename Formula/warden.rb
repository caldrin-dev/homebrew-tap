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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.36.0/warden-0.36.0-macos-arm64.tar.gz"
      sha256 "5f39a457f2cc73228054f05e0f32d034aa5495aa56f42230138413e157b9fc22"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.36.0/warden-0.36.0-linux-arm64.tar.gz"
      sha256 "b3f0f45933fef1edfffa8af0a0c6a1308050f086cdf9ed76013297d961b3e54e"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.36.0/warden-0.36.0-linux-amd64.tar.gz"
      sha256 "bfc85769aa27548d943a37fcba89086465fef8c4758571a32a5cc155611ccea7"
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
