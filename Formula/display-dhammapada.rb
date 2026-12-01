class DisplayDhammapada < Formula
  desc "Fortune-like displayer of verses from the Dhammapada"
  homepage "https://gitlab.com/bodhi.zazen/display-dhammapada"
  # Upstream has no tags or releases; the tarball is a file in the repository,
  # so the URL is pinned to the commit that added it.
  url "https://gitlab.com/bodhi.zazen/display-dhammapada/-/raw/c4ee8560876a38decbde1728120fcda13530b5a5/display-dhammapada-full.2.0.tar.xz"
  sha256 "31ee2f230e027957f939952f315202bf38da557548f533e7d91acf6fd65fd6d2"
  license "GPL-3.0-or-later"

  depends_on "gawk"

  def install
    # The script finds the verse files by asking fortune where its data lives
    # and expects the notes in /usr/share. Both sets are kept in pkgshare
    # instead, which also means fortune itself is not needed.
    inreplace "usr/local/bin/display-dhammapada" do |s|
      s.gsub! "GAWK=$(which gawk)", "GAWK=\"#{formula_opt_bin("gawk")}/gawk\""
      s.gsub!(/^local F_PATH=.*$/, "local F_PATH=\"#{pkgshare}\"")
      s.gsub! 'local A_PATH="/usr/share/display-dhammapada"', "local A_PATH=\"#{pkgshare}\""
    end

    bin.install "usr/local/bin/display-dhammapada"
    pkgshare.install Dir["usr/share/games/fortune/*"]
    pkgshare.install Dir["usr/share/display-dhammapada/*"]
    man1.install "man/display-dhammapada.1"
  end

  test do
    assert_match "Mind precedes its objects", shell_output("#{bin}/display-dhammapada 1")
    assert_match "Gutenberg", shell_output("#{bin}/display-dhammapada about -m")
  end
end
