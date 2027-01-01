class ContainerCurrent < Formula
  desc "Create and run Linux containers using lightweight virtual machines"
  homepage "https://apple.github.io/container/documentation/"
  url "https://github.com/stephenlclarke/container/releases/download/homebrew-main-396-b9ab00387ba9/container-homebrew-main-release-arm64.tar.gz"
  version "current.1309.579b7cd9cd3c"
  sha256 "eed035c211f712ca58159690285da63850dfed6221f51a7ab0555f5fe0804824"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    bin.install "bin/container"
    bin.install "bin/container-apiserver"
    bin.install "bin/container-engine"
    bin.install "bin/update-container.sh"
    bin.install "bin/uninstall-container.sh"
    libexec.install "libexec/ensure-container-stopped.sh"
    libexec.install "libexec/container"

    generate_completions_from_executable bin/"container", "--generate-completion-script"

    bin.env_script_all_files libexec/"bin", CONTAINER_INSTALL_ROOT: opt_prefix
  end

  post_install_steps do
    run "ensure-container-stopped.sh", args: ["-a"], base: :libexec
    if_path_exists "opt/container-compose-current/libexec/container-plugins/compose", base: :homebrew_prefix do
      remove "container-plugins/compose", base: :libexec, recursive: true
      symlink "opt/container-compose-current/libexec/container-plugins/compose", "container-plugins/compose",
              source_base: :homebrew_prefix, target_base: :libexec
    end
  end

  def caveats
    <<~EOS
      This formula installs the current build prebuilt package asset:
        container-homebrew-main-release-arm64.tar.gz

      If stephenlclarke/tap/container-compose-current is installed, this formula links
      the Compose plugin into:
        #{opt_prefix}/libexec/container-plugins/compose
    EOS
  end

  service do
    run [opt_bin/"container", "system", "start"]
    working_dir var
    log_path var/"log/container.log"
    error_log_path var/"log/container.log"
  end

  test do
    assert_match "container CLI version", shell_output("#{bin}/container --version")
    assert_match "List running containers", shell_output("#{bin}/container list --help")
    assert_predicate bin/"container-engine", :executable?
    assert_predicate libexec/"container/helpers/container-semantic-helper", :executable?
    assert_path_exists libexec/"container/services/journald/container-journald-service.oci.tar"
    assert_path_exists libexec/"container/services/gelf/container-gelf-service.oci.tar"
  end
end
