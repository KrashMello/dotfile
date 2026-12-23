#!/usr/bin/env bash

XDG_CONFIG_HOME=$HOME/.config
XDG_CONFIG_KM=$XDG_CONFIG_HOME/km
CONFIG_EWW=$XDG_CONFIG_HOME/eww
CONFIG_KITTY=$XDG_CONFIG_HOME/kitty
CONFIG_ROFI=$XDG_CONFIG_HOME/rofi
CONFIG_QTILE=$XDG_CONFIG_HOME/qtile
DOT_DIR="$(pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

CONFIG_FILE="$DOT_DIR/install_config.json"

# Mensaje de bienvenida
printf "${GREEN}░█░█░█▀▄░█▀█░█▀▀░█░█░█▄█░█▀▀░█░░░█░░░█▀█${NC}\n"
printf "${GREEN}░█▀▄░█▀▄░█▀█░▀▀█░█▀█░█░█░█▀▀░█░░░█░░░█░█${NC}\n"
printf "${GREEN}░▀░▀░▀░▀░▀░▀░▀▀▀░▀░▀░▀░▀░▀▀▀░▀▀▀░▀▀▀░▀▀▀${NC}\n"
printf "${GREEN}░█▀▄░█▀█░▀█▀░█▀▀░▀█▀░█░░░█▀▀            ${NC}\n"
printf "${GREEN}░█░█░█░█░░█░░█▀▀░░█░░█░░░█▀▀            ${NC}\n"
printf "${GREEN}░▀▀▀░▀▀▀░░▀░░▀░░▀▀▀░▀▀▀░▀▀▀            ${NC}\n"
printf "${GREEN}░▀█▀░█▀█░█▀▀░▀█▀░█▀█░█░░░█░░░█▀▀░█▀▄    ${NC}\n"
printf "${GREEN}░░█░░█░█░▀▀█░░█░░█▀█░█░░░█░░░█▀▀░█▀▄    ${NC}\n"
printf "${GREEN}░▀▀▀░▀░▀░▀▀▀░░▀░░▀░▀▀▀░▀▀▀░▀▀▀░▀░▀    ${NC}\n"
printf "\nEmpezemos con la instalacion 🔃\n"

if ! command -v jq >/dev/null 2>&1; then
  printf "${GREEN}instalando dependencia jq ${NC}\n"
  echo -e "\nInstalando paquetes development-tools 🔃"
  sudo dnf group install development-tools -y
  sudo dnf install jq -y
fi

get_json() {
  local key=$1
  jq -r ".$key" "$CONFIG_FILE"
}

set_json() {
  local key=$1
  local value=$2
  local tmp
  tmp="$(mktemp)"
  jq --arg val "$value" ".$key = \$val" "$CONFIG_FILE" > "$tmp" && mv "$tmp" "$CONFIG_FILE"
}

set_json_array() {
  local key=$1
  shift
  local tmp pkgs_json
  pkgs_json="$(printf '%s\n' "$@" | jq -R . | jq -s '.')"
  tmp="$(mktemp)"
  jq --arg key "$key" --argjson pkgs "$pkgs_json" '.[$key] = $pkgs' "$CONFIG_FILE" > "$tmp" && mv "$tmp" "$CONFIG_FILE"
}

# --- TUI: revisar y editar la configuración antes de instalar ---
edit_config() {
  while true; do
    clear
    local install_dnf install_brew set_zsh install_zshrc copy_configs apply_theme
    install_dnf="$(get_json install_dnf_dependencies)"
    install_brew="$(get_json install_brew_dependencies)"
    set_zsh="$(get_json set_zsh_default_shell)"
    install_zshrc="$(get_json install_zshrc)"
    copy_configs="$(get_json copy_dotfiles_configs)"
    apply_theme="$(get_json apply_theme)"

    printf "${BLUE}=== Configuración de instalación ===${NC}\n"
    printf "1. Instalar dependencias dnf:    [%s]\n" "$install_dnf"
    printf "2. Instalar dependencias brew:   [%s]\n" "$install_brew"
    printf "3. Establecer zsh como shell:    [%s]\n" "$set_zsh"
    printf "4. Instalar zshrc:               [%s]\n" "$install_zshrc"
    printf "5. Copiar configuraciones:       [%s]\n" "$copy_configs"
    printf "6. Aplicar tema:                 [%s]\n" "$apply_theme"
    printf "7. Editar paquetes dnf\n"
    printf "8. Editar paquetes brew\n"
    printf "9. Continuar con la instalación\n"
    printf "10. Salir sin instalar\n"
    printf "\n"
    read -p "Selecciona una opción: " opcion
    case $opcion in
      1) toggle install_dnf_dependencies ;;
      2) toggle install_brew_dependencies ;;
      3) toggle set_zsh_default_shell ;;
      4) toggle install_zshrc ;;
      5) toggle copy_dotfiles_configs ;;
      6) toggle apply_theme ;;
      7) edit_package_list dnf_requirements ;;
      8) edit_package_list brew_requirements ;;
      9) return 0 ;;
      10) printf "${RED}Saliendo sin instalar.${NC}\n"; exit 0 ;;
      *) printf "${YELLOW}Opción inválida.${NC}\n"; read -p "Presiona Enter para continuar..." ;;
    esac
  done
}

