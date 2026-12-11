# AntonFriberg's Dotfiles

My personal dotfiles managing packages, scripts and configuration on [Ubuntu],
[Debian] and [Arch Linux]. Managed by [Home Manager] utilizing [Nix].

- Color Scheme & Theming: [Nord] unified via [Stylix] (GTK 3/4, `dconf`, cursors, fonts, CLI tools)
- Wallpaper: Glacier photo from [Unsplash] (fetched declaratively via Nix, with a darkened lockscreen variant)
- Window Manager & Shell: [Niri] + [DankMaterialShell]
- Terminal & Shell: [Foot] + [Fish] (with Tide prompt)
- Editor: [Visual Studio Code]
- Document Viewer: [Papers]
- Spotify Client: [Spicetify]

[Ubuntu]: https://ubuntu.com/
[Debian]: https://www.debian.org/
[Arch Linux]: https://archlinux.org/
[Home Manager]: https://github.com/nix-community/home-manager
[Nix]: https://github.com/NixOS/nixpkgs
[Foot]: https://codeberg.org/dnkl/foot
[Fish]: https://fishshell.com/
[Nord]: https://github.com/nordtheme/nord
[Stylix]: https://github.com/nix-community/stylix
[Unsplash]: https://unsplash.com/photos/id_Rjz1bsoI
[Visual Studio Code]: https://github.com/microsoft/vscode
[Niri]: https://github.com/niri-wm/niri
[DankMaterialShell]: https://github.com/AvengeMedia/DankMaterialShell
[Papers]: https://apps.gnome.org/Papers/
[Spicetify]: https://spicetify.app/

## Screenshots

### Simple
![image showing simple layout](docs/simple.webp)

### Busy
![image showing busy layout](docs/busy.webp)

### Spotify
![image showing spotify](docs/spotify.webp)

### VS Code
![image showing Visual Studio Code](docs/vscode.webp)


### Wallpaper
The desktop wallpaper is fetched declaratively in `modules/gui/niri.nix` from
[Unsplash] (also [published on Wikimedia]), and a darkened lockscreen variant
for `swaylock` is generated automatically at build time with ImageMagick.

[published on Wikimedia]: https://commons.wikimedia.org/wiki/File:Icy_glacier_slope_in_Kenai_Fjords_National_Park_%28Unsplash%29.jpg

## Installation & Management

### History

I originally used a simple solution to keep my dotfiles under version control
which I found on the [Atlassian developer blog]. This technique is great since according to comments requires:

> No extra tooling, no symlinks, files are tracked on a version control system,
  you can use different branches for different computers, you can replicate you configuration easily on new installation.

Later, I found [yadm], Yet Another Dotfiles Manager, which embraces
the same underlying idea but adds a user-friendly interface and tooling.

Currently, I am experimenting with a much more advanced setup using
[Home Manager] and [Nix] to not only manage my dotfiles but basically the entire
user environment. This means the package installation, fonts, window managers,
configurations, user services, and much more.

[atlassian developer blog]: https://developer.atlassian.com/blog/2016/02/best-way-to-store-dotfiles-git-bare-repo/
[yadm]: https://github.com/TheLocehiliosan/yadm

### Installation

Install Nix package manager using the [Determinate Nix Installer]

```sh
curl -L https://install.determinate.systems/nix | sh -s -- install
```

Install [Home Manager] and switch to this repo's configuration:

```sh
# Default (work laptop profile: antonfr)
nix run "nixpkgs#home-manager" -- switch --flake github:antonfriberg/dotfiles

# Personal machine profile (excludes Axis/work-specific config)
nix run "nixpkgs#home-manager" -- switch --flake github:antonfriberg/dotfiles#personal
```

That is it. If the system and user is matching any available setup it will
install everything for you.

#### Ubuntu 24.04 LTS Host Prerequisites

Almost everything is managed via Nix, except a few system-level packages that
integrate with host PAM, PolicyKit, or Red Hat IdM/SSSD:

```sh
sudo apt install --no-install-recommends polkit-kde-agent-1 swaylock
# Optional (only on Red Hat IdM / SSSD-joined work machines):
sudo apt install nscd
```

[Determinate Nix Installer]: https://determinate.systems/posts/determinate-nix-installer/

### Secrets Management

Secrets are managed using [sops-nix] and [age]. Encrypted secrets are stored in `secrets/secrets.yaml` in this repository and decrypted at activation to RAM (`~/.config/sops-nix/secrets`), keeping them outside the world-readable `/nix/store`.

