class ContainerComposeCurrent < Formula
  desc "Docker Compose style plugin for Apple's container CLI"
  homepage "https://github.com/stephenlclarke/container-compose"
  url "https://github.com/stephenlclarke/container-compose/releases/download/current-11e419d5f70c2057b363eda28553b6bbb3d16c7f/container-compose-plugin-current-11e419d5f70c-arm64.tar.gz"
  version "current.1296.11e419d5f70c"
  sha256 "62dcd59cda5c541f65001e7610bc283ce40c3d11e0e2889ecf6657e3465e6765"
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
        container-compose-plugin-current-11e419d5f70c-arm64.tar.gz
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
