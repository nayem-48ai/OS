#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

BASE="https://raw.githubusercontent.com/nayem-48ai/OS/main"
TS="$(date +%Y%m%d-%H%M%S)"

CYAN='\033[1;36m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m'

say()  { printf "${CYAN}==>${NC} %s\n" "$*"; }
ok()   { printf "${GREEN}OK${NC}  %s\n" "$*"; }
warn() { printf "${YELLOW}!!${NC}  %s\n" "$*"; }
die()  { printf "${RED}XX${NC}  %s\n" "$*" >&2; exit 1; }

command -v pkg >/dev/null 2>&1 || die "Run this inside Termux (pkg not found)."

say "Updating packages..."
pkg update -y && pkg upgrade -y

say "Installing dependencies..."
pkg install -y zsh git curl figlet ncurses-utils

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    say "Installing Oh My Zsh..."
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    ok "Oh My Zsh already present"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    say "Installing zsh-autosuggestions..."
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
    ok "zsh-autosuggestions already present"
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    say "Installing zsh-syntax-highlighting..."
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
    ok "zsh-syntax-highlighting already present"
fi

say "Backing up existing configs..."
mkdir -p "$HOME/.termux"
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$HOME/.zshrc.bak-$TS"
for f in termux.properties colors.properties font.ttf; do
    [ -f "$HOME/.termux/$f" ] && cp "$HOME/.termux/$f" "$HOME/.termux/$f.bak-$TS"
done

say "Downloading .zshrc, extra keys, colors and font..."
curl -fsSL "$BASE/.zshrc"                        -o "$HOME/.zshrc"
curl -fsSL "$BASE/.termux/termux.properties"     -o "$HOME/.termux/termux.properties"
curl -fsSL "$BASE/.termux/colors.properties"     -o "$HOME/.termux/colors.properties"
curl -fsSL "$BASE/.termux/font.ttf"              -o "$HOME/.termux/font.ttf"
ok "Configs installed"

say "Setting zsh as the default shell..."
chsh -s zsh || warn "Could not set shell automatically, run: chsh -s zsh"

say "Reloading Termux settings..."
termux-reload-settings 2>/dev/null || true

ok "Done. Open a new session or run: zsh"
warn ".zshrc auto-launches 'proot-distro login ubuntu -- opencode'."
warn "Install Ubuntu + OpenCode first (run the Opencode script) or edit ~/.zshrc."
