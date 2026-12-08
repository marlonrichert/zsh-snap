#!/bin/zsh
emulate -L zsh
setopt err_exit null_glob

local root=${0:A:h:h}
local scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

local capture
capture=$(TMPPREFIX="$scratch/zsh" zsh -f -c '
  zmodload zsh/param/private
  ..znap.tput() { :; }
  autoload -Uz "$1/functions/.znap.prompt"
  .znap.prompt > /dev/null
  print -u2 -- "prompt setup message"
  .znap.prompt.precmd
  print -u2 -- "restored stderr"
' znap-test "$root" 2>&1)

[[ $capture == $'prompt setup message\nrestored stderr' ]] || {
  print -u2 -- "Unexpected stderr: $capture"
  exit 1
}

TMPPREFIX="$scratch/zsh" zsh -f -c '
  zmodload zsh/param/private
  ..znap.tput() { :; }
  autoload -Uz "$1/functions/.znap.prompt"
  .znap.prompt > /dev/null
' znap-test "$root"

local -a leaked=( "$scratch"/zsh* )
(( ! ${#leaked} )) || {
  print -u2 -- "Prompt left temporary files: $leaked"
  exit 1
}
