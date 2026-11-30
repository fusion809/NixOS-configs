{
  pkgs ? import <nixpkgs> { },
  x11Pkgs ? pkgs,
}:

pkgs.buildFHSEnv {
  name = "ds-fhs-env";

  # -----------------------------------------------------------------
  # Packages that will be present inside the sandbox
  # -----------------------------------------------------------------
  targetPkgs =
    pkgs:
    let
      # DSV itself requires the 25.05 package set for Qt 5.  Its X11 package
      # set is deprecated, so take these ABI-compatible runtime libraries from
      # the current package set instead.
      x = {
        x11 = x11Pkgs.libx11;
        xext = x11Pkgs.libxext;
        xrender = x11Pkgs.libxrender;
        xtst = x11Pkgs.libxtst;
        xi = x11Pkgs.libxi;
        xmu = x11Pkgs.libxmu;
        xpm = x11Pkgs.libxpm;
        xau = x11Pkgs.libxau;
        xdmcp = x11Pkgs.libxdmcp;
        xfixes = x11Pkgs.libxfixes;
        xdamage = x11Pkgs.libxdamage;
        xinerama = x11Pkgs.libxinerama;
        xxf86vm = x11Pkgs.libxxf86vm;
        sm = x11Pkgs.libsm;
        ice = x11Pkgs.libice;
        xrandr = x11Pkgs.libxrandr;
        xcursor = x11Pkgs.libxcursor;
        xcomposite = x11Pkgs.libxcomposite;
        xcb = x11Pkgs.libxcb;
        xcb-util = x11Pkgs."libxcb-util";
        xcb-image = x11Pkgs."libxcb-image";
        xcb-keysyms = x11Pkgs."libxcb-keysyms";
        xcb-render-util = x11Pkgs."libxcb-render-util";
        xcb-wm = x11Pkgs."libxcb-wm";
        xshmfence = x11Pkgs.libxshmfence;
      };
    in
    with pkgs; [
      # Core utilities
      glibc
      # Core utilities and libraries
      coreutils
      gawk
      gnugrep
      gnused
      findutils
      which
      file

      # Shell
      bash

      # X11 & graphics libraries
      x.x11
      x.xext
      x.xrender
      x.xtst
      x.xi
      x.xmu
      x.xpm
      x.xau
      x.xdmcp
      x.xfixes
      x.xdamage
      x.xinerama
      x.xxf86vm
      x.sm
      x.ice
      x.xrandr
      x.xcursor
      x.xcomposite
      x.xcb
      x.xcb-util
      x.xcb-image
      x.xcb-keysyms
      x.xcb-render-util
      x.xcb-wm

      # OpenGL and GPU acceleration
      libglvnd
      libGLU
      mesa
      libgbm
      libdrm
      qt5.qtbase # already present, but also add:
      qt5.qtx11extras
      qt5.qtwebengine # Explicitly add WebEngine
      # libglvnd-glx  # removed – not a separate package in nixpkgs
      x.xshmfence
      x.xrandr
      x.xrender
      x.xfixes

      # Basic libraries
      glib
      glibc
      zlib
      fontconfig
      freetype
      cairo
      expat
      dbus
      systemd # Provides libudev.so.0

      # Network libraries
      curl
      openssl

      # Additional libraries from your nix‑ld config
      alsa-lib
      audit
      libtiff
      e2fsprogs
      gd
      keyutils
      krb5
      libdrm
      libgcc
      bzip2
      libjpeg_turbo
      libnsl
      libpcap
      libpng
      libselinux
      libxcrypt-legacy # Added by instruction
      libsepol
      tcsh
      pam_krb5
      pam_p11
      libxcrypt-legacy # Added by instruction

      # **NEW – libxcrypt (provides libcrypt.so.1)**
      libxcrypt

      # Additional runtime dependencies
      stdenv.cc.cc.lib
      libxkbcommon
      nspr
      nss
      cups
      zstd

      # Graphics & Hardware
      numactl
      mesa-demos
      vulkan-loader
      libglvnd

      # Additional libraries for Discovery Studio
      gcc-unwrapped.lib # Provides libstdc++.so.6, libgcc_s.so.1, etc.
      boost
      xercesc
      libxslt

      # Additional debugging and support libraries
      libunwind
      libatomic_ops

      # XDG utilities for file associations
      xdg-utils
      shared-mime-info

      # Additional libraries for WebEngine and graphics
      pango
      gdk-pixbuf
    ];

  # -----------------------------------------------------------------
  # Environment that will be sourced when you enter the sandbox
  # -----------------------------------------------------------------
  extraMounts = [
    {
      source = "/dev/dri";
      target = "/dev/dri";
      isReadOnly = false;
    }
  ];

  profile = ''
    # Prioritize bundled libraries (Qt, etc.) over system ones to avoid ABI conflicts
    export LD_LIBRARY_PATH=$HOME/BIOVIA/DiscoveryStudio2025/lib:$out/lib:$out/lib64:/lib:/lib64:/usr/lib:/usr/lib64:$LD_LIBRARY_PATH

    # Point Qt to the bundled plugins
    export QT_PLUGIN_PATH=$HOME/BIOVIA/DiscoveryStudio2025/lib
    unset QT_QPA_PLATFORM_PLUGIN_PATH

    # Force X11 backend (more stable for proprietary apps)
    export QT_QPA_PLATFORM=xcb
    export XDG_SESSION_TYPE=x11

    # Graphics Configuration
    # Try to use hardware rendering by default
    export LIBGL_ALWAYS_SOFTWARE=0

    # Disable indirect rendering (unless needed for forwarding) to prefer direct hardware access
    export LIBGL_ALWAYS_INDIRECT=0

    # Qt/WebEngine Flags
    export QTWEBENGINE_DISABLE_SANDBOX=1
    # Removed --use-software-gl-implementation to try hardware first
    export QTWEBENGINE_CHROMIUM_FLAGS="--disable-gpu-compositing --disable-web-security --disable-extensions --disable-plugins --disable-client-side-phishing-detection"

    export QT_XCB_GL_INTEGRATION=xcb_glx
    export QTWEBENGINE_PROCESS_MODEL=SingleProcess

    # Discovery Studio helpers
    export BIOVIA_HOME=$HOME/BIOVIA/DiscoveryStudio2025
    export BIOVIA_LIC_PACK_DIR=$HOME/BIOVIA/BIOVIA_LicensePack
  '';

  # -----------------------------------------------------------------
  # Create /bin/csh symlink (needed by the license scripts)
  # -----------------------------------------------------------------
  extraInstallCommands = ''
    ln -sf ${pkgs.tcsh}/bin/tcsh $out/bin/csh
  '';
}
