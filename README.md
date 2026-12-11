# dotfiles

| Repo path       | Linked to                                         |
|-----------------|---------------------------------------------------|
| `kitty/`        | `~/.config/kitty`                                 |
| `nvim/`         | `~/.config/nvim`                                  |
| `bash/`         | `~/.bashrc`, `~/.bash_aliases`                    |
| `git/`          | `~/.gitconfig`, `~/.gitignore`, `~/.config/git/ignore` |
| `claude/`       | `~/.claude/CLAUDE.md`, `~/.claude/statusline.sh`, `~/.claude/hooks` |
| `hypr/`         | `~/.config/hypr`                                  |
| `waybar/`       | `~/.config/waybar`                                |
| `anyrun/`       | `~/.config/anyrun`                                |
| `qt6ct/`        | `~/.config/qt6ct`                                 |
| `gtk-3.0/`      | `~/.config/gtk-3.0/settings.ini`                  |
| `icons/`        | `~/.icons/default/index.theme` (cursor fallback)  |

## Install

1. Clone the repo: `git clone <url> ~/dotfiles`.
2. Preview the changes: `~/dotfiles/install.sh --dry-run`.
3. Run the install: `~/dotfiles/install.sh`.
4. Open a new shell.

The script replaces each target with a symlink into this repo.
It moves existing files to `~/.dotfiles-backup/<timestamp>/` first.
You can run it again safely. It skips links that are already correct.

The script also does these steps:

- It asks for the git email for this machine and writes it to `~/.gitconfig.local`, which is not in the repo. Press Enter to keep the default, which is the current email in `~/.gitconfig.local`, the old `~/.gitconfig`, or `DEFAULT_GIT_EMAIL` in `install.sh`.
- It installs `less` with `sudo pacman`, if `less` is not on your `PATH`. Git uses `less` to page `git log` and `git diff`.
- It installs [difftastic](https://github.com/Wilfred/difftastic) (`difft`) to `~/.local/bin` from the latest GitHub release, if `difft` is not on your `PATH`. Git uses `difft` as its diff tool.
- It merges `claude/settings.json` into `~/.claude/settings.json`. Repo values win. Keys that exist only in the local file, such as `autoMode`, are kept. The script backs up the old file first.

## Hyprland rice

The rice uses Hyprland with the Lua config and the Bluloco Dark palette.

### Packages

1. Install the repo packages:
   `sudo pacman -S --needed hyprland waybar mako hyprpaper hyprlock hypridle qt6ct adw-gtk-theme python-numpy python-pillow ttf-0xproto-nerd noto-fonts noto-fonts-emoji hyprshot satty wl-clipboard cliphist sddm`
2. Install the AUR packages:
   `paru -S anyrun bibata-cursor-theme-bin sddm-silent-theme`
3. Run `~/dotfiles/install.sh`.

### Colours

`hypr/colors.lua` is the only source of colours.
`hypr/scripts/apply-colors.py` renders `hypr/templates/` into the colour files for waybar, mako, hyprlock, anyrun, qt6ct, KDE, GTK and SDDM.
The generated files are not in the repo. `install.sh` runs the script.
The script also writes `userChrome.css` and `userContent.css` into the active LibreWolf profile. Turn on `toolkit.legacyUserProfileCustomizations.stylesheets` in `about:config` and restart LibreWolf to use them.

To change colours:

1. Edit `hypr/colors.lua`.
2. Run `~/.config/hypr/scripts/apply-colors.py`.
3. Restart waybar and mako.

### Screenshots

| Keys | Capture |
|---|---|
| Print | Region |
| Shift + Print | Window |
| Ctrl + Print | Active monitor |

Each capture opens in satty. Press Ctrl + C to copy it. Press Ctrl + S to save it to `~/Pictures/Screenshots`.

### Clipboard history

cliphist stores copied text and images. Press Super + Shift + V to pick an entry in anyrun and copy it again.

### Wallpapers

Wallpapers are in `hypr/wallpapers/`. `hypr/hyprpaper.conf` selects one for all monitors.
The login screen uses the same wallpaper. After you change it, run `install.sh` and then the `sudo` commands that it prints.
`hypr/scripts/marble.py --seed <n>` makes a new marbled wallpaper. It takes about one minute.

### Login screen

The SDDM theme lives in system folders, so `install.sh` does not change it.
When the generated SDDM files differ from the installed ones, `install.sh` prints the `sudo` commands to run.

## Machine-specific Claude files

These files are not in the repo:

- `~/.claude/CLAUDE.work.md`: work instructions. `claude/CLAUDE.md` imports it.
- The `autoMode` block in `~/.claude/settings.json`: Claude Code reads it only from that file.
