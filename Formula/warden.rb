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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.28.0/warden-0.28.0-macos-arm64.tar.gz"
      sha256 "3ef294c2206f54629665b8799c63dd9109fe58cd852ff7c8bbcbfb5f9fcd2a81"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.28.0/warden-0.28.0-linux-arm64.tar.gz"
      sha256 "291674b342d8cea5d10f2bd4ebcd3fc85f9f68de87e9b65585c9b99a8417dd5c"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.28.0/warden-0.28.0-linux-amd64.tar.gz"
      sha256 "be683cbc79a0782e3b3f3f4edc9918f8448c9c9915130ef06ccefcbe20779391"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
