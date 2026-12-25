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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.30.0/warden-0.30.0-macos-arm64.tar.gz"
      sha256 "baa023ba656f4f10a13ef01126e82b26b266850dd4272617ba5b22ede55cd16d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.30.0/warden-0.30.0-linux-arm64.tar.gz"
      sha256 "39a48ae945530a5d56f87bf5d155b6c7fd8ea1e088bc8e6cf810e9cf6acb749e"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.30.0/warden-0.30.0-linux-amd64.tar.gz"
      sha256 "5fcfe17088be22896c55ac16e75090f26312737208bc7e68b475c074af6900bc"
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
