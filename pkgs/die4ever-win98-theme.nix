# Die4Ever's KDE-Windows-98-Theme — bundles the global Look-and-Feel,
# Aurorae window decorations and color schemes for Win95/98/ME (light + dark).
# License: GPL-3.0
{
  stdenv,
  lib,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "die4ever-kde-win98-theme";
  version = "0-unstable-2025-12-01";

  src = fetchFromGitHub {
    owner = "Die4Ever";
    repo = "KDE-Windows-98-Theme";
    rev = "3644d14171210630d34e2fbcd77d55ec9b902171";
    hash = "sha256-EpFyiO0L9BtYc5qen/D4YHbJKmg2j8ZLU8FKL0uBvFU=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Plasma 6 global themes
    install -dm755 $out/share/plasma/look-and-feel
    cp -r look-and-feel/* $out/share/plasma/look-and-feel/

    # Aurorae window decorations
    install -dm755 $out/share/aurorae/themes
    for d in windows*aurorae; do
      cp -r "$d" "$out/share/aurorae/themes/$d"
    done

    # Color schemes
    install -dm755 $out/share/color-schemes
    install -m644 *.colors $out/share/color-schemes/

    # Patch the bundled Splash.qml files for Plasma 6:
    #   * QtGraphicalEffects 1.0 — Qt5 module, dropped in Qt6 (and not
    #     actually used by these splashes)
    #   * org.kde.plasma.core's `Units` API was relocated to
    #     org.kde.kirigami in Plasma 6
    # Without this patch KSplash silently fails to load the QML and
    # falls back to a blank/default splash.
    for splash in $out/share/plasma/look-and-feel/*/contents/splash/Splash.qml; do
      [ -f "$splash" ] || continue
      sed -i \
        -e '/^import QtGraphicalEffects/d' \
        -e 's|^import org\.kde\.plasma\.core 2\.0 as PlasmaCore$|import org.kde.kirigami as Kirigami|' \
        -e 's|PlasmaCore\.Units|Kirigami.Units|g' \
        "$splash"
    done

    runHook postInstall
  '';

  meta = with lib; {
    description = "KDE Plasma 6 Windows 95/98/ME global themes (Reactionary fork) + Aurorae + color schemes";
    homepage = "https://github.com/Die4Ever/KDE-Windows-98-Theme";
    license = licenses.gpl3Only;
    platforms = platforms.all;
  };
}
