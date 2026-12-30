{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "*" = {
        serverAliveInterval = 60;
        serverAliveCountMax = 3;
        compression = true;
      };

      confuzer = {
        user = "jane";
        hostname = "drive.confuzer.cloud";
        port = 2230;
        identityFile = "~/.ssh/confuzer";
      };

      refuzer = {
        user = "user";
        hostname = "refuzer.confuzer.cloud";
        port = 2231;
        identityFile = "~/.ssh/confuzer";
      };

      gandalf = {
        user = "gandalf";
        hostname = "drive.confuzer.cloud";
        port = 2232;
        identityFile = "~/.ssh/confuzer";
      };
    };
  };
}
