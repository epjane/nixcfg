{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;

    signing = {
      format = "openpgp";
      key = "jane@vandymail.com";
      signByDefault = true;
    };

    settings = {
      user.name = "Jane Vandegriff";
      user.email = "jane@vandymail.com";

      gpg.format = "openpgp";

      alias.pushall = "!git remote | xargs -L1 git push --all";

      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };
}