toggle() {
  local key=$1
  local actual
  actual="$(get_json "$key")"
  if [ "$actual" = "true" ]; then
    set_json "$key" "false"
  else
    set_json "$key" "true"
  fi
}

edit_package_list() {
  local key=$1
  local choice idx pkg
  while true; do
    clear
    local packages
    mapfile -t packages < <(get_json "$key" "$CONFIG_FILE" | jq -r '.[]')
    printf "${BLUE}=== Paquetes %s ===${NC}\n" "$key"
    if [ ${#packages[@]} -eq 0 ]; then
      printf "(ninguno)\n"
    else
      idx=1
      for pkg in "${packages[@]}"; do
        printf " %d. %s\n" "$idx" "$pkg"
        idx=$((idx + 1))
      done
    fi
    printf "\na. Agregar paquete\nr <n>. Remover paquete por número\nv. Volver\n"
    read -p "Selecciona: " choice
    case $choice in
      a)
        read -p "Nombre del paquete a agregar: " pkg
        if [ -n "$pkg" ]; then
          packages+=("$pkg")
          set_json_array "$key" "${packages[@]}"
        fi
        ;;
      r)
        read -p "Número del paquete a remover: " idx
        if [ -n "$idx" ] && [ "$idx" -ge 1 ] 2>/dev/null && [ "$idx" -le ${#packages[@]} ] 2>/dev/null; then
          unset 'packages[$((idx - 1))]'
          packages=("${packages[@]}")
          set_json_array "$key" "${packages[@]}"
        else
          printf "${YELLOW}Número inválido.${NC}\n"
          read -p "Presiona Enter para continuar..."
        fi
        ;;
      v) return 0 ;;
      *) printf "${YELLOW}Opción inválida.${NC}\n"; read -p "Presiona Enter para continuar..." ;;
    esac
  done
}

# Leer valores finales del JSON (ya editados por el TUI si se usó)
INSTALL_DNF="$(get_json install_dnf_dependencies)"
INSTALL_BREW="$(get_json install_brew_dependencies)"
SET_ZSH="$(get_json set_zsh_default_shell)"
INSTALL_ZSHRC="$(get_json install_zshrc)"
COPY_CONFIGS="$(get_json copy_dotfiles_configs)"
APPLY_THEME="$(get_json apply_theme)"

install_with_dnf() {
  printf "${GREEN}Instalacion de paquetes${NC}\n"

  if [ "$INSTALL_DNF" = "true" ]; then
    echo -e "\nAgregando a la lista de repositorios lazygit 🔃"
    sudo dnf copr enable atim/lazygit -y
    echo -e "\nAgregando a la lista de repositorios qtile 🔃"
    sudo dnf copr enable frostyx/qtile
    echo -e "\nInstalando dependencias dnf 🔃"
    sudo dnf install "${dnf_packages[@]}"
  fi

  if [ "$INSTALL_BREW" = "true" ]; then
    if [ ! -d /home/linuxbrew ]; then
      echo -e "\nInstalando homebrew 🔃"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >>~/.zshrc
      eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    fi
    echo -e "\nInstalando dependencias brew 🔃"
    brew install "${brew_packages[@]}"
  fi
}

backup_and_copy() {
  local source_dir="$1"
  local config_dir="$2"
  local type="$3"
  case "$type" in
  -f)
    if [ -f "$config_dir/${source_dir##*/}" ]; then
      mv "$config_dir/${source_dir##*/}" "$config_dir/${source_dir##*/}_bak"
    fi
    ;;
  -d)
    if [ -d "$config_dir/${source_dir##*/}" ]; then
      mv "$config_dir/${source_dir##*/}" "$config_dir/${source_dir##*/}_bak"
    fi
    ;;
  esac
  ln -s "$source_dir" "$config_dir"
}

edit_config

# Leer listas de paquetes DESPUÉS del TUI (para usar el JSON ya editado)
mapfile -t dnf_packages < <(get_json "dnf_requirements" "$CONFIG_FILE" | jq -r '.[]')
mapfile -t brew_packages < <(get_json "brew_requirements" "$CONFIG_FILE" | jq -r '.[]')

# Instalación de paquetes
if [ "$INSTALL_DNF" = "true" ] || [ "$INSTALL_BREW" = "true" ]; then
  if command -v dnf >/dev/null 2>&1; then
    install_with_dnf
  else
    echo "❌ no package manager found"
    exit 1
  fi
fi

