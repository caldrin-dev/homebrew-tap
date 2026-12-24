class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/caldrin-dev/buildpool"
  version "0.15.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/caldrin-dev/buildpool/releases/download/v0.15.0/buildpool-0.15.0-macos-arm64.tar.gz"
    sha256 "c0fc121d74d57f1884d0789e648e3e038351a1c3210c8ebebe17fdbb7dba18ec"
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.15.0/buildpool-0.15.0-linux-arm64.tar.gz"
      sha256 "e09d4400dcf17619dfdf96774ce76ebcf716e6355ba7413a2d194d99c06fd993"
    end
    on_intel do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.15.0/buildpool-0.15.0-linux-amd64.tar.gz"
      sha256 "b8d398bca537ce4fd7c75bb2d0f1fd04028a95f5e350225cc0a29428a6aa5045"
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
