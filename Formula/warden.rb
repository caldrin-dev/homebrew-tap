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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.35.0/warden-0.35.0-macos-arm64.tar.gz"
      sha256 "efa2aeef94f9c306b3cbdbc060c338a27d6e0c97d3f0154aabc1cc9016703a29"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.35.0/warden-0.35.0-linux-arm64.tar.gz"
      sha256 "ba782f0d3e971d7dedb189e685244d10c99746f1786ddbeca4d7e94273c54286"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.35.0/warden-0.35.0-linux-amd64.tar.gz"
      sha256 "9db623c724056b20ca599544ed8fb1e122cd788ec0641decd85bafcb8a592bf4"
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
