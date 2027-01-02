# NixCfg

## Initial Setup

Start with a fresh install of [NixOS](https://nixos.org/download/#nixos) (Graphical, 64-bit Intel/AMD)

```bash
nix-shell -p git --command 'git clone https://codeberg.org/epjane/nixcfg ~/git/epjane/nixcfg'
#look in /etc/nixos/configuration.nix for stateVersion and boot.initrd.luks.devices
#change stateVersion in flake.nix to match
#change boot.initrd.luks.devices in hosts/f12/configuration.nix to match
cp /etc/nixos/hardware-configuration.nix ~/git/epjane/nixcfg/hosts/f12/hardware-configuration.nix
sudo nixos-rebuild switch --flake ~/git/epjane/nixcfg
```

## Manual Setup

The above installs most things, but some software stil requires manual configuration, such as GUI configs and secrets.

### signal-desktop

scan the QR code with phone and log in

### nextcloud-client

log in
set sync dir to ~/nextcloud (instead of ~/Nextcloud)
settings -> general -> launch on system startup
settings -> advanced -> move removed files to trash

### saber

log in with nextcloud

### firefox

duckduckgo
disable telemetry
side tabs
adnauseam

### ssh

```bash
ssh-keygen -f ~/.ssh/confuzer
ssh-copy-id -i ~/.ssh/confuzer.pub confuzer
ssh-copy-id -i ~/.ssh/confuzer.pub refuzer

ssh-keygen -f ~/.ssh/git
```

Copy the `git.pub` key to Codeberg, Sourcehut, and Github.

### gpg key

```bash
gpg --import secret-key.asc
gpg --edit-key jane@vandymail.com
> trust
choose 5 = I trust ultimately
> save
go to https://keyoxide.org/78B26686BE1E4EBADA12C2FB26661099501A7F7D
download the key
gpg --import ~/Downloads/78B26686BE1E4EBADA12C2FB26661099501A7F7D.asc
(optional) see keyoxide proofs locally:
gpg --edit-key jane@vandymail.com
> list
> uid 1
> showpref
```

### Steam

Settings -> Notifications -> disable everything in "There's a major sale"
Settings -> Interface -> disable "Notify me about additions or changes to my games, new releases, and upcoming releases"

### refuzer

Run the following, replacing the x's with random numbers,
and subscribe to the same topics on the NTFY mobile app.

```bash
sudo install -m 0600 /dev/null /etc/ntfy.env
sudo sh -c 'umask 077; cat > /etc/ntfy.env' <<'EOF'
SMART_NTFY_TOPIC=refuzer-smart-xxxxxxxx
ZFS_NTFY_TOPIC=refuzer-zfs-xxxxxxxx
PORTFWD_NTFY_TOPIC=refuzer-portfwd-xxxxxxxx
EOF
```

## Upgrade

### Migrate to Flakes

<https://phip1611.de/blog/migrate-stock-nixos-configuration-to-flake/>

```bash
cd ~/git/epjane/nixcfg
nix flake init --extra-experimental-features nix-command --extra-experimental-features flakes
#edit flake.nix (not shown here because it's in the repo)
nix flake update --extra-experimental-features nix-command --extra-experimental-features flakes
sudo nixos-rebuild switch --flake ~/git/epjane/nixcfg
sudo nix-channel --remove nixos
sudo rm /etc/nixos -rf
rm ~/.config/home-manager/ -rf
```

Add `nix.settings.experimental-features = "nix-command flakes";` to configuration.nix

Now home-manager rebuilds are managed as part of the flake rebuild, and configured to share nixpkgs with the system.

### 26.05 to 26.11

In `flake.nix`, change this:

```nix
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
```

to this:

```nix
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
```

Then run `rb`, which is aliased to `sudo nixos-rebuild switch --flake /home/user/git/epjane/nixcfg/`.

### Bumping stateVersion

The stateVersion can (and should) be bumped when reinstalling, but it can also be bumped if you verify
that it causes no changes. First make sure there are no pending git changes. Before editing the value, run
`nix build ".#nixosConfigurations.f12.config.system.build.toplevel" --no-link --print-out-paths > /tmp/old`

Then edit the stateVersion (don't commit to git yet) and run
`nix build ".#nixosConfigurations.f12.config.system.build.toplevel" --no-link --print-out-paths > /tmp/new`

To verify that the change was inert:
`diff <(cat /tmp/old) <(cat /tmp/new) && echo "IDENTICAL PATH -> inert"`

If they are not the same, it is safest to not bump the version, but you can investigate with:

```sh
nix-shell -p nix-diff --command 'nix-diff "$(cat /tmp/old)" "$(cat /tmp/new)"'
diff -r "$(cat /tmp/old)/etc" "$(cat /tmp/new)/etc" #empty diff means generated service configs are unchanged
```
