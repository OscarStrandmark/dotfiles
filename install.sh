#!/usr/bin/env bash
#
# Symlink the dotfiles in this repo into $HOME and install required tools.
# Existing files are moved to ~/.dotfiles-backup/<timestamp>/ before linking.
#
# Usage: ./install.sh [--dry-run]

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BIN_DIR="$HOME/.local/bin"
GIT_LOCAL="$HOME/.gitconfig.local"
DEFAULT_GIT_EMAIL="oscar.strandmark1@gmail.com"
DRY_RUN=false
BACKED_UP=false

# repo path -> target path
LINKS=(
    "kitty:.config/kitty"
    "nvim:.config/nvim"
    "bash/.bashrc:.bashrc"
    "bash/.bash_aliases:.bash_aliases"
    "git/.gitconfig:.gitconfig"
    "git/.gitignore:.gitignore"
    "git/ignore:.config/git/ignore"
    "claude/CLAUDE.md:.claude/CLAUDE.md"
    "claude/statusline.sh:.claude/statusline.sh"
    "claude/hooks:.claude/hooks"
    "hypr:.config/hypr"
    "waybar:.config/waybar"
    "anyrun:.config/anyrun"
    "qt6ct:.config/qt6ct"
    "gtk-3.0/settings.ini:.config/gtk-3.0/settings.ini"
    "icons/default/index.theme:.icons/default/index.theme"
)

for arg in "$@"; do
    case "$arg" in
        -n|--dry-run) DRY_RUN=true ;;
        -h|--help) sed -n '3,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown argument: $arg" >&2; exit 1 ;;
    esac
done

run() {
    if $DRY_RUN; then
        echo "  [dry-run] $*"
    else
        "$@"
    fi
}

# Machine-specific git identity lives in ~/.gitconfig.local, which is not in the repo.
# Must run before ~/.gitconfig is replaced, so an existing email can be carried over.
setup_git_local() {
    local current default email
    current="$(git config --file "$GIT_LOCAL" user.email 2>/dev/null || true)"
    default="$current"
    if [ -z "$default" ] && [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
        default="$(git config --file "$HOME/.gitconfig" user.email || true)"
    fi
    default="${default:-$DEFAULT_GIT_EMAIL}"

    email="$default"
    if ! $DRY_RUN && [ -t 0 ]; then
        read -rp "Git email for this machine${default:+ [$default]}: " email
        email="${email:-$default}"
    fi

    if [ -z "$email" ]; then
        echo "skip     ~/.gitconfig.local (no email; set it with: git config --file ~/.gitconfig.local user.email you@example.com)"
        return
    fi
    if [ "$email" = "$current" ]; then
        echo "ok       ~/.gitconfig.local user.email = $email"
        return
    fi

    echo "set      ~/.gitconfig.local user.email = $email"
    run git config --file "$GIT_LOCAL" user.email "$email"
}

# Git pages log and diff output through less.
install_less() {
    if command -v less >/dev/null 2>&1; then
        echo "ok       less"
        return
    fi
    if ! command -v pacman >/dev/null 2>&1; then
        echo "skip     less (no pacman; install it with your package manager)"
        return
    fi
    echo "install  less (sudo pacman)"
    run sudo pacman -S --needed --noconfirm less
}

install_difftastic() {
    if command -v difft >/dev/null 2>&1; then
        echo "ok       difft ($(difft --version | head -1))"
        return
    fi

    local arch
    case "$(uname -m)" in
        x86_64) arch="x86_64" ;;
        aarch64|arm64) arch="aarch64" ;;
        *) echo "skip     difft (unsupported architecture: $(uname -m))"; return ;;
    esac

    local tag
    tag="$(curl -fsSL https://api.github.com/repos/Wilfred/difftastic/releases/latest \
        | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p')"
    if [ -z "$tag" ]; then
        echo "skip     difft (could not find the latest release)"
        return
    fi

    local url="https://github.com/Wilfred/difftastic/releases/download/$tag/difft-$tag-$arch-unknown-linux-gnu.tar.gz"
    echo "install  difft $tag -> $BIN_DIR/difft"
    if $DRY_RUN; then
        echo "  [dry-run] curl -fsSL $url | tar -xz -C $BIN_DIR difft"
        return
    fi
    mkdir -p "$BIN_DIR"
    curl -fsSL "$url" | tar -xz -C "$BIN_DIR" difft
    chmod +x "$BIN_DIR/difft"
}

