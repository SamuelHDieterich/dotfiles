{
  # Opens TCP/UDP 1714-1764 for phone discovery and installs kdeconnect-cli
  flake.nixosModules.kdeconnect =
    { pkgs, ... }:
    {
      programs.kdeconnect.enable = true;

      environment.systemPackages = with pkgs; [
        sshfs # Mounts the phone's storage over SFTP
        glib.bin # gdbus, for shell widgets talking to the daemon
      ];
    };

  # Runs the daemon from login so the phone can find this machine; no tray indicator
  flake.homeModules.kdeconnect = {
    services.kdeconnect.enable = true;
  };
}
