# 4n3w Tap

Homebrew formulae for things Homebrew itself doesn't carry.

## Formulae

### display-dhammapada

    brew install 4n3w/tap/display-dhammapada

Prints a verse from the Dhammapada, at random or by number, in English
(John Richards or F. Max Muller), German (Karl Eugen Neumann) or Polish
(Zbigniew Becker).

This tap only packages it. The program is
[display-dhammapada](https://gitlab.com/bodhi.zazen/display-dhammapada) by
Bodhi Zazen, GPL-3.0-or-later, originally written by Richard Cepas; the
translations are in the public domain. The formula installs upstream's 2.0
release with its file paths pointed at Homebrew's.

## Updating a formula

When upstream publishes a new tarball, change `url` and `sha256` in
`Formula/display-dhammapada.rb`, then check it:

    brew reinstall 4n3w/tap/display-dhammapada
    brew test 4n3w/tap/display-dhammapada
    brew audit --strict 4n3w/tap/display-dhammapada
