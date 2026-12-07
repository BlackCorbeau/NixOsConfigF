{
  sops = {
    age.keyFile = "/root/age.key";

    secrets = {
      syncthing_cert = {
        format = "binary";
        sopsFile = ./syncthing_cert.pem;
        owner = "kirill";
        group = "users";
        mode = "0400";
      };
      
      syncthing_key = {
        format = "binary";
        sopsFile = ./syncthing_key.pem;
        owner = "kirill";
        group = "users";
        mode = "0400";
      };
    };
  };
}
