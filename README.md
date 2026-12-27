# Packarch-Update (fork of [Cachy-Update](https://github.com/CachyOS/cachy-update), itself a fork of [Arch-Update](https://github.com/Antiz96/arch-update))

<p align="center">
  <img width="460" height="300" src="https://github.com/user-attachments/assets/5782bd11-084a-4ca3-b599-1c322ee11b84">
</p>

## Table of contents

- [Description](#description)
- [Installation](#installation)
- [Usage](#usage)
- [Documentation](#documentation)
- [Tips & tricks and troubleshooting](#tips--tricks-and-troubleshooting)
- [Reproduce the pre-compiled tray binary from source](#reproduce-the-pre-compiled-tray-binary-from-source)
- [Contributing](#contributing)
- [License](#license)

## Description

An interactive update notifier & applier for Packarch that assists you with important pre / post update tasks.  
Includes a systray applet for an easy integration with any desktop / graphical environment.

Packarch-Update is designed to follow usual system maintenance steps, as [described in the Arch Wiki](https://wiki.archlinux.org/title/System_maintenance).

Features:

- Automatic check and listing of available updates.
- Optional check for recent Arch Linux news before updating (`ShowNews` option, disabled by default) and `--news` to display them.
- Check for orphan packages (and removes them if there are, without confirmation unless the `AskCleanup` option is set).
- Check for old & uninstalled packages in cache (and removes them if there are, without confirmation unless the `AskCleanup` option is set).
- Check for pacnew & pacsave files (and offers to process them if there are).
- Check for pending kernel update requiring a reboot (and offers to do so if there's one).
- Check for services requiring a post upgrade restart (and offers to do so if there are).
- Support for `sudo`, `sudo-rs`, `doas` & `run0`.
- Extensive CLI.

Optional support for:

- AUR packages (via `yay`, `paru` or `pikaur`).
- Flatpak packages (via `flatpak`).
- Desktop notifications (via `libnotify`).
- Check for ALHP build queue or outdated mirrors (via `alhp-utils`).

## Installation

### From Repo

Install the `packarch-update` package from the Packarch repository (also check the list of optional dependencies for anything you may want or need):

```bash
sudo pacman -S packarch-update
```

### From Source

Install required runtime dependencies:

```bash
sudo pacman -S --needed bash python systemd pacman pacman-contrib archlinux-contrib glibc libgcc curl fakeroot htmlq diffutils hicolor-icon-theme glib2 xdg-utils util-linux
```

Additional optional dependencies you might want or need:

- [yay](https://aur.archlinux.org/packages/yay): AUR Packages support (used first when several AUR helpers are installed)
- [paru](https://aur.archlinux.org/packages/paru): AUR Packages support
- [pikaur](https://aur.archlinux.org/packages/pikaur): AUR Packages support
- [flatpak](https://archlinux.org/packages/extra/x86_64/flatpak/): Flatpak Packages support
- [libnotify](https://archlinux.org/packages/extra/x86_64/libnotify/): Desktop notifications support on new available updates (see <https://wiki.archlinux.org/title/Desktop_notifications>)
- [alhp-utils](https://aur.archlinux.org/packages/alhp-utils): Check for ALHP build queue or outdated mirrors
- [vim](https://archlinux.org/packages/extra/x86_64/vim/): Default diff program for pacdiff
- [neovim](https://archlinux.org/packages/extra/x86_64/neovim/): Default diff program for pacdiff if `EDITOR=nvim`
- [sudo](https://archlinux.org/packages/core/x86_64/sudo/): Privilege elevation
- [sudo-rs](https://archlinux.org/packages/extra/x86_64/sudo-rs/): Privilege elevation
- [opendoas](https://archlinux.org/packages/extra/x86_64/opendoas/): Privilege elevation

Install required build and test dependencies:

```bash
sudo pacman -S --asdeps make scdoc bats cargo pkgconf
```

Download the archive of the [latest tag](https://github.com/packarch/packarch-update/tags) and extract it (alternatively, you can clone this repository with `git`).

To build and install `packarch-update`, go into the extracted / cloned directory and run the following commands:

```bash
make # You can optionally pass the `WITH_TRAY=false` argument to not build the systray applet
make test
sudo make install # You can optionally pass the `WITH_TRAY=false` argument to not install the systray applet
```

Once the installation is complete, you may optionally clean up the directory of files generated during installation by running the following command:

```bash
make clean
```

To uninstall `packarch-update`, go into the extracted / cloned directory and run the following command:

```bash
sudo make uninstall
```

## Usage

For desktop machines, the usage consist of starting [the systray applet](#the-systray-applet) and enabling [the automated update checks](#the-automated-update-checks).  
For headless machines, `Packarch-Update` includes an extensive CLI.

### The systray applet

To start the systray applet and enable it automatically at boot, run the following command (preferred method for most environments, uses [XDG Autostart](https://wiki.archlinux.org/title/XDG_Autostart)):

```bash
packarch-update --tray --enable
```

In case your graphical environment doesn't support XDG Autostart, add the following command your environment auto-start method instead:

*Note that the small startup delay in the form of the `sleep 3` command may not always be required but acts as a useful trick to avoid eventual [race condition](https://en.wikipedia.org/wiki/Race_condition) issues which may lead to the systray applet unexpectedly not starting at boot. I therefore recommend its usage as a safety measure (this small delay is already applied by default with the XDG Autostart / `packarch-update --tray --enable` method).*

```bash
sleep 3 && packarch-update --tray
```

The systray icon dynamically changes to indicate the current state of your system ('up to date' or 'updates available'). When clicked, it launches `packarch-update` in a terminal window via the [packarch-update.desktop](https://github.com/Antiz96/arch-update/blob/main/res/desktop/arch-update.desktop) file.  
The systray applet menu shows further information (like the list of pending updates, time of the last and next checks, ...) and allows to trigger specific actions (like running Packarch-Update, check for updates, ...). See [screenshots](#screenshots) for more details.

**Notes:**

- If clicking the systray applet does nothing, please read [this chapter](#run-packarch-update-in-a-specific-terminal-emulator).
- GNOME shell does not support systray icons natively, GNOME users need to install the ["AppIndicator and KStatusNotifierItem Support" extension](https://extensions.gnome.org/extension/615/appindicator-support/) for the systray applet to work.

### The automated update checks

To enable automated and periodic checks for available updates, run the following command:

```bash
packarch-update --check --enable
```

By default, a check is performed **at boot and then once every 10 minutes**. The check cycle can be customized, see [this chapter](#modify-the-check-cycle).

### Screenshots

Once started, the systray applet appears in the systray area of your panel.  
It is the first icon on the left in the screenshot below (note that there are [different color variants available](res/icons/README.md) for it):

![icon](https://github.com/user-attachments/assets/ec5f4ab7-7eb0-4c41-8b2b-9983e789d516)

With [the automated update checks](#the-automated-update-checks) enabled, checks for updates are automatically and periodically performed, but you can manually trigger one from the systray applet icon by right-clicking it and then clicking on the `Check for updates` menu entry. You can also see timestamps report for the last and next update checks:

![check_for_updates](https://github.com/user-attachments/assets/4b73946d-f9f5-4be6-87b8-42112fca642d)

If there are new available updates, the systray icon shows a red circle and a desktop notification indicating the number of available updates is sent. You can directly run Packarch-Update from it or close / dismiss it thanks to the related click actions:

![notif](https://github.com/user-attachments/assets/d96b1831-fc11-4343-9f81-eee2a906961b)

You can see the list of available updates from the menu by right-clicking the systray icon.  
A dropdown menu displaying the number and the list of pending updates is dynamically created for each sources that have some (Packages, AUR, Flatpak).  
A "All" dropdown menu gathering the number and the list of pending updates for all sources is dynamically created if at least 2 different sources have pending updates:

*Clicking on the entry for a package opens the upstream project's URL in your web browser (except for Flatpak packages).*

![all](https://github.com/user-attachments/assets/f1a6a6de-ac06-4234-a0a8-e5dd326bb5a0)

![packages](https://github.com/user-attachments/assets/f94dfe9f-95b1-46fc-a5fe-fbc8adc704ad)

![aur](https://github.com/user-attachments/assets/cf9cd829-fc97-4a05-9a6a-f5cba1649e29)

When the systray icon is left-clicked, `packarch-update` is run in a terminal window (alternatively, you can click the "*X* update(s) available" entry or the dedicated "Run Packarch-Update" one from the right-click menu):

![run](https://github.com/user-attachments/assets/874e4f9e-4498-41bf-b257-1e5ecb782377)

With the `ShowNews` option (disabled by default), if at least one Arch Linux news has been published since the last run, `Packarch-Update` will offer you to read the latest Arch Linux news directly from the terminal window.  
The news published since the last run are tagged as `[NEW]`:

![news](https://github.com/user-attachments/assets/42472294-ce87-4d86-87fc-3adb0f6f3e9e)

Without this option, or if no news has been published since the last run, `Packarch-Update` directly asks for your confirmation to proceed with update.

From there, just let `Packarch-Update` guide you through the various steps required for a complete and proper update of your system! :smile:

Certain options can be enabled, disabled or modified via the `packarch-update.conf` configuration file. See the [packarch-update.conf(5) man page](https://raw.githubusercontent.com/packarch/packarch-update/refs/heads/main/doc/man/packarch-update.conf.5.scd) for more details.

## Documentation

### packarch-update

See `packarch-update --help` and the [packarch-update(1) man page](https://raw.githubusercontent.com/packarch/packarch-update/refs/heads/main/doc/man/packarch-update.1.scd).

### packarch-update configuration file

See the [packarch-update.conf(5) man page](https://raw.githubusercontent.com/packarch/packarch-update/refs/heads/main/doc/man/packarch-update.conf.5.scd).

## Tips & tricks and troubleshooting

### Modify the check cycle

If you enabled [the automated update checks](#the-automated-update-checks), a check for available updates is automatically launched at boot and then once every 10 minutes.

To change this interval, pick a value in the "Check frequency" sub-menu of the systray applet, run `packarch-update --interval [Val]` (e.g. `packarch-update --interval 4h`) or set the `CheckInterval` option in the `packarch-update.conf` configuration file (see `packarch-update --edit-config`). For instance, to check for new updates every 4 hours instead:

```text
CheckInterval=4h
```

Valid units are `min` for minutes, `h` for hours and `d` for days.

Packarch-Update applies the option through a systemd drop-in (`~/.config/systemd/user/packarch-update.timer.d/check-interval.conf`), right away when it is set from the systray applet, with `--interval` or with `packarch-update --edit-config`, otherwise at the next update check.

### Rank the mirrors

If the update check times out (a warning says so), a slow mirror is usually the cause: the update is then applied anyway, but it is slow too.

To rank the Arch Linux and CachyOS mirrors by speed and update the mirrorlists in `/etc/pacman.d`, pick "Rank mirrors" in the systray applet menu or run `packarch-update --mirrors` (requires `cachyos-rate-mirrors`).

Packarch stages the ranking in a private mount namespace. For each active CachyOS mirrorlist (standard, v3 or v4), it tries up to five servers in order. The first usable HTTPS server must provide a matching database and signature for **every** enabled repository on that list. Verification uses `pacman-key --verify`. Failed candidates before that server are commented out until the next ranking. If a list has no verified candidate, the ranking is discarded. Changed lists are backed up with the `-backup` suffix.

The same check applies to the scheduled `cachyos-rate-mirrors.service` through a systemd drop-in and to the Rank mirrors button in Packarch Hello 1.2.6 or later. Running the upstream `cachyos-rate-mirrors` command directly bypasses this integration.

### Recover from a CachyOS database signature error

Open Packarch-Update and confirm the proposed mirror check. It tests the current lists without ranking, then runs `pacman -Syyu` with the usual installation prompt and checks for updates again. Background checks never request administrator access. A failed check displays a warning in the tray and keeps the previous results.

For systems unable to fetch this release, the standalone [mirror helper](src/packarch_mirrors.py) also works from a trusted copy of the source tree. It requires Python 3, curl, pacman and util-linux. Run the following from the root of that tree:

```bash
sudo /usr/bin/python3 -I src/packarch_mirrors.py --repair && sudo pacman -Syyu
```

Once installed, the helper is available as `sudo packarch-mirrors --repair`. It only adjusts mirrorlists. The subsequent full system upgrade refreshes pacman's cached databases.

### Run Packarch-Update in a specific terminal emulator

`gio` (used to launch the `packarch-update` terminal application via the `packarch-update.desktop` file when the systray applet is clicked) currently has a default limited list of known terminal emulators.  
As such, if you don't have any of these "known" terminal emulators installed on your system, you might face an issue where clicking the systray applet does nothing (as `gio` couldn't find a terminal emulator from the said list). Incidentally, you might have multiple terminal emulators installed on your system and you may want to force Packarch-Update to use a specific one. In both cases, you can specify which terminal emulator to use.

To do so, install the [xdg-terminal-exec package](https://archlinux.org/packages/?name=xdg-terminal-exec), create the `~/.config/xdg-terminals.list` file and add the name of the `.desktop` file of your terminal emulator of choice in it (e.g. `Alacritty.desktop`).  
See <https://github.com/Vladimir-csp/xdg-terminal-exec?tab=readme-ov-file#configuration> for more details.

## Reproduce the pre-compiled tray binary from source

A pre-compiled binary of the systray applet for the `x86_64 (amd64)` architecture is distributed as a [release asset](https://github.com/Antiz96/arch-update/releases/latest) (`packarch-update-tray-<release_version>-x86_64`).  

The pre-compiled binary can be reproduced from source (in the sense of [reproducible builds](https://reproducible-builds.org)).  
The build environment is created and fully documented via [repro-env](https://github.com/kpcyrd/repro-env), and is tracked in this repository.

To reproduce the pre-compiled binary for a given release, [install repro-env](https://github.com/kpcyrd/repro-env#download) and run the following:

```bash
git clone https://github.com/Antiz96/arch-update.git
cd packarch-update
git checkout <tag> # Where <tag> is the git tag for the targeted release, e.g. "v4.4.0"
repro-env build -- cargo build --release --manifest-path src/tray/Cargo.toml
sha256sum src/tray/target/release/packarch-update-tray
```

Then, compare the `sha256` hash of the built binary to the one of the pre-compiled release binary (which is also recorded in the `packarch-update-tray-<release_version>-x86_64.sha256` file in the release assets). Both hashes should be equal, indicating that the binary has been successfully reproduced.

Each release assets are also cryptographically signed, with the detached signature for each asset distributed as `<asset_name>.asc` (see the [MAINTAINERS.md file](https://github.com/Antiz96/arch-update/blob/main/MAINTAINERS.md) for a list of keys expected to emit signatures).

## Contributing

See the [contributing guidelines](https://github.com/packarch/packarch-update/blob/main/CONTRIBUTING.md).

## License

Packarch-Update is licensed under the [GPL-3.0 license](https://github.com/packarch/packarch-update/blob/main/LICENSE) (or any later version of that license).
