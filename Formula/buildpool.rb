class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/caldrin-dev/buildpool"
  version "0.16.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.1/buildpool-0.16.1-macos-arm64.tar.gz"
    sha256 "2c8f3be7ec09db85c6b33bcca6d445b1c3f7b7a4615102a1511261e642404fe0"
  end

  on_linux do
    on_arm do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.1/buildpool-0.16.1-linux-arm64.tar.gz"
      sha256 "57b34c6fb3f8981719308af7ba5c68dfc42c56a83c5bc09b0ae9bd249b1d46fc"
    end
    on_intel do
      url "https://github.com/caldrin-dev/buildpool/releases/download/v0.16.1/buildpool-0.16.1-linux-amd64.tar.gz"
      sha256 "5b7ecb1bbfd12fbfe3582033930ce3ac15387f2194658b817dada44f1b84f590"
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
