# ── সেশন ম্যানেজমেন্ট: প্রথম ট্যাব → উবুন্টু (OpenCode), নতুন ট্যাব → Termux মূল ডিরেক্টরি ──
if [[ -z "$TMUX_OPENCODE_INITIALIZED" ]]; then
    if ! pgrep -f "proot-distro.*ubuntu.*opencode" >/dev/null 2>&1; then
        export TMUX_OPENCODE_INITIALIZED="true"
        exec proot-distro login ubuntu -- opencode
    fi
fi

cd "$HOME"

# ══════════════════════════════════════════════
#  নিচের অংশটি শুধুমাত্র নতুন সেশনগুলোর জন্য (UI ও শর্টকাট)
# ══════════════════════════════════════════════

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"

plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

source "$ZSH/oh-my-zsh.sh"

# ── সাইবারপাংক কালার প্যালেট (OLED ডার্ক) ──
readonly G='\e[38;2;0;255;136m'     # নিওন গ্রিন
readonly C='\e[38;2;0;212;255m'     # সায়ান
readonly M='\e[38;2;255;0;255m'     # ম্যাজেন্টা
readonly Y='\e[38;2;255;215;0m'     # গোল্ড
readonly W='\e[38;2;248;250;252m'   # হোয়াইট
readonly D='\e[38;2;148;163;184m'   # ডিম/মিউটেড
readonly R='\e[38;2;239;68;68m'     # রেড
readonly X='\e[0m'                  # রিসেট
readonly B='\e[1m'                  # বোল্ড

# ── শর্টকাট ──
alias Ubuntu='proot-distro login ubuntu'
alias ai='proot-distro login ubuntu -- opencode'
alias opencode='proot-distro login ubuntu -- opencode'
alias e='exit'
alias c='clear'

# ── কাস্টম স্টার্টআপ ইউআই ──
clear
cols=$(tput cols)

# রিপিটেড স্ট্রিং হেলপার
rep() { printf -v _r '%*s' "$2" ''; _r="${_r// /$1}"; }

# ── টপ HUD বর্ডার ──
rep '━' $((cols - 2))
echo -e "${C}╭${_r}╮${X}"

# ── গ্রেডিয়েন্ট ব্যানার (Tnayem48) ──
bnr=$(figlet -f big "Tnayem48" 2>/dev/null)
if [[ -n "$bnr" ]]; then
    i=0
    while IFS= read -r l; do
        ((i++))
        [[ $i -eq 1 ]] && c=$C
        [[ $i -eq 2 ]] && c=$Y
        [[ $i -eq 3 ]] && c=$G
        [[ $i -eq 4 ]] && c=$M
        [[ $i -gt 4 ]] && c=$C
        printf "${c}%*s${X}\n" $(( (${#l} + cols) / 2 )) "$l"
    done <<< "$bnr"
fi

# ── সেপারেটর ──
rep '─' $((cols - 4))
echo -e "${D}├─${_r}─┤${X}"

# ── ড্যাশবোর্ড ──
dash=""
dw=0  

add_field() {
    local label="$1" color="$2" value="$3"
    if [[ -n "$value" ]]; then
        [[ -n "$dash" ]] && dash+="  " && ((dw+=2))
        dash+="${D}${label}${X} ${color}${value}${X}"
        ((dw += ${#label} + 1 + ${#value}))
    fi
}

# Date & Time
dt=$(date '+%Y-%m-%d  %I:%M %p')
add_field "DATE" "$C" "$dt"

# Storage
stor=$(df -h "$HOME" 2>/dev/null | awk 'END{print $3" / "$2}')
add_field "STORAGE" "$D" "$stor"

# Battery via Termux:API
if command -v termux-battery-status &>/dev/null; then
    bdata=$(termux-battery-status 2>/dev/null)
    bcap=$(echo "$bdata" | python3 -c "import sys,json; print(json.load(sys.stdin)['percentage'])" 2>/dev/null)
    bstat=$(echo "$bdata" | python3 -c "import sys,json; print(json.load(sys.stdin)['status'])" 2>/dev/null)
    if [[ -n "$bcap" ]]; then
        icon=$([[ "$bstat" == "CHARGING" ]] && echo "⚡" || echo "●")
        bat="${icon} ${bcap}%"
        add_field "BATTERY" "$G" "$bat"
    fi
fi

# Uptime
upt=$(awk '{printf "%dh %dm", int($1/3600), int($1%3600/60)}' /proc/uptime 2>/dev/null)
add_field "UPTIME" "$D" "$upt"

# IP detection
if command -v ifconfig &>/dev/null; then
    ip=$(ifconfig wlan0 2>/dev/null | awk '/inet /{print $2}')
fi
[[ -z "$ip" ]] && ip=$(getprop dhcp.wlan0.ipaddress 2>/dev/null)
[[ -z "$ip" ]] && ip=$(getprop dhcp.eth0.ipaddress 2>/dev/null)
add_field "IP" "$D" "$ip"

pad=$(( (cols - dw) / 2 ))
printf '%*s' "$pad" ''
echo -e "$dash"

# ── বটম HUD বর্ডার ──
rep '━' $((cols - 2))
echo -e "${C}╰${_r}╯${X}"

# ── কাস্টম প্রম্পট ──
ZSH_THEME_GIT_PROMPT_PREFIX="%F{#00D4FF}("
ZSH_THEME_GIT_PROMPT_SUFFIX="%F{#00D4FF})"
ZSH_THEME_GIT_PROMPT_DIRTY="%F{#EF4444}✗"
ZSH_THEME_GIT_PROMPT_CLEAN="%F{#22C55E}✔"

PROMPT='%F{#FFD700}%~%f %F{#00D4FF}↳%f '
RPROMPT='%F{#94A3B8}$(git_prompt_info 2>/dev/null)%f'

# ── নেটওয়ার্ক ইনফো কমান্ড (type `ip`) ──
myip() {
    local cols=$(tput cols)
    local _r line
    printf -v _r '%*s' $((cols - 2)) ''
    _r="${_r// /━}"

    echo -e "${C}╭${_r}╮${X}"
    echo
    echo -e "  ${G}◆${X} ${B}${W}LOCAL NETWORKS${X}"
    echo

    if command -v ifconfig &>/dev/null; then
        while IFS= read -r line; do
            if [[ "$line" == *"flags="* ]]; then
                local iface="${line%%:*}"
                [[ "$iface" == "lo" ]] && continue
                printf "    ${C}%-12s${X}" "$iface"
            elif [[ "$line" == *"inet "* ]]; then
                local ipaddr="${line##*inet }"
                echo -e "${G}${ipaddr%% *}${X}"
            fi
        done < <(ifconfig 2>/dev/null)
    fi

    echo
    echo -e "  ${G}◆${X} ${B}${W}PUBLIC IP${X}"
    echo -ne "    "
    pubip=$(curl -s --max-time 3 ifconfig.me 2>/dev/null)
    if [[ -n "$pubip" ]]; then
        echo -e "${M}${pubip}${X}"
    else
        echo -e "${D}no internet${X}"
    fi

    echo
    printf -v _r '%*s' $((cols - 2)) ''
    _r="${_r// /━}"
    echo -e "${C}╰${_r}╯${X}"
}
alias ip='myip'
