# Reactionary — SDDM login theme by phob1an. Ships from the same
# opencode.net repo as the Plasma desktop theme.
# License: GPL-2.0+
{
  stdenv,
  lib,
  fetchgit,
}:
stdenv.mkDerivation {
  pname = "reactionary-sddm-theme";
  version = "3.0";

  src = fetchgit {
    url = "https://www.opencode.net/phob1an/reactionary.git";
    rev = "d02946110b87c9c61607ff4913dcbf9d070f6b6a";
    hash = "sha256-u74Mpdj57Ze5uz8vcLOcdvhMEzDfbnjqBJ8qD2/156s=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/sddm/themes
    cp -r sddm/themes/reactionary $out/share/sddm/themes/reactionary
    runHook postInstall
  '';

  meta = with lib; {
    description = "Reactionary — SDDM login theme matching Reactionary98";
    homepage = "https://www.opencode.net/phob1an/reactionary";
    license = licenses.gpl2Plus;
    platforms = platforms.all;
  };
}
