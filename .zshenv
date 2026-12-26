typeset -U path PATH
path=(~/.local/bin $path)
export PATH

# nvim
export EDITOR=nvim
export VISUAL=nvim

# mpd/rmpc
export MPD_HOST="$XDG_RUNTIME_DIR/mpd/socket"
