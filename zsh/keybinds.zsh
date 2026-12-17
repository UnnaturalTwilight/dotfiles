#
# $ZDOTDIR/keybinds.zsh
#

zle -N no-op undefined-key

# Copy text to system clipboard using OSC 52 escape sequence
function osc52-copy() {
  local encoded=$(printf '%s' "$1" | base64 -w 0)
  printf '\e]52;c;%s\e\\' "$encoded" > "$TTY"
}

function copy-buffer-to-clipboard() { osc52-copy "$BUFFER" }
zle -N copy-buffer-to-clipboard

function cut-buffer-to-clipboard() { osc52-copy "$BUFFER"; zle kill-buffer -w }
zle -N cut-buffer-to-clipboard

# Only a lil jank
function select-all() {
  CURSOR=0
  zle set-mark-command
  CURSOR=${#BUFFER}
  zle redisplay
}
zle -N select-all

function shift-select::cut-region() {
  zle kill-region -w
  osc52-copy "$CUTBUFFER"
  zle -K main
}
zle -N shift-select::cut-region

function shift-select::copy-region() {
  zle copy-region-as-kill -w
  osc52-copy "$CUTBUFFER"
}
zle -N shift-select::copy-region

# If the selection region is not active, set the mark at the cursor position,
# switch to the shift-select keymap, and call $WIDGET without 'shift-select::'
# prefix. This function must be used only for shift-select::<widget> widgets.
function shift-select::select-and-invoke() {
  if (( !REGION_ACTIVE )) {
    # Deactivate overwrite mode if it is on
    [[ $ZLE_STATE == *overwrite* ]] && zle overwrite-mode -w
    # Enable shift-select
    zle set-mark-command -w
    zle -K shift-select
  }
  zle ${WIDGET#shift-select::} -w
}

# Invoke $WIDGET without the 'shift-select::' prefix and switch to main keymap
function shift-select::invoke-and-deselect() {
  zle ${WIDGET#shift-select::} -w
  zle -K main
}
zle -N shift-select::kill-region shift-select::invoke-and-deselect
zle -N shift-select::quote-region shift-select::invoke-and-deselect
zle -N shift-select::deactivate-region shift-select::invoke-and-deselect

# Deactivate the selection region, and process input with the main keymap
function shift-select::deselect-and-input() {
  zle deactivate-region -w
  zle -K main
  # Push the typed keys back to the input stack, i.e. process them again,
  # but now with the main keymap.
  zle -U "$KEYS"
}
zle -N shift-select::deselect-and-input

# Delete the contents of the selection region, and process input with the main keymap
function shift-select::kill-region-and-input() {
  zle kill-region -w
  zle -K main
  zle -U "$KEYS"
}
zle -N shift-select::kill-region-and-input

# Autoload my varient if it exists, otherwise fall back to zsh's builtin
autoload -rdUz ${ZDOTDIR}/autoload/edit-command-line
zle -N edit-command-line

# The keymaps use kitty keyboard protocol CSI u sequences where applicable

# Move combos from Ctrl+X to Ctrl+Shift+X
eval "$(bindkey -Lp '^X' | sed 's/\^X/^[[120;6u/')"
bindkey -rp '^X'

## Main keymap bindings
for kcap    seq         widget (
    x       '^[[1;5D'   backward-word             # Ctrl + LeftArrow
    x       '^[[1;5C'   forward-word              # Ctrl + RightArrow
    x       '^[[H'      beginning-of-line         # Home
    x       '^[[F'      end-of-line               # End
    x       '^[[2~'     overwrite-mode            # Insert
    x       '^[[3~'     delete-char               # Delete
    x       '^[[3;5~'   delete-word               # Ctrl + Delete
    x       '^H'        backward-delete-word      # Ctrl + Backspace
    x       '^E'        edit-command-line         # Ctrl + E
    x       '^Z'        undo                      # Ctrl + Z
    x       '^[[122;6u' redo                      # Ctrl + Shift + Z
    x       '^[[99;6u'  copy-buffer-to-clipboard  # Ctrl + Shift + C
    x       '^X'        cut-buffer-to-clipboard   # Ctrl + X
    x       '^Q'        push-line-or-edit         # Ctrl + Q
    x       '^S'        undefined-key             # Ctrl + S
    x       '^V'        undefined-key             # Ctrl + V
    x       '^[v'       vi-quoted-insert          # Alt + V
) {
  bindkey ${terminfo[$kcap]:-$seq} $widget
}

# Create a new keymap for the shift-select
bindkey -N shift-select

# Bind all possible key sequences to deselect-and-input, i.e. it will be used
# as a fallback for "unbound" key sequences.
bindkey -M shift-select -R '^@'-'^?' shift-select::deselect-and-input
# Bind sequences that should overwrite the selection
bindkey -M shift-select -R '!'-"~" shift-select::kill-region-and-input
bindkey -M shift-select ' '        shift-select::kill-region-and-input
bindkey -M shift-select '^[[200~'  shift-select::kill-region-and-input

## Bind Shift sequences in both the main and shift-select keymaps.
for kcap    seq         widget (            # key name
    kLFT    '^[[1;2D'   backward-char       # Shift + LeftArrow
    kRIT    '^[[1;2C'   forward-char        # Shift + RightArrow
    kri     '^[[1;2A'   up-line             # Shift + UpArrow
    kind    '^[[1;2B'   down-line           # Shift + DownArrow
    kHOM    '^[[1;2H'   beginning-of-line   # Shift + Home
    kEND    '^[[1;2F'   end-of-line         # Shift + End
    x       '^[[1;6D'   backward-word       # Shift + Ctrl + LeftArrow
    x       '^[[1;6C'   forward-word        # Shift + Ctrl + RightArrow
    x       '^A'        select-all          # Ctrl + A
) {
  zle -N shift-select::$widget shift-select::select-and-invoke
  bindkey -M main ${terminfo[$kcap]:-$seq} shift-select::$widget
  bindkey -M shift-select ${terminfo[$kcap]:-$seq} shift-select::$widget
}

## Bind keys in the shift-select keymap.
for kcap    seq         widget (                        # key name
    kdch1   '^[[3~'     shift-select::kill-region       # Delete
    x       '^[[3;5~'   shift-select::kill-region       # Ctrl + Delete
    kbs     '^?'        shift-select::kill-region       # Backspace
    x       '^H'        shift-select::kill-region       # Ctrl + Backspace
    x       '^[[99;6u'  shift-select::copy-region       # Ctrl + Shift + C
    x       '^X'        shift-select::cut-region        # Ctrl + X
    x       '^[[97;6u'  shift-select::deactivate-region # Ctrl + Shift + A
    x       "'"         shift-select::quote-region      # Quote
    x       '"'         shift-select::quote-region      # Shift + Quote
) {
  bindkey -M shift-select ${terminfo[$kcap]:-$seq} $widget
}

# Binds for deja
DEJA_TOGGLE_KEY=''
DEJA_CYCLE_FUZZY_KEY=''
DEJA_CYCLE_FUZZY_BACK_KEY=''
DEJA_TOGGLE_EMPTY_KEY=''
# TODO: It would be neat to somehow have this on the arrow keys without conflicting with other keybinds
# TODO: Maybe figure out how to a context bind to put it on down arrow when not in history
DEJA_CYCLE_KEY='^[.'
DEJA_DISMISS_KEY='^[^['
