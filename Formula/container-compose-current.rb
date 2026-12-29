class ContainerComposeCurrent < Formula
  desc "Docker Compose style plugin for Apple's container CLI"
  homepage "https://github.com/stephenlclarke/container-compose"
  url "https://github.com/stephenlclarke/container-compose/releases/download/current-a1d247f283a27042e2c433b26471d76ad58f69c8/container-compose-plugin-current-a1d247f283a2-arm64.tar.gz"
  version "current.1300.a1d247f283a2"
  sha256 "653d78e354f40132dcfa0f95b658458f8ae3f9c9689e066768243433dc08664a"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on "stephenlclarke/tap/container-current"

  def install
    plugin = libexec/"container-plugins/compose"
    if (buildpath/"compose").directory?
      plugin.install Dir["compose/*"]
    else
      plugin.install Dir["*"]
    end

    bin.install_symlink plugin/"bin/compose" => "container-compose"
  end

  def caveats
    <<~EOS
      The plugin is installed under:
        #{opt_libexec}/container-plugins/compose

      The container formula owns the plugin registration link. Refresh it and
      restart stephenlclarke/tap/container-current after installing or upgrading this plugin:
        brew postinstall stephenlclarke/tap/container-current
        brew services restart stephenlclarke/tap/container-current

      This formula installs the current build prebuilt package asset:
        container-compose-plugin-current-a1d247f283a2-arm64.tar.gz
    EOS
  end

  test do
    assert_match "0.16.4", shell_output("#{bin}/container-compose version --short")
    assert_path_exists libexec/"container-plugins/compose/config.toml"
    assert_path_exists libexec/"container-plugins/compose/resources/container-compose-icon.png"
    assert_predicate libexec/"container-plugins/compose/resources/compose-normalizer", :executable?
    helpers = libexec/"container-plugins/compose/resources/volume-initializer"
    assert_predicate helpers/"compose-volume-initializer-linux-arm64", :executable?
    assert_predicate helpers/"compose-volume-initializer-linux-amd64", :executable?
  end
end
