{
  lib,
  pkgs,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  buildFHSEnv,
  R,
  # Runtime libraries RStudio bundles itself but still needs patched on NixOS
  acl,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libGL,
  libx11,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxtst,
  libxcb,
  libxkbcommon,
  mesa,
  nspr,
  nss,
  pango,
  udev,
  zlib,
}:

let
  rFhs = import ../../nix/r-fhs-env.nix { inherit pkgs; };

  rstudio-unwrapped = stdenv.mkDerivation rec {
    pname = "rstudio-binary-unwrapped";
    version = "2026.12.0-daily+247";

  # Official installer-less tarball from Posit (Ubuntu 22/24 amd64)
  # SHA256 from https://dailies.rstudio.com/rstudio/latest/index.json (jammy-amd64-xcopy)
  src = fetchurl {
    url = "https://dl.dailies.rstudio.com/electron/jammy/amd64/rstudio-2026.12.0-daily-247-amd64-debian.tar.gz";
    sha256 = "sha256-yw5Yqivuqc3qSyS+QJm0Eoxg4JCEuJoJTKmfz/YrtxI=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    acl
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libGL
    libxcb
    libxkbcommon
    mesa
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    udev
    libx11
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxscrnsaver
    libxtst
    zlib
  ];

  # autoPatchelfHook will skip files it can't patch (chrome sandbox etc)
  autoPatchelfIgnoreMissingDeps = true;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/rstudio $out/bin $out/share/applications $out/share/icons

    cp -r ./* $out/opt/rstudio/

    # Wrap with runtime library paths; RSTUDIO_WHICH_R and FHS paths are provided by buildFHSEnv
    makeWrapper $out/opt/rstudio/rstudio $out/bin/rstudio \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath buildInputs}"

    # Desktop entry
    if [ -f "./rstudio.desktop" ]; then
      install -Dm644 "./rstudio.desktop" $out/share/applications/rstudio.desktop
      sed -i "s|Exec=.*|Exec=$out/bin/rstudio %F|" $out/share/applications/rstudio.desktop
    else
      cat > $out/share/applications/rstudio.desktop <<EOF
[Desktop Entry]
Name=RStudio
Comment=RStudio integrated development environment
Exec=$out/bin/rstudio %F
Icon=rstudio
Terminal=false
Type=Application
Categories=Development;
MimeType=text/x-r-source;text/x-r;application/x-r-project;
EOF
    fi

    # Icons
    for size in 16 32 48 64 128 256 512; do
      icon="./resources/app/resources/icons/rstudio-$size.png"
      if [ -f "$icon" ]; then
        install -Dm644 "$icon" $out/share/icons/hicolor/''${size}x''${size}/apps/rstudio.png
      fi
    done

    runHook postInstall
  '';

  meta = with lib; {
    description = "RStudio IDE (pre-built binary from Posit)";
    homepage = "https://www.rstudio.com/";
    license = licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "rstudio";
  };
};
in
buildFHSEnv {
  name = "rstudio";

  targetPkgs =
    p:
    (rFhs.commonPkgs p)
    ++ rstudio-unwrapped.buildInputs;

  extraBwrapArgs = rFhs.extraBwrapArgs;

  profile = ''
    export RSTUDIO_WHICH_R="/usr/bin/R"
    export PKG_CONFIG_PATH="/usr/lib/pkgconfig:/usr/share/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  '';

  runScript = "${rstudio-unwrapped}/bin/rstudio";

  extraInstallCommands = ''
    mkdir -p $out/share/applications $out/share/icons
    cp -r ${rstudio-unwrapped}/share/icons/. $out/share/icons/
    sed "s|Exec=${rstudio-unwrapped}/bin/rstudio|Exec=$out/bin/rstudio|g" \
      ${rstudio-unwrapped}/share/applications/rstudio.desktop \
      > $out/share/applications/rstudio.desktop
  '';

  meta = rstudio-unwrapped.meta;
}
