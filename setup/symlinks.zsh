#!/usr/bin/zsh
# Setup the symlinks between ~/.config and this repo

# Print an error message and exit
function exitmessage() { echo $@; exit 1 }

# Make symlink, backing up target if it exists
# simlink DIR TARGET [ TARGET [...] ]
function symlink() {
  local from_dir="$1"; shift
  ln -sfbr --suffix=.bak --target-directory="$from_dir" $@
}

# on zsh the var is HOST but on bash it is HOSTNAME
# but if all else fails just cat the file
host=${HOST:-$(cat /etc/hostname)}
# same goes for user
user=${USER:-$USERNAME}

# The path this repo is checked out at
dotfiles=${DOTFILES_REPO:-"$HOME/dotfiles"}
builtin cd "${dotfiles}" || exitmessage "Set \$DOTFILES_REPO if the repo isn't at ~/dotfiles"

# ZDOTDIR is the only real thing we can check for this
[[ -n "${ZDOTDIR}" ]] || exitmessage "\$ZDOTDIR is not set. Make sure to set up the system wide config first."

# Bootstrap XDG_CONFIG_HOME and setup environment.d
# See environment.d(5) for details
XDG_CONFIG_HOME=${XDG_CONFIG_HOME:="$HOME/.config"}
mkdir -p "${XDG_CONFIG_HOME}/environment.d"
symlink "${XDG_CONFIG_HOME}/environment.d" ./environment.d/10-xdg-base-dirs.conf
# Pull in the XDG varables and export them
source "${XDG_CONFIG_HOME}/environment.d/10-xdg-base-dirs.conf" ||
  exitmessage "Error reading XDG vars from environment.d"
export XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME

# Create symlinks for bash
symlink "${HOME}" ./bash/.bashrc
symlink "${HOME}" ./bash/.bash_profile

# Create symlinks for zsh
mkdir -p "${ZDOTDIR}"
symlink "${ZDOTDIR}" ./zsh/.*
symlink "${ZDOTDIR}" ./zsh/keybinds.zsh
symlink "${ZDOTDIR}" ./zsh/kitty.zsh
symlink "${ZDOTDIR}" ./zsh/${host}.zsh

# Make sure zsh reads $ZDOTDIR/.zshrc
mv "${HOME}/.zshrc" "${HOME}/.zshrc.bak" 2>/dev/null

# make a couple dirs that just need to exist
mkdir -p "${HOME}/.local/bin"
mkdir -p "${XDG_DATA_HOME}/applications"
mkdir -p "${XDG_STATE_HOME}/bash"
mkdir -p "${XDG_STATE_HOME}/zsh"
mkdir -p --mode=700 "${XDG_CONFIG_HOME}/credstore.encrypted"

# Simple Links
symlink "${XDG_CONFIG_HOME}" ./starship.toml
symlink "${XDG_CONFIG_HOME}" ./hyfetch.json
symlink "${XDG_CONFIG_HOME}" ./fastfetch
symlink "${XDG_CONFIG_HOME}" ./kitty
symlink "${XDG_CONFIG_HOME}" ./msedit
symlink "${XDG_CONFIG_HOME}" ./fzf
symlink "${XDG_CONFIG_HOME}" ./xdg-desktop-portal
symlink "${XDG_CONFIG_HOME}" ./zed

# Assets (images, etc.)
symlink "${XDG_CONFIG_HOME}" ./assets
ln -sfbr --suffix=.bak "${XDG_CONFIG_HOME}/assets/${user}_profilepic.png" "${XDG_CONFIG_HOME}/profilepic.png"

# Yazi
mkdir "${XDG_CONFIG_HOME}/yazi"
symlink "${XDG_CONFIG_HOME}/yazi" ./yazi/*
cp -fLT --remove-destination ./yazi/package.toml "${XDG_CONFIG_HOME}/yazi/package.toml"
if (command -pv ya); then
  echo
  ya pkg install --discard
  echo
else
  echo
  print "run \e[96mya pkg install\e[0m to install yazi plugins"
  echo
fi

# Desktop files
symlink "${XDG_DATA_HOME}/applications" ./desktop/unicode-picker.desktop

# Scripts
symlink "${HOME}/.local/bin" ./scripts/unicode-panel.sh

echo
echo "THIS SCRIPT IS WIP"
echo "All other links need to be created by hand"

# SDDM
echo
echo "Manualy add profile pic to /usr/share/sddm/faces as ${user}.face.icon to get it to show up in SDDM"
echo "sudo ln -s \$XDG_CONFIG_HOME/profilepic.png /usr/share/sddm/faces/${user}.face.icon"
echo "sudo setfacl -m u:sddm:r /usr/share/sddm/faces/${user}.face.icon"
echo
