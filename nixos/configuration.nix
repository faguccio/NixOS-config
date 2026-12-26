# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./system-packages.nix
    ./fonts.nix
    ./home
    ./services.nix
    ./scripts.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/efi";
  boot.loader.systemd-boot.xbootldrMountPoint = "/boot";

  boot.loader.systemd-boot.configurationLimit = 10;

  networking.hostName = "Gesicht"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver = {
    xkb.layout = "us";
    xkb.variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.f4g4 = {
    isNormalUser = true;
    description = "Fabio";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "disk"
      "dbus"
      "audio"
      "docker"
      "sound"
      "pulse"
      "adbusers"
      "input"
      "libvirtd"
      "vboxusers"
      "wireshark"
      "plugdev"
      "kvm"
    ];
    packages = with pkgs; [];
  };

  # Enable flakes
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # For sway
  security.polkit.enable = true;

  hardware.graphics.enable = true;

  environment.loginShellInit = ''
    [[ "$(tty)" == /dev/tty1 ]] && sway
  '';

  hardware.bluetooth.enable = true; # enables support for Bluetooth
  hardware.bluetooth.powerOnBoot = true; #
  services.blueman.enable = true;

  # Enable KVM virtualization
  boot.kernelModules = ["kvm" "kvm-intel"];
  virtualisation.libvirtd.enable = true;
  # Use patched Cloud Hypervisor until the stable Nixpkgs pin includes the fix.
  systemd.services.virtchd.path = lib.mkForce [pkgs.unstable.cloud-hypervisor];

  # For garbage colection
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 20d";
    };
    settings = {
      auto-optimise-store = true;
      max-jobs = 2;
      cores = 4;
    };
  };

  programs.nix-ld.enable = true;

  services.udev.extraRules = ''
    # Your rule goes here
    SUBSYSTEM=="usb", ATTR{idVendor}=="2717", ATTR{idProduct}=="ff48", MODE="0666", GROUP="plugdev"
  '';

  ### Power Management
  hardware.intel-gpu-tools.enable = true;
  hardware.graphics.enable32Bit = true;

  # Hibernation: use the empty "nix" partition as swap.
  # Boot with `resume=` pointing at the same partition so the kernel restores
  # the hibernation image before userspace starts.
  boot.resumeDevice = "/dev/disk/by-partuuid/c2b4089d-b132-4cf4-8f25-791c00cca3a4";
  swapDevices = [
    {
      device = "/dev/disk/by-partuuid/c2b4089d-b132-4cf4-8f25-791c00cca3a4";
    }
  ];

  powerManagement = {
    enable = true;
    powertop.enable = true;
    cpuFreqGovernor = "ondemand"; #power, performance, ondemand
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?
}
