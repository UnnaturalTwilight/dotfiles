#
# $ZDOTDIR/kitty.zsh
#

setopt COMBINING_CHARS

if [[ -n "$KITTY_PUBLIC_KEY" ]] {
  # Loading shell integration over ssh is broken, fix it
  export KITTY_INSTALLATION_DIR=${KITTY_INSTALLATION_DIR:="/usr/lib/kitty"}
}

# Load kitty shell integration
if [[ -n "$KITTY_INSTALLATION_DIR" ]] {
  export KITTY_SHELL_INTEGRATION=${KITTY_SHELL_INTEGRATION:="enabled"}
  autoload -Uz -- "$KITTY_INSTALLATION_DIR"/shell-integration/zsh/kitty-integration
  kitty-integration
  unfunction kitty-integration
} 

if [[ ! -v SSH_TTY ]] {
  # Only override on a local shell
  alias ssh='kitten ssh'
}

if [[ "$EDITOR" == "kitten edit-in-kitty" ]] {
  # Don't use edit-in-kitty for editing the command line
  zstyle :zle:edit-command-line editor edit
}


alias copycat='kitten clipboard'
alias kdiff='kitten diff'
alias icat='kitten icat'

# Save the screen to scrollback when clearing
cleartoscrollback() { builtin print -rn -- $'\r\e[0J\e[H\e[22J' >"$TTY"; }
alias clear='cleartoscrollback'

cleartoscrollback-widget() {
  cleartoscrollback
  zle -K main
  zle send-break
}

zle -N clear-screen cleartoscrollback-widget