# ~/.claude/settings.json is not linked: Claude Code rewrites it, and machine-specific keys
# such as autoMode (only read from this file) must stay out of the repo.
# Repo values win; keys that exist only in the local file are kept.
merge_claude_settings() {
    local src="$DOTFILES/claude/settings.json"
    local dest="$HOME/.claude/settings.json"

    if [ ! -f "$dest" ]; then
        echo "copy     ~/.claude/settings.json"
        run mkdir -p "$(dirname "$dest")"
        run cp "$src" "$dest"
        return
    fi

    local merged
    merged="$(jq -s '.[0] * .[1]' "$dest" "$src")"
    if [ "$merged" = "$(jq . "$dest")" ]; then
        echo "ok       ~/.claude/settings.json"
        return
    fi

    echo "merge    ~/.claude/settings.json (backup -> ${BACKUP_DIR/#$HOME/\~}/.claude/settings.json)"
    if $DRY_RUN; then
        echo "  [dry-run] jq -s '.[0] * .[1]' $dest $src > $dest"
        return
    fi
    mkdir -p "$BACKUP_DIR/.claude"
    cp "$dest" "$BACKUP_DIR/.claude/settings.json"
    BACKED_UP=true
    printf '%s\n' "$merged" > "$dest"
}

# Colour files for waybar, mako, anyrun, Qt, KDE, GTK and SDDM are generated from
# hypr/colors.lua and are not in the repo.
setup_rice() {
    if [ ! -d "$HOME/Pictures/Screenshots" ]; then
        echo "create   ~/Pictures/Screenshots"
        run mkdir -p "$HOME/Pictures/Screenshots"
    fi

    if command -v python3 >/dev/null 2>&1; then
        echo "generate colour files from hypr/colors.lua"
        run python3 "$DOTFILES/hypr/scripts/apply-colors.py"
    else
        echo "skip     colour files (python3 not found)"
    fi

    if command -v gsettings >/dev/null 2>&1; then
        echo "set      GTK theme, dark preference and cursor"
        run gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
        run gsettings set org.gnome.desktop.interface color-scheme prefer-dark
        run gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Amber
        run gsettings set org.gnome.desktop.interface cursor-size 20
    fi

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        echo "set      Dolphin colour scheme = Bluloco"
        run kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme Bluloco
    fi

    check_sddm_theme
}

# The login screen lives in system folders, so the script only prints the sudo commands.
check_sddm_theme() {
    local theme="/usr/share/sddm/themes/silent"
    local gen="$HOME/.config/hypr/generated"
    local wallpaper
    wallpaper="$(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' "$DOTFILES/hypr/hyprpaper.conf" | head -1)"
    wallpaper="$(basename "$wallpaper")"
    if [ ! -d "$theme" ]; then
        echo "skip     SDDM theme (sddm-silent-theme not installed)"
        return
    fi
    if cmp -s "$gen/sddm-bluloco.conf" "$theme/configs/default.conf.user" \
        && cmp -s "$DOTFILES/hypr/wallpapers/$wallpaper" "$theme/backgrounds/$wallpaper" \
        && cmp -s "$gen/sddm-theme.conf" /etc/sddm.conf.d/theme.conf; then
        echo "ok       SDDM theme"
        return
    fi
    echo "todo     SDDM theme is out of date. Run:"
    echo "           sudo cp $gen/sddm-bluloco.conf $theme/configs/default.conf.user"
    echo "           sudo cp $DOTFILES/hypr/wallpapers/$wallpaper $theme/backgrounds/$wallpaper"
    echo "           sudo install -Dm644 $gen/sddm-theme.conf /etc/sddm.conf.d/theme.conf"
}

link() {
    local src="$DOTFILES/$1"
    local dest="$HOME/$2"

    if [ ! -e "$src" ]; then
        echo "skip     ~/$2 (missing in repo: $1)"
        return
    fi

    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        echo "ok       ~/$2"
        return
    fi

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "backup   ~/$2 -> ${BACKUP_DIR/#$HOME/\~}/$2"
        run mkdir -p "$(dirname "$BACKUP_DIR/$2")"
        run mv "$dest" "$BACKUP_DIR/$2"
        BACKED_UP=true
    fi

    echo "link     ~/$2 -> $src"
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
}

setup_git_local

for entry in "${LINKS[@]}"; do
    link "${entry%%:*}" "${entry#*:}"
done

merge_claude_settings

setup_rice

install_less

install_difftastic

if $BACKED_UP && ! $DRY_RUN; then
    echo
    echo "Old files were backed up to $BACKUP_DIR"
fi
