# dotfiles

| Repo path       | Linked to                                         |
|-----------------|---------------------------------------------------|
| `kitty/`        | `~/.config/kitty`                                 |
| `nvim/`         | `~/.config/nvim`                                  |
| `bash/`         | `~/.bashrc`, `~/.bash_aliases`                    |
| `git/`          | `~/.gitconfig`, `~/.gitignore`, `~/.config/git/ignore` |
| `claude/`       | `~/.claude/CLAUDE.md`, `~/.claude/statusline.sh`, `~/.claude/hooks` |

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
- It installs [difftastic](https://github.com/Wilfred/difftastic) (`difft`) to `~/.local/bin` from the latest GitHub release, if `difft` is not on your `PATH`. Git uses `difft` as its diff tool.
- It merges `claude/settings.json` into `~/.claude/settings.json`. Repo values win. Keys that exist only in the local file, such as `autoMode`, are kept. The script backs up the old file first.

## Machine-specific Claude files

These files are not in the repo:

- `~/.claude/CLAUDE.work.md`: work instructions. `claude/CLAUDE.md` imports it.
- The `autoMode` block in `~/.claude/settings.json`: Claude Code reads it only from that file.
