{ pkgs, ... }:

{
  initrd.systemd.tpm2.enable = false;
  # Use the latest kernel. The overlays.nix already overrides linuxPackages_latest
  # to use the custom NVIDIA 580.126.09 driver (stable_580) which includes patches
  # for kernels up to Linux 7.2. The previous SDDM crash ("Could not start Display
  # server on vt 2") with NVIDIA + newer kernels was caused by missing early KMS /
  # DRM modesetting kernel parameters. These are now set explicitly below.
  kernelPackages = pkgs.linuxPackages_latest;
  # Linux 7.3.x incompatibility with the NVIDIA out-of-tree driver:
  #
  # DEBUG_INFO_BTF_MODULES n — scripts/Makefile.modfinal:52 contains a
  # Unicode curly-quote (U+2018/U+2019) inside an awk command that awk
  # rejects with "invalid char ''' in expression". Disabling BTF for
  # out-of-tree modules skips this step entirely; the in-tree kernel keeps
  # full BTF (used by bpftool, perf, etc.).
  kernelPatches = [
    {
      name = "nvidia-kernel-7-3-compat";
      patch = null;
      extraConfig = ''
        DEBUG_INFO_BTF_MODULES n
      '';
    }
  ];
  loader = {
    timeout = 0;
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
      default = 0;
      extraEntries = builtins.readFile ../grub-extra-entries.cfg;
    };
    efi.canTouchEfiVariables = true;
  };
  kernelParams = [
    "usbcore.autosuspend=-1"
    # Required for NVIDIA + SDDM to start correctly on newer kernels (≥ 6.18).
    # nvidia-drm.modeset=1 enables kernel modesetting (KMS) for the NVIDIA DRM
    # driver, which SDDM/Wayland needs to acquire the display before Xorg starts.
    # nvidia-drm.fbdev=1 provides a /dev/fb0 framebuffer so the initrd console and
    # SDDM's VT switch can proceed even before the NVIDIA driver fully attaches.
    "nvidia-drm.modeset=1"
    "nvidia-drm.fbdev=1"
  ];
  extraModprobeConfig = "options usbhid mousepoll=8";

  kernel.sysctl = {
    "kernel.yama.ptrace_scope" = 0;
    "kernel.core_pattern" = "/dev/null";
  };
}
