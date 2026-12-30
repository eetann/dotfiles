export GOPATH=$HOME/go
export BUN_INSTALL="$HOME/.bun"
path+=(
  $HOME/dotfiles/bin(N-/)
  $GOPATH(N-/)
  $GOPATH/bin(N-/)
  $HOME/.local/bin(N-/)
  $HOME/.cargo/bin(N-/)
  $HOME/.luarocks/bin(N-/)
  $HOME/.deno/env(N-/)
  /snap/bin(N-/)
  $BUN_INSTALL/bin(N-/)
)

if type nvim > /dev/null; then
  export EDITOR=nvim
  export MANPAGER="nvim +Man!"
else
  export EDITOR=vim
fi

# Rancher Desktop > Preferences > Application > Environment > Manual を設定
path+=($HOME/.rd/bin(N-/))

if [ -e $HOME/Library/Android/sdk ]; then
  export ANDROID_SDK_ROOT=$HOME/Library/Android/sdk
  path+=(
    # avdmanager, sdkmanager
    $ANDROID_SDK_ROOT/tools/bin(N-/)
    # adb, logcat
    $ANDROID_SDK_ROOT/platform-tools(N-/)
    # emulator
    $ANDROID_SDK_ROOT/emulator(N-/)
  )
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# 重複排除とパスの順序維持
typeset -U path PATH


# direnv hookのevalキャッシュ
# キャッシュキーにはバイナリの実パス(Nix storeのhash込み)を使う。
# direnv versionの値だけだとNix更新でstoreパスが変わってもキャッシュキーが
# 変化せず、GC済みの古いstoreパスを参照し続けてエラーになるため。
if type direnv > /dev/null; then
  _direnv_real=$(readlink -f "$(command -v direnv)")
  _direnv_cache="$HOME/.cache/zsh/direnv-hook.${_direnv_real:h:h:t}.zsh"
  if [[ ! -f "$_direnv_cache" ]]; then
    mkdir -p "$HOME/.cache/zsh"
    direnv hook zsh > "$_direnv_cache"
  fi
  source "$_direnv_cache"
  unset _direnv_real _direnv_cache
fi
export LG_CONFIG_FILE="$HOME/dotfiles/.config/lazygit/config.yml"
export CLAUDE_CODE_NO_FLICKER=1
export CLAUDE_CODE_TMUX_TRUECOLOR=1

export OPENCODE_ENABLE_EXA=1

# npm / deno: サプライチェーンアタック対策(公開直後のバージョンのインストールをブロック)
# ~/.npmrcには認証トークン等の秘匿情報が入っており、このdotfilesリポジトリは
# publicなためコミットできない。min-release-ageは環境変数経由で設定する。
# denoも同じ環境変数をフォールバックとして読む
# (優先順位: CLIフラグ → deno.json → .npmrc → この環境変数 → デフォルト)
export NPM_CONFIG_MIN_RELEASE_AGE=3

# terraform: provider（1つ数百MB）をディレクトリごとの.terraformに置かず、共有のキャッシュから
# シンボリックリンクで使う。環境ごと・worktreeごとに同じproviderを持たずに済む。
# このディレクトリがないとterraformがエラーになるので作っておく
export TF_PLUGIN_CACHE_DIR="$HOME/.cache/terraform/plugin-cache"
[[ -d $TF_PLUGIN_CACHE_DIR ]] || mkdir -p "$TF_PLUGIN_CACHE_DIR"
