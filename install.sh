#!/usr/bin/env bash
# Post-install setup: packages + config folders.
# Safe to re-run: installed packages are skipped, existing configs are backed up.
#
# Usage: ./install.sh            (run as your normal user, NOT with sudo)
#        ./install.sh --dry-run      (show what would happen, change nothing)
#        ./install.sh --links-only   (only symlink configs; no packages/sudo)

set -euo pipefail

# ─── Customize here ──────────────────────────────────────────────────────────

# Official repo packages
PACKAGES=(
    git
    base
    base-devel      # needed to build AUR packages
    wezterm
    zoxide
    cmake
    neovim
    keepassxc
    htop
    btop
    hypridle
    hyprlock
    hyprshot
    ttf-fira-code
    ttf-jetbrains-mono-nerd
    ttf-space-mono-nerd
    net-tools
    amd-ucode       # only on amd clients
    bat
    blueman
    bluez
    bluez-utils
    cups
    cups-pk-helper
    docker
    docker-compose
    dunst
    fastfetch
    gopls
    grub-btrfs
    golangci-lint
    gvfs
    net-tools
    network-manager-applet
    obsidian
    otf-font-awesome
    portfolio-performance
    poweralertd
    python-pipx
    signal-desktop
    smartmontools
    tcpdump
    thunar
    thunar-archive-plugin
    thunar-volman
    tumbler
    thunderbird
    nwg-look
    traceroute
    tree
    unzip
    vim
    wget
    wireguard-tools
    qemu-full
    libvirt
    virt-manager
    dnsmasq
    edk2-ovmf
    swtpm
)

# AUR packages (leave empty to skip the AUR helper entirely)
AUR_PACKAGES=(
    zen-browser
    vscodium-bin
    onlyoffice-bin
    hstr-git
    synology-drive
    tokyonight-gtk-theme-git
)

# Folders in this repo's config/ dir to symlink into ~/.config
# Leave empty to copy every folder found in config/
CONFIG_DIRS=(
    dunst
    hypr
    kitty
    waybar
    wezterm
    wofi
    systemd
    mimeapps.list
    opencode
    git
)

# Folders in this repo's config/themes/ symlinked into ~/.local/share/themes
THEME_DIRS=(
    TokyoNight-Night
)

# GTK theme to activate after linking (leave empty to not touch settings)
GTK_THEME_NAME="TokyoNight-Night"

# Files symlinked from the repo root into $HOME, as repo_name:target_name
# (existing targets are backed up)
HOME_FILES=(
    zshrc:.zshrc
    zshrc_alias:.zshrc_alias
    gitconfig:.gitconfig
)


# systemd services to enable (system-wide)
SERVICES=(
    # NetworkManager
    # bluetooth
)

AUR_HELPER="yay"   # or "yay"

# Oh My Zsh
INSTALL_OHMYZSH=true
SET_ZSH_DEFAULT=true    # change login shell to zsh
 
# Extra Oh My Zsh plugins/themes cloned into $ZSH_CUSTOM (name=git-url)
# Remember to also add the plugin name to plugins=(...) in your .zshrc
OMZ_PLUGINS=(
    # "zsh-autosuggestions=https://github.com/zsh-users/zsh-autosuggestions"
    # "zsh-syntax-highlighting=https://github.com/zsh-users/zsh-syntax-highlighting"
)
OMZ_THEMES=(
    # "powerlevel10k=https://github.com/romkatv/powerlevel10k"
)

# ─── End of customization ────────────────────────────────────────────────────
 
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$REPO_DIR/config"
CONFIG_DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
 
DRY_RUN=false
LINKS_ONLY=false
for arg in "$@"; do
    case "$arg" in
        --dry-run)    DRY_RUN=true ;;
        --links-only) LINKS_ONLY=true ;;
        *) echo "Unknown option: $arg" >&2; exit 1 ;;
    esac
done
 
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==> WARNING:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
 
