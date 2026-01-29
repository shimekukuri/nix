{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Nix store optimization
  nix.settings = {
    auto-optimise-store = true;  # Automatically deduplicate files in /nix/store
    max-jobs = "auto";           # Use all CPU cores for builds
    cores = 0;                   # Use all available cores per job
  };

  # Garbage collection - keeps system clean
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Time zone and locale
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # Hardware acceleration - AMD optimized for 7900 XTX
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      # Mesa's RADV (open-source) is best for RDNA3/7900 XTX gaming
      # No need for amdvlk - it can cause issues
    };

    # Enable redistributable firmware for AMD
    enableRedistributableFirmware = true;

    # AMD CPU microcode updates for 7800X3D
    cpu.amd.updateMicrocode = true;

    bluetooth.enable = true;
    bluetooth.powerOnBoot = true;
  };

  # AMD GPU drivers
  services.xserver.videoDrivers = [ "amdgpu" ];

  # Enable AMD GPU early in boot for faster startup
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Sound
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # SDDM
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # Hyprland - using nixpkgs unstable version
  programs.hyprland = {
    enable = true;
    # No package override - uses pkgs.hyprland from unstable
    xwayland.enable = true;
  };

  # XDG portal for Wayland screen sharing and file picker
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-hyprland
    ];
    config = {
      common = {
        default = [ "gtk" ];
      };
      hyprland = {
        default = [ "hyprland" "gtk" ];
      };
    };
  };

  # User account
  users.users.james = {
    isNormalUser = true;
    description = "James";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" ];
    shell = pkgs.zsh;  # Set zsh as default shell
  };

  # Enable zsh system-wide
  programs.zsh.enable = true;

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports for Source Dedicated Server
  };

  # GameMode for performance optimization
  programs.gamemode.enable = true;

  # System packages (minimal - most go in home-manager)
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    polkit_gnome
  ];

  # Polkit
  security.polkit.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk
    noto-fonts-emoji
    font-awesome
    (nerdfonts.override { fonts = [ "JetBrainsMono" "FiraCode" ]; })
  ];

  services.fwupd.enable = true;

  # NVMe/SSD optimizations
  services.fstrim.enable = true;  # Weekly TRIM for SSD health and performance

  # Filesystem optimizations (add to hardware-configuration.nix)
  # For your root partition, use these mount options:
  # options = [ "noatime" "nodiratime" "discard=async" "commit=60" ];

  # Swappiness - how aggressively to use swap (lower = better for SSDs)
  boot.kernel.sysctl = {
    "vm.swappiness" = 10;           # Low swappiness for SSD longevity
    "vm.vfs_cache_pressure" = 50;   # Keep cache in RAM longer
    "vm.dirty_ratio" = 10;          # Start writing dirty pages at 10%
    "vm.dirty_background_ratio" = 5; # Background writes at 5%
  };

  system.stateVersion = "25.11";
}