#### First-time Setup on a New Machine

1. Ensure the age private key exists on the machine:
   ```sh
   mkdir -p ~/.config/sops/age
   age-keygen -o ~/.config/sops/age/keys.txt
   ```
2. Retrieve the public key:
   ```sh
   age-keygen -y ~/.config/sops/age/keys.txt
   ```
3. Add the public key to `.sops.yaml` under `keys` and `creation_rules`, then re-encrypt existing secrets:
   ```sh
   sops updatekeys secrets/secrets.yaml
   ```

#### Adding or Editing Secrets

1. Open and edit secrets using `sops`:
   ```sh
   sops secrets/secrets.yaml
   ```
   This decrypts the file in your `$EDITOR` and re-encrypts upon saving.
2. If adding a new secret key, declare it in `modules/secrets/default.nix` (shared) or `modules/work/default.nix` (work-only):
   ```nix
   sops.secrets.my_secret_name = {};
   ```
   Or expose it as an environment variable in `sops.templates."secrets.env"`.
3. Apply changes:
   ```fish
   hms  # home-manager switch --flake ~/.config/home-manager
   ```

#### Managing Encrypted Files

Whole files can be committed encrypted and deployed outside `/nix/store` as
runtime-backed, permission-restricted files. The encrypted GitHub Copilot MCP
registry at `secrets/files/github-copilot-mcp.json` is deployed to
`~/.copilot/mcp-config.json` by `sops.secrets.github-copilot-mcp` in
`modules/terminal/ai.nix`.

Edit a binary secret with the Fish `sopsedit` alias:

```fish
sopsedit secrets/files/github-copilot-mcp.json
```

SOPS opens a temporary plaintext file under `$XDG_RUNTIME_DIR`, re-encrypts
the tracked file when you save, and then removes the temporary plaintext.
Disable editor swap and backup files when editing secrets. Declare each file
with `format = "binary"`, an explicit `path`, and restrictive `mode` in its
Home Manager module. Do not use `home.file` for the same target path: that
would place the decrypted content in `/nix/store`.

Dump a binary secret's exact plaintext to standard output with:

```fish
sopscat secrets/files/github-copilot-mcp.json
```

This is suitable for piping to a consumer or `jq`; avoid exposing secret output
in terminal scrollback.

#### Rotating Existing Secrets

1. Edit the secret value:
   ```sh
   sops secrets/secrets.yaml
   ```
2. Apply changes with `hms`.

#### Rotating Keys

1. Generate a new key and update `.sops.yaml` with the new public key (and remove the old public key if retiring).
2. Re-encrypt all secrets with the updated recipient list:
   ```sh
   sops updatekeys secrets/secrets.yaml
   ```
3. Commit the updated `.sops.yaml` and `secrets/secrets.yaml`.

[sops-nix]: https://github.com/Mic92/sops-nix
[age]: https://github.com/FiloSottile/age

### Troubleshooting

- **Unable to start Nix applications due to errors such as `user: unknown userid 11789`**

  This happened on work computers after they were onboarded with Red Hat IdM. I found two possible
  solutions.

  1. Specify path to shared library for libnss for nix program
      ```sh
      $ LD_PRELOAD="/lib/x86_64-linux-gnu/libnss_sss.so.2" <nix program>
      ```
  2. Install Name Service Cache Daemon (nscd)
      ```sh
      # For Debian/Ubuntu
      $ sudo apt install nscd
      ```

- **Unable to start Electron apps such as Chrome, Visual Studio Code, etc from Nix
  on Ubuntu 24 due to sandbox errors?**

  This is due security changes in AppArmor on Ubuntu 24.
  See https://github.com/NixOS/nixpkgs/issues/121694#issuecomment-2159420924

  Current workaround is to disable the restriction. This can be done for the current
  session with the following command.

  ```fish
  echo 0 | sudo tee /proc/sys/kernel/apparmor_restrict_unprivileged_userns
  ```

  Or permanently by editing the file `/etc/sysctl.d/60-apparmor-namespace.conf`

  ```conf
  # Workaround for Electron apps from nixpkgs
  kernel.apparmor_restrict_unprivileged_userns=0
  ```

