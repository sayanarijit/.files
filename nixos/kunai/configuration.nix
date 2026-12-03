# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  imports = [
    # Include the results of the hardware scan.
    /etc/nixos/hardware-configuration.nix
  ];

  networking.hostName = "kunai"; # Define your hostname.

  boot.initrd = {
    secrets."/crypto_keyfile.bin" = null;
    luks.devices."luks-d71fcfff-b646-409a-a955-2a289af65b7d" = {
      device = "/dev/disk/by-uuid/d71fcfff-b646-409a-a955-2a289af65b7d";
      keyFile = "/crypto_keyfile.bin";
    };
  };
  # boot.loader.efi.efiSysMountPoint = "/boot/efi";
  # boot.loader.efi.efiSysMountPoint = "/boot";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home-manager.users.sayanarijit = {
    home.stateVersion = "24.05";
    programs.niri.settings.outputs."eDP-1".scale = 1.0;
  };
}
