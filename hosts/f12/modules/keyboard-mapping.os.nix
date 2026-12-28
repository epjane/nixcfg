{ ... }:

{
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    # options = "rctrl:ends,ralt:home";
  };
  # console.useXkbConfig = true;

  # services.xserver.xkbOptions = [
  # services.xserver.xkbExtraConfig = ''
  #     key <RALT> {        [ Home ] };    # Change Right Alt to Home
  #     key <RCTL> {        [ End ] };     # Change Right Ctrl to End
  #   '';

  #https://unix.stackexchange.com/questions/377600/in-nixos-how-to-remap-caps-lock-to-control/776816#776816
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ];
        settings = {
          main = {
            #when pressed with another key, acts as Ctrl (e.g. Ctrl-C, Ctrl-V)
            #when pressed and released without pressing another key, acts as Esc
            # capslock = "overload(control, esc)";

            #act as just Ctrl for compatibility with minecraft
            capslock = "rightcontrol";

            rightalt = "home";
            rightcontrol = "end";
            # "meta+semicolon" = "command(/toggle-top.sh)";
          };
        };
      };
    };
  };
}