# Cambiar a zsh si está instalado
if [ "$SET_ZSH" = "true" ]; then
  if command -v zsh >/dev/null 2>&1; then
    sudo chsh -s "$(which zsh)" "$USER"
  fi
fi

# Instalar zshrc
if [ "$INSTALL_ZSHRC" = "true" ]; then
  if command -v zsh >/dev/null 2>&1; then
    backup_and_copy "$DOT_DIR/.zshrc" "$HOME" -f
  fi
fi

# Copiar configuraciones
if [ "$COPY_CONFIGS" = "true" ]; then
  if [ ! -d "$HOME"/.dotfile ]; then
    mkdir -p "$HOME"/.dotfile
  fi
  cp -r "$DOT_DIR/.config" "$HOME"/.dotfile/
  cp -r "$DOT_DIR/.local" "$HOME"/.dotfile/
  cp -r "$DOT_DIR/firefox" "$HOME"/.dotfile/
  cp -r "$DOT_DIR/background" "$HOME"/.dotfile/
  cp -r "$DOT_DIR/.zshrc" "$HOME"/.dotfile/
  DOT_DIR="$HOME"/.dotfile
  backup_and_copy "$DOT_DIR/.config/atac" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/eww" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/fastfetch" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/kitty" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/km" "$XDG_CONFIG_HOME" -d
  if [ -d "$XDG_CONFIG_HOME/km/scripts" ]; then
    sudo chown root:root "$XDG_CONFIG_HOME"/km/scripts/swhkd
    sudo chmod u+s "$XDG_CONFIG_HOME"/km/scripts/swhkd
  fi
  backup_and_copy "$DOT_DIR/.config/nvim" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/qtile" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/rofi" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/yazi" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/zellij" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/.config/systemd" "$XDG_CONFIG_HOME" -d
  backup_and_copy "$DOT_DIR/background" "$(xdg-user-dir PICTURES)" -d
  backup_and_copy "$DOT_DIR/.local/bin/startw" "$HOME/.local/bin" -f

  if [ "$APPLY_THEME" = "true" ]; then
    if [ -d $HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')/chrome ]; then
      backup_and_copy "$DOT_DIR/firefox/chrome" "$HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')" -d
    fi
    chosse="nord"
    if [ "$chosse" != "" ]; then
      echo "@import \"$chosse.rasi\"" >$CONFIG_ROFI/themes/default.rasi
      echo "@import \"themes/$chosse.scss\"" >$CONFIG_EWW/colors.scss
      echo "include $chosse.conf" >$CONFIG_KITTY/themes/default.conf
      kill -SIGUSR1 $(pidof kitty)
      if [ -f $CONFIG_QTILE/config.json ]; then
        echo -e $(jq --arg theme "$chosse" '.theme |= $theme' $CONFIG_QTILE/config.json) >$CONFIG_QTILE/config.json
      fi
      if [ -d $HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')/chrome ]; then
        echo "@import \"./themes/$chosse.css\";" >$HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')/chrome/theme.css
      fi
      images="$(xdg-user-dir PICTURES)/background"
      themes="themes/$(/bin/cat $CONFIG_QTILE/config.json | jq .theme | tr -d '"')"

      gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
      case $chosse in
      "nord")
        wallpaper="$images/$themes/wallhaven-2em38y_1920x1080.png"
        COLOR="#d8dee9"
        ;;
      "batman")
        wallpaper="$images/$themes/wallhaven-01zjqg_1920x1080.png"
        COLOR="#fcef0c"
        ;;
      "catppuccin-mocha")
        wallpaper="$images/$themes/wallhaven-1qkz23_1920x1080.png"
        COLOR="#f5c2e7"
        ;;
      "catppuccin-latte")
        wallpaper="$images/$themes/sky-cat.png"
        COLOR="#4c4f69"
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
        ;;
      "rose-pine-dawn")
        wallpaper="$images/$themes/sky-cat.png"
        COLOR="#d7827e"
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
        ;;
      esac
      if [ ! -f "$XDG_CONFIG_KM"/.wallpaper ]; then
        touch "$XDG_CONFIG_KM"/.wallpaper
      fi
      if [ ! -d "$HOME"/.icons/km ]; then
        mkdir -p "$HOME"/.icons/km
      fi
      echo "$wallpaper" >"$XDG_CONFIG_KM"/.wallpaper

      for icon in "$XDG_CONFIG_KM"/icons/*; do
        svgName=$(echo "$icon" | awk -F/ '{print $NF}')
        /bin/cat "$icon" | sed 's/color="km"/color="'"$COLOR"'"/g' >"$HOME"/.icons/km/"$svgName"
      done
    fi
  fi

  if [ -d $HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')/chrome ]; then
    backup_and_copy "$DOT_DIR/firefox/chrome" "$HOME/.mozilla/firefox/$(/bin/ls $HOME/.mozilla/firefox/ | grep -e '.default-release*$')" -d
  fi
fi

echo -e "\nInstalación completa ✅"
