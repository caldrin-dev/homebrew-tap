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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.37.0/warden-0.37.0-macos-arm64.tar.gz"
      sha256 "45c90e59c0ccdf537bc98d55e0a0613e29df50340c7420caaf19804610841039"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.37.0/warden-0.37.0-linux-arm64.tar.gz"
      sha256 "f2d5e6ba33babef491e34c5cf68a39438120c7b45bd8f74b1cdb2feaf2d82151"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.37.0/warden-0.37.0-linux-amd64.tar.gz"
      sha256 "db4bc75fc76b3f06f87d33def88454b876b337f6ca93aa090694b8f66627a91f"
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
