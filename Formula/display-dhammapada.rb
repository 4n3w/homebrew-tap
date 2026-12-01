class DisplayDhammapada < Formula
  desc "Fortune-like displayer of verses from the Dhammapada"
  homepage "https://gitlab.com/bodhi.zazen/display-dhammapada"
  # Upstream has no tags or releases; the tarball is a file in the repository,
  # so the URL is pinned to the commit that added it.
  url "https://gitlab.com/bodhi.zazen/display-dhammapada/-/raw/c4ee8560876a38decbde1728120fcda13530b5a5/display-dhammapada-full.2.0.tar.xz"
  sha256 "31ee2f230e027957f939952f315202bf38da557548f533e7d91acf6fd65fd6d2"
  license "GPL-3.0-or-later"
  revision 1

  depends_on "gawk"

  # Adds -q, which omits the translator credit printed after each verse.
  # Not upstream (yet); drop this once a release includes it.
  patch :DATA

  def install
    # The script finds the verse files by asking fortune where its data lives
    # and expects the notes in /usr/share. Both sets are kept in pkgshare
    # instead, which also means fortune itself is not needed.
    inreplace "usr/local/bin/display-dhammapada" do |s|
      s.gsub! "GAWK=$(which gawk)", "GAWK=\"#{formula_opt_bin("gawk")}/gawk\""
      s.gsub!(/^local F_PATH=.*$/, "local F_PATH=\"#{pkgshare}\"")
      s.gsub! 'local A_PATH="/usr/share/display-dhammapada"', "local A_PATH=\"#{pkgshare}\""
    end

    # The translator is John Richards; the verse file drops the "s".
    inreplace "usr/share/games/fortune/dhammapada", "-- John Richard\n", "-- John Richards\n"

    bin.install "usr/local/bin/display-dhammapada"
    pkgshare.install Dir["usr/share/games/fortune/*"]
    pkgshare.install Dir["usr/share/display-dhammapada/*"]
    man1.install "man/display-dhammapada.1"
  end

  test do
    assert_match "Mind precedes its objects", shell_output("#{bin}/display-dhammapada 1")
    assert_match "Gutenberg", shell_output("#{bin}/display-dhammapada about -m")
    assert_match "-- John Richards", shell_output("#{bin}/display-dhammapada 1")
    refute_match "John Richards", shell_output("#{bin}/display-dhammapada -q 1")
  end
end

__END__
diff -ru a/man/display-dhammapada.1 b/man/display-dhammapada.1
--- a/man/display-dhammapada.1
+++ b/man/display-dhammapada.1
@@ -6,7 +6,7 @@
 \&
 .P
 .B display\(hydhammapada
-.I [ARGUMENT] [TRANSLATION]
+.I [\(hyq] [ARGUMENT] [TRANSLATION]
 .P
 Augments fortune-dhammapada to use locale (de or pl), prints
 a specified or random verse from the Dhammapada, and includes
@@ -55,6 +55,12 @@
 .I pl | \(hypl 
 : Use the Polish translation (default for German locale).
 .P
+.SH OPTIONS
+\&
+.P
+.I \(hyq
+: Quiet. Omit the translator credit printed after a verse.
+.P
 .SH EXAMPLES
 \&
 .P
@@ -69,6 +75,9 @@
 .P
 .B display\(hydhammapada m 32
 : Displays verse 32 from Muller's translation.
+.P
+.B display\(hydhammapada \(hyq 1
+: Displays verse 1 without the translator credit.
 .P
 .B display\(hydhammapada all
 : Displays all verses (default Richard's).
diff -ru a/usr/local/bin/display-dhammapada b/usr/local/bin/display-dhammapada
--- a/usr/local/bin/display-dhammapada
+++ b/usr/local/bin/display-dhammapada
@@ -25,11 +25,26 @@
           -m   Use F. Max Muller's translation
           -de  Use German language translation
           -pl  Use Polish language translation
+
+Options:
+
+          -q   Quiet: omit the translator credit after the verse
  
  (C) January 2026 by bodhi.zazen <https://gitlab.com/bodhi.zazen/display-dhammapada> and contributors.
  Copying policy: GPL v3.
  No warranty.
  "
+# -q may appear anywhere; take it out before the positional arguments are read
+QUIET=""
+ARGS=()
+for arg in "$@"; do
+	case "$arg" in
+		-q ) QUIET=1 ;;
+		* ) ARGS+=("$arg") ;;
+	esac
+done
+set -- "${ARGS[@]}"
+
 # test number of arguments	
 if [[ "$#" -gt 2 ]]; then printf "%s\n" "$USAGE" ;  exit 1 ; fi
 
@@ -118,7 +133,11 @@
 	esac
 	fi
 	if [[ "$1" == 1 || "$2" == 1 ]] ; then printf "\n"; fi
-"$GAWK" -v RS=% -v num="$verse" '$0 ~ "\\<" num "\\>"' "$F_PATH"/"$TRANS"
+	if [[ -n "$QUIET" ]]; then
+		"$GAWK" -v RS=% -v num="$verse" '$0 ~ "\\<" num "\\>"' "$F_PATH"/"$TRANS" | sed '/^[[:space:]]*-- /d' | cat -s
+	else
+		"$GAWK" -v RS=% -v num="$verse" '$0 ~ "\\<" num "\\>"' "$F_PATH"/"$TRANS"
+	fi
 }
 
 if [[ -z "$2@" ]] ; then
