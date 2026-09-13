local brew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"
if [[ -d "$brew_prefix/opt" ]]; then
  for gnubin in "$brew_prefix"/opt/*/libexec/gnubin(N/); do
    export PATH="$gnubin:$PATH"
  done
fi

