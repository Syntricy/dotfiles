# Show fastfetch only on a real virtual console (tty) login, never in
# terminal emulators (those use /dev/pts/N).
if [[ -t 0 && "$(tty 2>/dev/null)" == /dev/tty[0-9]* ]]; then
  (( $+commands[fastfetch] )) && fastfetch
fi
