# mbligh-fonts

Original public-domain X.Org font-misc-misc 1.1.2 6x13 BDF, vendored unchanged
from Apple X11fonts-14:
https://github.com/apple-oss-distributions/X11fonts/blob/90a2a45f4a4e76e6b7c0e01c9078ad58944906ae/font-misc-misc/font-misc-misc-1.1.2/6x13.bdf

The SHA-256 is checked before building. Only FAMILY_NAME is changed to MyFixed.
Conversion uses fonttosfnt -b -c -g 2 -m 2; do not use PCF as input.
Build on Debian 13 with xfonts-utils (provides fonttosfnt), fontconfig, python3-fonttools and dpkg-dev:
run packages/mbligh-fonts/build.sh from the checkout.

Install with sudo apt install mbligh-fonts. Geany editor_font may be set to
MyFixed Medium Semi-Condensed 8 (adjust point size for display DPI).
The native strike is 6x13 pixels. The package uses fontconfig's existing
directory triggers, and never changes system font configuration.
If fc-match 'MyFixed:style=SemiCondensed' does not select MyFixed, check
whether your local Fontconfig configuration rejects bitmap fonts.
Enable bitmap fonts according to your distribution's configuration if desired.
Remove any manually installed duplicate myfixed.otb to avoid ambiguous matches.
