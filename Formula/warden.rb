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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.27.0/warden-0.27.0-macos-arm64.tar.gz"
      sha256 "f68c43dd1d2ab95e9aac6cc629ea8e85e49391119871f9e59931addae81471ed"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.27.0/warden-0.27.0-linux-arm64.tar.gz"
      sha256 "948076763aac9a844c99404f73c5f481d6bd1c2a670c0bae09cde0679f1bacf8"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.27.0/warden-0.27.0-linux-amd64.tar.gz"
      sha256 "5ee2c5fbfb1b778a556477c5542cd426f347e0c28cd3dffc669076070ffdcfde"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
