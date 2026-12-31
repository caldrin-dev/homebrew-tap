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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.46.0/warden-0.46.0-macos-arm64.tar.gz"
      sha256 "90562f722efae1539850ec3bbcfef92f555a50ddcc3f4867f05443147ba25638"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.46.0/warden-0.46.0-linux-arm64.tar.gz"
      sha256 "7a087a00ff8f2e20f28442fb88fb0df86f9bb296f1f865bb9aeede66110ed14d"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.46.0/warden-0.46.0-linux-amd64.tar.gz"
      sha256 "3ed419222f1876459d9235c7a9db3daa1fc537bb64bba2f850fcbb65e968439b"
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