- **Ubuntu GTK apps (e.g. `evince`, LibreOffice) fail with `Permission denied` reading GTK themes or icons?**

  Ubuntu ships strict AppArmor profiles for some distro-packaged GTK apps
  (such as `/usr/bin/evince` via `/etc/apparmor.d/usr.bin.evince`). Because Home
  Manager and Stylix symlink `~/.config/gtk-{3,4}.0/*`, themes, and icons into
  `/nix/store`, AppArmor blocks those confined host apps from reading them.

  Allow AppArmor-confined GNOME/GTK apps to read Nix store themes and profile
  assets with a drop-in under `/etc/apparmor.d/abstractions/gnome.d/`:

  ```sh
  sudo mkdir -p /etc/apparmor.d/abstractions/gnome.d
  printf '/nix/store/** r,\nowner @{HOME}/.nix-profile/** r,\n' | sudo tee /etc/apparmor.d/abstractions/gnome.d/nix-themes
  sudo systemctl reload apparmor
  ```

- **Different cursor or blurry rendering in Electron apps?**

  This is due to apps running in XWayland instead of native Wayland rendering.
  Starting the application with extra command arguments forces native wayland.

  ```
  --enable-features=UseOzonePlatform
  --enable-features=WaylandWindowDecoration
  --ozone-platform=wayland
  ```

- **Spicetify build fails with exit code 137 (OOM kill)?**

  The `spicetify backup apply` step can peak at ~2.7 GB of memory. When building
  with many parallel jobs (`max-jobs = auto`), combined memory pressure can
  trigger an OOM kill in the build sandbox.

  **Fix:** Limit parallel build jobs in `/etc/nix/nix.custom.conf`:

  ```conf
  max-jobs = 6
  ```

  Then restart the daemon:

  ```fish
  sudo systemctl restart nix-daemon
  ```

  With 30 GB RAM, 6 parallel jobs leaves enough headroom. Adjust based on your
  available system memory.

## Uninstall

This is one of best features of Nix and it extends to Home-Manager as well. To
uninstall we basically only need to do

```bash
$ sudo rm -rf /nix
```

That is it.

However, there will be some stuff left over such as groups, temporary files,
shell profile configurations, and other minor stuff. A better way to uninstall
Nix is to use the Determinate Installer that I recommend you use to install
Nix.

```bash
$ /nix/nix-installer uninstall
Nix uninstall plan (v0.27.0)

Planner: linux

Configured settings:
* nix_build_group_id: 30001

Planned actions:
* Remove upstream Nix daemon service
* Remove the directory `/etc/tmpfiles.d` if no other contents exists
* Unconfigure the shell profiles
* Remove the Nix configuration in `/etc/nix/nix.conf`
* Unset the default Nix profile
* Remove Nix users and group
* Remove the directory tree in `/nix`
* Remove the directory `/nix`


Proceed? ([Y]es/[n]o/[e]xplain):
```

This removes everything **properly**, including all files created in home
catalog by Home Manager! Full cleanup of your configurations and the
applications themselves in a single command!

This works due to how Nix works which Home-Manager utilizes.

Home-Manager does not place any configuration files in your home catalog.
Instead, it creates symlinks which reference generated files on a path unique
to the current iteration of inputs. So if any dependency or configuration
changes the generated files will be placed under a new directory. This makes
it really easy to revert a change by going back to the previous
generation, as seen the [Rollbacks section of the documentation].

So if we look at a generated configuration file.

```bash
$ ls -al
lrwxrwxrwx 1 antonfr antonfr 81 Oct 28 21:40 /home/antonfr/.config/git/config -> /nix/store/x3r12ppqhjgzdv2jx63cjflfc10qjn5b-home-manager-files/.config/git/config
```

We see that the contents are actually under /nix so once /nix is removed with
the uninstaller it also removes all references to /nix. Removing everything
neatly and without issues.

It does not remove local state, cache or temporary files which are unique for
each application and version. This is left up to the user. But this fact
also allows us to do something pretty nifty.

```
# Uninstall everything
$ /nix/nix-installer uninstall
# Reinstall Nix
$ curl -L https://install.determinate.systems/nix | sh -s -- install
# Recreate the entire setup back again
$ nix run "nixpkgs#home-manager" -- switch --flake github:antonfriberg/dotfiles
```

The above makes it pretty fool-proof if you ever manage to break Nix or
Home-Manager setup in any way. Simply tear everything down and recreate it.

[Rollbacks section of the documentation]:https://nix-community.github.io/home-manager/index.xhtml#sec-usage-rollbacks
