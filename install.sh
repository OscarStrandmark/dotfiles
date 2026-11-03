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

# The archive bundles its own JBR, so no system Java is needed.
# nvim-lspconfig's kotlin_lsp config starts the server as `intellij-server`.
install_kotlin_lsp() {
    local install_dir="$HOME/.local/share/kotlin-lsp"
    local launcher="$BIN_DIR/intellij-server"

    if [ -x "$launcher" ]; then
        echo "ok       kotlin-lsp ($(cat "$install_dir/build.txt" 2>/dev/null || echo unknown))"
        return
    fi

    local suffix
    case "$(uname -m)" in
        x86_64) suffix="" ;;
        aarch64|arm64) suffix="-aarch64" ;;
        *) echo "skip     kotlin-lsp (unsupported architecture: $(uname -m))"; return ;;
    esac

    local version
    version="$(curl -fsSL https://api.github.com/repos/Kotlin/kotlin-lsp/releases/latest \
        | sed -n 's/.*"tag_name": *"kotlin-lsp\/v\([^"]*\)".*/\1/p')"
    if [ -z "$version" ]; then
        echo "skip     kotlin-lsp (could not find the latest release)"
        return
    fi

    local url="https://download.jetbrains.com/language-server/kotlin-server/$version/kotlin-server-$version$suffix.tar.gz"
    echo "install  kotlin-lsp $version -> $install_dir"
    if $DRY_RUN; then
        echo "  [dry-run] curl -fsSL $url | tar -xz --strip-components=1 -C $install_dir"
        echo "  [dry-run] write launcher $launcher"
        return
    fi

    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/kotlin-lsp.tar.gz" "$url"
    local expected
    expected="$(curl -fsSL "$url.sha256" | cut -d' ' -f1)"
    if [ "$(sha256sum "$tmp/kotlin-lsp.tar.gz" | cut -d' ' -f1)" != "$expected" ]; then
        echo "skip     kotlin-lsp (checksum mismatch)"
        rm -rf "$tmp"
        return
    fi

    rm -rf "$install_dir"
    mkdir -p "$install_dir" "$BIN_DIR"
    tar -xzf "$tmp/kotlin-lsp.tar.gz" --strip-components=1 -C "$install_dir"
    rm -rf "$tmp"
    printf '#!/usr/bin/env bash\nexec "%s/bin/intellij-server" "$@"\n' "$install_dir" > "$launcher"
    chmod +x "$launcher"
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

install_difftastic
install_kotlin_lsp

if $BACKED_UP && ! $DRY_RUN; then
    echo
    echo "Old files were backed up to $BACKUP_DIR"
fi
