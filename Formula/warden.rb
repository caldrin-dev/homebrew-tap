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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.40.0/warden-0.40.0-macos-arm64.tar.gz"
      sha256 "06aed2362e76ecc063c2c6381c8712364c4045d54d6371da36618fb6aa40c305"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.40.0/warden-0.40.0-linux-arm64.tar.gz"
      sha256 "2dffcdbe8d8ed6b6dbe0aca7034f58e3ba55a936b9f21d6077f32ff4f9268bf8"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.40.0/warden-0.40.0-linux-amd64.tar.gz"
      sha256 "f95cf61aaa41558fbe9ee8a3a84712e140a5b62ae984b2362858cb9dbcde3999"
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
