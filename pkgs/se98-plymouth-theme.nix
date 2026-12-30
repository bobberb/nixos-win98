# SE98 Plymouth — Win98-style boot splash by nestoris. The upstream
# `make` awk script renders the SVGs at a target screen resolution at
# build time (we default to 1920x1080), then composes animation frames
# via ImageMagick. Because the script auto-detects resolution from
# /sys/class/drm which isn't readable in the build sandbox, we always
# pass an explicit resolution argv.
# License: GPL-2.0+ (per repo metadata; LICENSE file in repo)
{
  stdenv,
  lib,
  fetchFromGitHub,
  gawk,
  imagemagick,
  inkscape,
  fontconfig,
  makeFontsConf,
  resolution ? "1920x1080",
}:
stdenv.mkDerivation {
  pname = "se98-plymouth-theme";
  version = "0-unstable-2021-08-06";

  src = fetchFromGitHub {
    owner = "nestoris";
    repo = "plymouth-theme-se98";
    rev = "ae9a472fc7d46c93ade8e5c140289f68f7658449";
    hash = "sha256-2uBeYUdwIlEW4Sm2XOsitWUYwclPlxZ+176iyLzQstc=";
  };

  nativeBuildInputs = [gawk imagemagick inkscape fontconfig];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    # Inkscape needs a writable HOME for caches and a working fontconfig
    # to render even font-less SVGs (it initialises Pango regardless).
    export HOME=$TMPDIR
    export FONTCONFIG_FILE=${makeFontsConf {fontDirectories = [];}}

    # The make script auto-detects screen resolution via
    # /sys/class/drm/*/modes which doesn't exist in the build sandbox,
    # so always pass an explicit one. Output dir name is "se98".
    # cmd6 in the awk script uses bash-only `for ((..))` + `let` syntax
    # which fails under awk's system() (POSIX /bin/sh). The script bails
    # early after that, so we don't get animation frames or se98.script.
    # We finish the job by hand below with portable shell.
    awk -f make ${resolution} || true

    cd se98
    W=''${RES_W:-1920}; H=''${RES_H:-1080}
    spinner=gradient_
    src="$spinner''${W}x''${H}.png"
    spincount=$((W / 80))

    # Recreate cmd6: roll the gradient stripe to make rotation frames.
    i=1
    while [ "$i" -lt "$spincount" ]; do
      A=$((i * W / spincount))
      convert "$src" -roll "-''${A}+0" "$spinner''${i}.png"
      i=$((i + 1))
    done
    mv "$src" "$spinner''${spincount}.png"

    # cmd7 + cmd8 — same bash issue isn't here (they're plain convert
    # invocations) but the script exited before running them. Run them.
    grad_hei=$((H / 36))
    bottom_h=$((H - grad_hei))
    convert logon.png -gravity center -extent "''${W}x''${bottom_h}" logon.png
    convert logon.png -background none -extent "''${W}x''${H}" logon.png

    # Recreate se98.script from src/base.script by substituting the
    # awk placeholders. spincount-1 frames are referenced.
    progress=$((spincount - 1))
    rate=$((48 / spincount)); [ $rate -lt 1 ] && rate=1
    sed \
      -e "s|%BOOT%|\"logon.png\"|g" \
      -e "s|%SHUTDOWN%|\"w95_shutdown.png\"|g" \
      -e "s|%SPINNERBASE%|\"$spinner\"|g" \
      -e "s|%PROGRESS%|$progress|g" \
      -e "s|%RATE%|$rate|g" \
      ../src/base.script > se98.script
    cd ..

    runHook postBuild
  '';

  # Pass W and H to buildPhase via env (default 1920x1080)
  RES_W = "1920";
  RES_H = "1080";

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/plymouth/themes
    cp -r se98 $out/share/plymouth/themes/se98

    # Rewrite the .plymouth file's ImageDir / ScriptFile paths from the
    # upstream `/usr/share/plymouth/themes/se98` to this derivation's
    # `$out/share/plymouth/themes/se98`. NixOS's plymouth module then
    # runs:
    #   sed -i "s,${"$"}{storeDir}/.*/share/plymouth/themes,${"$"}out,"
    # over the .plymouth file at initrd-build time to redirect those
    # /nix/store paths to /etc/plymouth/themes/<theme>/ inside the
    # initrd. That sed pattern ONLY matches /nix/store paths — leaving
    # /usr/share/... in place means the initrd ships a .plymouth
    # pointing at a path that doesn't exist there, and the boot screen
    # silently goes black.
    sed -i \
      -e "s|/usr/share/plymouth/themes/se98|$out/share/plymouth/themes/se98|g" \
      $out/share/plymouth/themes/se98/se98.plymouth
    runHook postInstall
  '';

  meta = with lib; {
    description = "SE98 — Windows-98-style Plymouth boot splash";
    homepage = "https://github.com/nestoris/plymouth-theme-se98";
    license = licenses.gpl2Plus;
    platforms = platforms.all;
  };
}