# Run a command, or just print it in dry-run mode
run() {
    if $DRY_RUN; then
        printf '    [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}
 
check_environment() {
    [[ $EUID -eq 0 ]] && die "Run as your normal user, not root (sudo is called where needed)."
    command -v pacman >/dev/null || die "pacman not found - is this Arch?"
    if ! $DRY_RUN; then
        sudo -v || die "sudo access required."
    fi
}
 
install_packages() {
    [[ ${#PACKAGES[@]} -eq 0 ]] && { log "No official packages listed, skipping."; return; }
    log "Installing official packages (${#PACKAGES[@]})..."
    run sudo pacman -Syu --needed --noconfirm "${PACKAGES[@]}"
}
 
install_aur_helper() {
    if command -v "$AUR_HELPER" >/dev/null; then
        log "$AUR_HELPER already installed."
        return
    fi
    log "Installing $AUR_HELPER from the AUR..."
    local tmp
    tmp="$(mktemp -d)"
    run git clone "https://aur.archlinux.org/${AUR_HELPER}-bin.git" "$tmp/$AUR_HELPER"
    if ! $DRY_RUN; then
        (cd "$tmp/$AUR_HELPER" && makepkg -si --noconfirm)
    fi
    rm -rf "$tmp"
}
 
install_aur_packages() {
    [[ ${#AUR_PACKAGES[@]} -eq 0 ]] && { log "No AUR packages listed, skipping."; return; }
    install_aur_helper
    log "Installing AUR packages (${#AUR_PACKAGES[@]})..."
    run "$AUR_HELPER" -S --needed --noconfirm "${AUR_PACKAGES[@]}"
}
 
# Move an existing file/dir out of the way before replacing it
backup_existing() {
    local dest="$1" name="$2"
    if [[ -e "$dest" || -L "$dest" ]]; then
        log "  backing up existing $name -> $BACKUP_DIR/$name"
        run mkdir -p "$BACKUP_DIR"
        run mv "$dest" "$BACKUP_DIR/$name"
    fi
}
 
# Symlink src -> dest. Skips if already correctly linked; otherwise any
# existing file/dir/link at dest is moved to the backup dir first.
link_path() {
    local src="$1" dest="$2" name="$3"
    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
        log "  $name already linked, skipping."
        return
    fi
    backup_existing "$dest" "$name"
    log "  $name -> $src"
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
}

link_home_files() {
    [[ ${#HOME_FILES[@]} -eq 0 ]] && return
    log "Linking files into $HOME..."
    local entry repo_name target
    for entry in "${HOME_FILES[@]}"; do
        repo_name="${entry%%:*}"
        target="${entry#*:}"
        if [[ ! -f "$REPO_DIR/$repo_name" ]]; then
            warn "$repo_name not found in repo, skipping."
            continue
        fi
        link_path "$REPO_DIR/$repo_name" "$HOME/$target" "$target"
    done
}
 
link_configs() {
    link_home_files
 
    [[ -d "$CONFIG_SRC" ]] || { warn "No config/ dir in repo, skipping configs."; return; }
 
    local dirs=("${CONFIG_DIRS[@]}")
    if [[ ${#dirs[@]} -eq 0 ]]; then
        # No list given: take every folder and file in config/
        for d in "$CONFIG_SRC"/*; do
            [[ -e "$d" ]] && dirs+=("$(basename "$d")")
        done
    fi
 
    log "Linking configs into $CONFIG_DEST..."
    run mkdir -p "$CONFIG_DEST"
 
    for name in "${dirs[@]}"; do
        local src="$CONFIG_SRC/$name"
 
        if [[ ! -e "$src" ]]; then
            warn "config/$name not found in repo, skipping."
            continue
        fi
 
        link_path "$src" "$CONFIG_DEST/$name" "$name"
    done
}
 
link_themes() {
    [[ ${#THEME_DIRS[@]} -eq 0 ]] && return
    local dest="${XDG_DATA_HOME:-$HOME/.local/share}/themes" name
    log "Linking GTK themes into $dest..."
    run mkdir -p "$dest"
    for name in "${THEME_DIRS[@]}"; do
        if [[ ! -d "$CONFIG_SRC/themes/$name" ]]; then
            warn "config/themes/$name not found in repo, skipping."
            continue
        fi
        link_path "$CONFIG_SRC/themes/$name" "$dest/$name" "themes/$name"
    done
}

# Activate the GTK theme for GTK3 apps (settings.ini) and gsettings
set_gtk_theme() {
    [[ -n "$GTK_THEME_NAME" ]] || return
    log "Setting GTK theme to $GTK_THEME_NAME..."
    local ini="$CONFIG_DEST/gtk-3.0/settings.ini"
    if [[ -f "$ini" ]] && grep -q '^gtk-theme-name=' "$ini"; then
        run sed -i "s/^gtk-theme-name=.*/gtk-theme-name=$GTK_THEME_NAME/" "$ini"
    elif [[ -f "$ini" ]]; then
        run sed -i "/^\[Settings\]/a gtk-theme-name=$GTK_THEME_NAME" "$ini"
    else
        run mkdir -p "$(dirname "$ini")"
        if $DRY_RUN; then
            printf '    [dry-run] write %s\n' "$ini"
        else
            printf '[Settings]\ngtk-theme-name=%s\n' "$GTK_THEME_NAME" > "$ini"
        fi
    fi
    if command -v gsettings >/dev/null; then
        run gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME_NAME" \
            || warn "gsettings failed (no session bus?), only settings.ini was updated."
    fi
}

clone_if_missing() {
    local url="$1" dest="$2"
    if [[ -d "$dest" ]]; then
        log "  $(basename "$dest") already present, skipping."
    else
        log "  cloning $(basename "$dest")"
        run git clone --depth=1 "$url" "$dest"
    fi
}
 
install_ohmyzsh() {
    $INSTALL_OHMYZSH || { log "Oh My Zsh disabled, skipping."; return; }
 
    # zsh + git are prerequisites; --needed makes this a no-op if present
    run sudo pacman -S --needed --noconfirm zsh git
 
    local omz_dir="${ZSH:-$HOME/.oh-my-zsh}"
    local custom="${ZSH_CUSTOM:-$omz_dir/custom}"
 
    log "Installing Oh My Zsh..."
    # Plain git clone instead of the curl|sh installer: same result,
    # no remote script execution, and it never touches your .zshrc.
    clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir"
 
    # Only create a .zshrc if you don't have one (e.g. from your dotfiles)
    if [[ ! -e "$HOME/.zshrc" ]]; then
        log "  no ~/.zshrc found, using Oh My Zsh template"
        run cp "$omz_dir/templates/zshrc.zsh-template" "$HOME/.zshrc"
    fi
 
    local entry
    for entry in "${OMZ_PLUGINS[@]}"; do
        clone_if_missing "${entry#*=}" "$custom/plugins/${entry%%=*}"
    done
    for entry in "${OMZ_THEMES[@]}"; do
        clone_if_missing "${entry#*=}" "$custom/themes/${entry%%=*}"
    done
 
    if $SET_ZSH_DEFAULT; then
        local zsh_path current_shell
        zsh_path="$(command -v zsh || echo /usr/bin/zsh)"
        current_shell="$(getent passwd "$USER" | cut -d: -f7)"
        if [[ "$current_shell" != "$zsh_path" ]]; then
            log "  setting login shell to $zsh_path (takes effect at next login)"
            run sudo chsh -s "$zsh_path" "$USER"
        fi
    fi
}
 
enable_services() {
    [[ ${#SERVICES[@]} -eq 0 ]] && { log "No services listed, skipping."; return; }
    log "Enabling services..."
    for svc in "${SERVICES[@]}"; do
        run sudo systemctl enable --now "$svc"
    done
}
 
# System files (outside $HOME) are copied with root rights, never symlinked.
install_system_files() {
    local unit=libvirt-docker-forward.service
    local src="$REPO_DIR/system"
    if ! command -v iptables >/dev/null || ! command -v docker >/dev/null; then
        warn "iptables or docker not found, skipping libvirt-docker-forward."
        return
    fi
    log "Installing libvirt/Docker forwarding fix..."
    run sudo install -Dm755 "$src/usr/local/bin/libvirt-docker-forward" /usr/local/bin/libvirt-docker-forward
    run sudo install -Dm644 "$src/etc/systemd/system/$unit" "/etc/systemd/system/$unit"
    run sudo systemctl daemon-reload
    run sudo systemctl enable --now "$unit"
}

main() {
    $DRY_RUN && log "DRY RUN - nothing will be changed."
    if $LINKS_ONLY; then
        [[ $EUID -eq 0 ]] && die "Run as your normal user, not root."
        link_configs
        link_themes
        set_gtk_theme
        log "Done (links only)."
        return
    fi
    check_environment
    install_packages
    install_aur_packages
    link_configs
    link_themes
    set_gtk_theme
    install_ohmyzsh
    enable_services
    install_system_files
    log "Done."
}
 
main "$@"


