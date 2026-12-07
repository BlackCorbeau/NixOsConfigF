{ config, ... }:

{
  services.syncthing = {
    enable = true;

    # Run Syncthing as the desktop user instead of the dedicated system account.
    user = "kirill";
    group = "users";

    # Synchronized folders live in /home/kirill; Syncthing's identity and
    # configuration are kept separately in ~/.config/syncthing.
    dataDir = "/home/kirill";
    configDir = "/home/kirill/.config/syncthing";

    # Keep a stable device ID across rebuilds and reinstalls.
    cert = config.sops.secrets.syncthing_cert.path;
    key = config.sops.secrets.syncthing_key.path;

    openDefaultPorts = true;
    guiAddress = "127.0.0.1:8384";

    # Devices and folders can initially be paired/created in the Web UI.
    # Preserve these entries instead of deleting them on service start.
    overrideDevices = false;
    overrideFolders = false;
  };

  systemd.tmpfiles.rules = [
    "d /home/kirill/Sync 0750 kirill users -"
  ];
}
