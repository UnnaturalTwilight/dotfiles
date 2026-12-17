#
# $ZDOTDIR/kitty.zsh
#

setopt COMBINING_CHARS

# Loading shell integration over ssh is broken, fix it
export KITTY_INSTALLATION_DIR=${KITTY_INSTALLATION_DIR:="/usr/lib/kitty"}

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

alias copycat='kitten clipboard'
alias kdiff='kitten diff'
alias icat='kitten icat'

# Save the screen to scrollback when clearing
clear-to-scrollback() { builtin print -rn -- $'\r\e[0J\e[H\e[22J' > "$TTY"; }
alias clear='clear-to-scrollback'

clear-to-scrollback-widget() {
  clear-to-scrollback
  zle -K main
  zle send-break
}
zle -N clear-screen clear-to-scrollback-widget

# Switch to a block cursor in overwite mode
function overwrite-mode-cursor() {
  zle .overwrite-mode
  if [[ $ZLE_STATE == *insert* ]] {
    builtin print -n '\e[0 q' > "$TTY"
  } else {  
    builtin print -n '\e[1 q' > "$TTY"
  }
}
zle -N overwrite-mode overwrite-mode-cursor
