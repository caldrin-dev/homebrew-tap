class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/caldrin-dev/buildpool"
  version "0.16.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.0/buildpool-0.16.0-macos-arm64.tar.gz"
    sha256 "48723ed4487c1f4eb59eed5ec399360730417f882b88184c83b00fd7589f77fb"
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.0/buildpool-0.16.0-linux-arm64.tar.gz"
      sha256 "05ccdfc29e88358b4f7758ef061501437f019a36ce40bf6812ef296caa4740f2"
    end
    on_intel do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.0/buildpool-0.16.0-linux-amd64.tar.gz"
      sha256 "037641f36773fdc0243eb17b7030db9116123cc9b33290abe39601b5db7cfa19"
    end
  end

  def install
    bin.install "buildpool"
  end

  test do
    assert_match "Run commands on the first available compatible worker", shell_output("#{bin}/buildpool --help")
    assert_match "Run the persistent HTTP controller", shell_output("#{bin}/buildpool serve --help")
  end
end
