alias rm='gomi'
alias la='ls -F --color -alh'
alias ls='ls -F --color'
alias reload="source ~/.zshrc"
alias echopath="echo $PATH | gsed -e 's/:/\n/g'"
alias manja="man -L ja"
alias manen="man -L en"
alias lg='lazygit --use-config-dir="$HOME/.config/lazygit"'
alias zd='cd ~/dotfiles'
alias zdev='cd ~/ghq/dev/'
alias zeetann='cd ~/ghq/github.com/eetann/'
alias zhome='cd ~/.nb/home/'
alias ml='nvim .memo.local.md'
alias mt='mise watch test'
alias tn="tmux popup -E -w 95% -h 95% -d '#{pane_current_path}' 'nvim'"
alias rrmapw="portless run sh -c 'bun run ~/ghq/github.com/eetann/rrmap/src/cli.ts web --port \$PORT'"
case ${OSTYPE} in
  darwin*)
    alias awk="gawk"
    # nix経由なので元からGNU版のxargsになる
    # alias xargs="gxargs"
    # sedはあえてmacOS標準のまま。GNU sedが必要ならgsedを使う（nix/home/packages.nix）
    ;;
esac
alias idea='nb e idea.md'
based-branch() {
  git show-branch \
    | grep '*' \
    | grep -v "$(git rev-parse --abbrev-ref HEAD)" \
    | head -1 \
    | awk -F'[]~^[]' '{print $2}'
}

# nocorrect
alias ionic='nocorrect ionic'
alias pod='nocorrect pod'
alias ng='nocorrect ng'
