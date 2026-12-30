# ModernXP — pixel-perfect Windows XP cursor theme (na0miluv) with 200% +
# 300% scaling. Built from SVG sources via inkscape + xcursorgen.
# License: GPL-3.0
{
  stdenv,
  lib,
  fetchFromGitHub,
  librsvg,
  xcursorgen,
}:
stdenv.mkDerivation {
  pname = "modernxp-cursors";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "na0miluv";
    repo = "modernXP-cursor-theme";
    rev = "292cff2bf2c7a59aff463cee007d855d518cc095"; # tag: final (v1.0.1)
    hash = "sha256-xhnNyfNa8MQkJbN3G/5CMyJfb2rv+dA5dWBcESvuBpI=";
  };

  nativeBuildInputs = [librsvg xcursorgen];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    cd src
    # Upstream's build.sh only renders 32/64/96, but .cursor configs also
    # reference 24/48/72. Render the full set so xcursorgen never misses.
    mkdir -p 24 32 48 64 72 96
    cd svg
    # rsvg-convert is lighter than inkscape and doesn't need fontconfig
    # or a writable HOME — the cursors are pure shapes, no text glyphs.
    for f in *.svg; do
      base=''${f%.svg}
      for sz in 24 32 48 64 72 96; do
        rsvg-convert -o "../$sz/$base.png" -w "$sz" -h "$sz" "$f"
      done
      # Upstream is inconsistent: e.g. center-ptr.svg vs center_ptr.cursor.
      # Mirror PNGs under the underscored name too so xcursorgen finds them.
      if [[ "$base" == *-* ]]; then
        alt=''${base//-/_}
        for sz in 24 32 48 64 72 96; do
          cp -n "../$sz/$base.png" "../$sz/$alt.png"
        done
      fi
    done
    cd ..

    # Clean upstream typos in .cursor configs (stray spaces between size
    # and filename, e.g. "96 /right-arrow.png" → "96/right-arrow.png").
    sed -i -E 's| ([0-9]+) /([^ ]+)$| \1/\2|' config/*.cursor

    mkdir -p ../dist/cursors
    for cur in config/*.cursor; do
      base=$(basename "$cur" .cursor)
      xcursorgen "$cur" "../dist/cursors/$base"
    done
    cd ../dist/cursors
    while IFS=' ' read -r to from; do
      [ -z "$to" ] && continue
      [ -e "$to" ] && continue
      ln -sr "$from" "$to"
    done < ../../src/cursorList
    cd ..
    cat > index.theme <<EOF
    [Icon Theme]
    Name=ModernXP2
    Comment=Pixel-perfect Windows XP cursor theme by na0miluv
    EOF
    runHook postBuild
  '';

  # Installed as ModernXP2 to match Reactionary98 look-and-feel's defaults
  # (the KDE store mirror by die4ever uses the "2" suffix; the github
  # source has no version suffix in its index.theme).
  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/icons/ModernXP2
    cp -r cursors $out/share/icons/ModernXP2/cursors
    install -m644 index.theme $out/share/icons/ModernXP2/index.theme
    runHook postInstall
  '';

  meta = with lib; {
    description = "ModernXP — pixel-perfect Windows XP cursor theme (with HiDPI scales)";
    homepage = "https://github.com/na0miluv/modernXP-cursor-theme";
    license = licenses.gpl3Only;
    platforms = platforms.all;
  };
}
