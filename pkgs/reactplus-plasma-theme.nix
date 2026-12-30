# React Plus — Plasma 6 desktop theme (panel widgets, clock, system tray
# styling) by phob1an. The Reactionary98 look-and-feel sets
# [plasmarc][Theme] name=reactplus, so without this package the panel
# falls back to Breeze even when Reactionary98 is "applied".
# License: GPL-2.0+
{
  stdenv,
  lib,
  fetchgit,
}:
stdenv.mkDerivation {
  pname = "reactplus-plasma-theme";
  version = "6.0";

  src = fetchgit {
    url = "https://www.opencode.net/phob1an/reactionary.git";
    rev = "d02946110b87c9c61607ff4913dcbf9d070f6b6a";
    hash = "sha256-u74Mpdj57Ze5uz8vcLOcdvhMEzDfbnjqBJ8qD2/156s=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/plasma/desktoptheme
    cp -r PLUS/desktoptheme/reactplus $out/share/plasma/desktoptheme/reactplus
    runHook postInstall
  '';

  meta = with lib; {
    description = "React Plus — Plasma 6 desktop theme matching Reactionary98";
    homepage = "https://www.opencode.net/phob1an/reactionary";
    license = licenses.gpl2Plus;
    platforms = platforms.all;
  };
}
