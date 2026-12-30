export ZDIR=$HOME/dotfiles/zsh

source $ZDIR/000_path.zsh

# 非対話で.zshrcを読むのは、AIエージェントがシェルのスナップショットを作るときだけ。
# 人間向けの設定が混ざるとAIの想定とコマンドの挙動がずれるため、ここで抜ける
if [[ ! -o interactive ]]; then
  source $ZDIR/ai.zsh
  return
fi

source $ZDIR/001_operation.zsh
# p10kのSSH検出(_p9k_init_ssh)をスキップ（ローカル専用なので不要）
typeset -gix P9K_SSH=0
typeset -gx _P9K_SSH_TTY=$TTY
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source $ZDIR/002_completion.zsh
source $ZDIR/003_plugin.zsh
source $ZDIR/004_alias.zsh

foreach script ($ZDIR/myfunction/*.zsh) {
  source $script
}

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# mise activateの遅延ロード（precmd one-shot）
# 起動時ではなく最初のプロンプト表示直前に初期化する
#
# 注意: mise activate zshの出力には、生成した瞬間の$PATHを
# そのままexport PATH='...'として埋め込んだ行が含まれる。
# このキャッシュはmiseのバージョンが変わるまで使い回されるため、
# キャッシュ生成後にbun/cargo等でグローバルインストールして
# PATHにディレクトリを追加しても、次回シェル起動時にこのキャッシュの
# 古いPATHで上書きされてしまい、新しいコマンドが見つからなくなることがある。
# そうなったら ~/.cache/zsh/mise-activate.*.zsh を削除してシェルを開き直す。
if type mise > /dev/null; then
  _mise_lazy_activate() {
    precmd_functions=(${precmd_functions:#_mise_lazy_activate})
    local _mise_ver=${$(mise version 2>/dev/null)%% *}
    local _mise_cache="${HOME}/.cache/zsh/mise-activate.${_mise_ver}.zsh"
    if [[ ! -f "$_mise_cache" ]]; then
      mise activate zsh > "$_mise_cache"
    fi
    source "$_mise_cache"
  }
  precmd_functions+=(_mise_lazy_activate)
fi
export SKIP_FIREBASE_FIRESTORE_SWIFT=1
