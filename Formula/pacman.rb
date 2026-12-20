class Pacman < Formula
  desc "Native Rust Pac-Man implementation rendered with wgpu"
  homepage "https://github.com/stephenlclarke/pacman"
  url "https://github.com/stephenlclarke/pacman/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "5055656a9c5034873936abff3af93a662cbecf5777e4ea250618cd64ebb5402b"
  head "https://github.com/stephenlclarke/pacman.git", branch: "main"

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "alsa-lib"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "launches the game in a wgpu window", shell_output("#{bin}/pacman --help")
  end
end
