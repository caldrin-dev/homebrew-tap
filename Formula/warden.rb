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
      url "https://github.com/caldrin-dev/warden/releases/download/v0.43.0/warden-0.43.0-macos-arm64.tar.gz"
      sha256 "cd9b63e3553f8b3e99cf4299812bab2ea1e7a0070d2135408e1dd2cd2b407a57"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.43.0/warden-0.43.0-linux-arm64.tar.gz"
      sha256 "07083d5a0646b348e71c18df55f101bea4505926de781225a591ab53542aa97c"
    end
    on_intel do
      url "https://github.com/caldrin-dev/warden/releases/download/v0.43.0/warden-0.43.0-linux-amd64.tar.gz"
      sha256 "9991264c230670e03ba926e778cebc08c56e0fb61ed894b00404881240682a1f"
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
