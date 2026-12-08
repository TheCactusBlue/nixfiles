{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ../desktop-base.nix

    ../../options/niri.nix

    ../../drivers/nvidia.nix
    ../../networking/host-block.nix

    # users
    ../../users/hayley/hayley.nix

    ../../fonts.nix
    ../../locale.nix
  ];
  networking.hostName = "academy-city"; # Define your hostname.
  time.timeZone = "America/Los_Angeles";

  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  desktop.niri.outputs = {
    # Main: Dell U5226KW (6144x2560 → 4608x1920 logical at 4/3 scale).
    # Matched by make/model/serial since the NVIDIA connector name can shift.
    # No refresh rate: niri wants it to three decimals, and picks the highest
    # (120Hz) for the resolution when it's omitted.
    "Dell Inc. DELL U5226KW 6DWTNF4" = {
      mode = "6144x2560";
      scale = 1.333333;
      position = {
        x = 0;
        y = 0;
      };
    };
    # Hyte Y70 monitor, rotated into a 682px-wide portrait strip. Too narrow
    # to scroll through, so every column fills it.
    "DP-2" = {
      mode = "2560x682";
      scale = 1;
      transform = "270";
      position = {
        x = 4608;
        y = 0;
      };
      extraConfig = ''
        layout {
            default-column-width { proportion 1.0; }
            preset-column-widths { proportion 1.0; }
            always-center-single-column false
        }
      '';
    };
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };
  environment.systemPackages = with pkgs; [
    bottles
    # niri has no built-in Xwayland; it spawns this on demand for X11 clients
    xwayland-satellite
  ];

  # niri on NVIDIA otherwise holds on to ~1GiB of VRAM: the driver keeps freed
  # buffers in its heap. See the Nvidia page of the niri wiki.
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = "niri";
          };
          profile = "Limit Free Buffer Pool On Wayland Compositors";
        }
      ];
      profiles = [
        {
          name = "Limit Free Buffer Pool On Wayland Compositors";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
          ];
        }
      ];
    };

  programs.zsh.enable = true;
  # Session entry for GDM, portals (gnome + gtk), gnome-keyring
  programs.niri.enable = true;
  security.pam.services.hyprlock = { };
  services.trezord.enable = true;

  # OpenRGB: udev rules + i2c only. The SDK daemon is left off because it
  # claims USB HID devices and blocks GUI writes; uaccess lets the GUI work.
  services.udev.packages = [ pkgs.openrgb ];
  boot.kernelModules = [ "i2c-dev" ];
  hardware.i2c.enable = true;

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;

    # optional Nvidia hardware acceleration
    package = (
      pkgs.obs-studio.override {
        cudaSupport = true;
      }
    );

    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-gstreamer
      obs-vkcapture
    ];
  };
}
