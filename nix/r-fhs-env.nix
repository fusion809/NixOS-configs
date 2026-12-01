{
  pkgs ? import <nixpkgs> { },
}:

let
  commonPkgs =
    pkgs: with pkgs; [
      R

      # R package compilation tools
      gcc
      gfortran
      gnumake
      binutils
      cmake
      pkg-config
      which
      gnutar
      gzip
      unzip
      git
      pandoc

      # Missing dependencies reported by user
      cargo
      rustc
      zlib
      zlib.dev
      curl
      curl.dev
      libuv
      libuv.dev

      # Common libraries that R packages tend to need
      openssl
      openssl.dev
      libxml2
      libxml2.dev
      fontconfig
      fontconfig.dev
      freetype
      freetype.dev
      harfbuzz
      harfbuzz.dev
      fribidi
      fribidi.dev
      cairo
      cairo.dev
      libpng
      libpng.dev
      libjpeg
      libjpeg.dev
      libtiff
      libtiff.dev
      bzip2
      bzip2.dev
      glib
      glib.dev
      pcre2
      pcre2.dev
      xz
      xz.dev
      icu
      icu.dev
      libx11
      libx11.dev
      libxt
      libxt.dev
      libgit2
      libgit2.dev
      sqlite
      sqlite.dev
      gmp
      gmp.dev
      mpfr
      mpfr.dev
      gsl
      gsl.dev
      unixodbc
      eigen
    ];

  extraBwrapArgs = [
    "--bind-try"
    "/data"
    "/data"
    "--bind-try"
    "/arch"
    "/arch"
  ];

  r-fhs = pkgs.buildFHSEnv {
    name = "R";
    targetPkgs = commonPkgs;
    inherit extraBwrapArgs;
    profile = ''
      export PKG_CONFIG_PATH="/usr/lib/pkgconfig:/usr/share/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
    '';
    runScript = "R";
  };

in
(pkgs.symlinkJoin {
  name = "r-fhs-envs";
  paths = [ r-fhs ];
}).overrideAttrs
  (_: {
    passthru = {
      inherit commonPkgs extraBwrapArgs;
    };
  })
