# Customize Termux

A ready-to-use backup of my Termux look-and-feel: Zsh prompt, extra keys, colors and font.

## What is included

| File | Purpose |
|------|---------|
| `.zshrc` | Oh My Zsh + `zsh-autosuggestions` + `zsh-syntax-highlighting`, a cyberpunk/OLED dashboard, and shortcuts (`ip`, `ai`, `Ubuntu`, `opencode`). |
| `.termux/termux.properties` | Extra key row (ESC, TAB, arrows, PGUP/PGDN, CTRL/ALT/SHIFT, clear, enter). |
| `.termux/colors.properties` | Iceberg color scheme for an OLED-dark terminal. |
| `.termux/font.ttf` | Custom Termux font. |

## One-command install

```bash
pkg install -y curl && bash -c "$(curl -fsSL https://raw.githubusercontent.com/nayem-48ai/OS/main/customize-termux.sh)"
```

The script updates Termux, installs `zsh git curl figlet ncurses-utils`, sets up Oh My Zsh and both plugins, backs up your old configs (`.bak-<timestamp>`), then installs `.zshrc`, extra keys, colors and font, and reloads Termux.

## Manual install

```bash
pkg update -y && pkg install -y zsh git curl figlet ncurses-utils
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

mkdir -p ~/.termux
curl -fsSL https://raw.githubusercontent.com/nayem-48ai/OS/main/.zshrc -o ~/.zshrc
curl -fsSL https://raw.githubusercontent.com/nayem-48ai/OS/main/.termux/termux.properties -o ~/.termux/termux.properties
curl -fsSL https://raw.githubusercontent.com/nayem-48ai/OS/main/.termux/colors.properties -o ~/.termux/colors.properties
curl -fsSL https://raw.githubusercontent.com/nayem-48ai/OS/main/.termux/font.ttf -o ~/.termux/font.ttf

chsh -s zsh
termux-reload-settings
```

Then start a new session with:

```bash
zsh
```

## Extra keys layout

```
Row 1: ESC   DRAWER  TAB   HOME  PGUP  KEYBOARD  UP    CLEAR  ENTER
Row 2: CTRL  ALT     SHIFT END   PGDN  LEFT      DOWN  RIGHT  /
```

Edit `~/.termux/termux.properties` and run `termux-reload-settings` to apply changes.

## Good to know

- `.zshrc` tries to launch `proot-distro login ubuntu -- opencode` on the first session. Install Ubuntu + OpenCode first (run the `Opencode` script), or remove that block from `~/.zshrc`.
- `ip` shows local + public IP, `ai` / `opencode` open OpenCode in Ubuntu, `Ubuntu` opens the Ubuntu shell.
- The dashboard uses `figlet` for the banner, so `figlet` must be installed.
- A backup of any replaced file is saved as `<file>.bak-<timestamp>` before overwriting.
