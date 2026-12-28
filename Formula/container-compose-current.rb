class ContainerComposeCurrent < Formula
  desc "Docker Compose style plugin for Apple's container CLI"
  homepage "https://github.com/stephenlclarke/container-compose"
  url "https://github.com/stephenlclarke/container-compose/releases/download/current-6bee88a726b65a09c98dfcbe4f76b4e08b11bc56/container-compose-plugin-current-6bee88a726b6-arm64.tar.gz"
  version "current.1292.6bee88a726b6"
  sha256 "dd015c242b1f6d844c6b9d62c7cbaddde138de0f54b51a2ddfe37c80f010af5f"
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
        container-compose-plugin-current-6bee88a726b6-arm64.tar.gz
    EOS
  end

  test do
    assert_match "0.16.2", shell_output("#{bin}/container-compose version --short")
    assert_path_exists libexec/"container-plugins/compose/config.toml"
    assert_path_exists libexec/"container-plugins/compose/resources/container-compose-icon.png"
    assert_predicate libexec/"container-plugins/compose/resources/compose-normalizer", :executable?
    helpers = libexec/"container-plugins/compose/resources/volume-initializer"
    assert_predicate helpers/"compose-volume-initializer-linux-arm64", :executable?
    assert_predicate helpers/"compose-volume-initializer-linux-amd64", :executable?
  end
end
