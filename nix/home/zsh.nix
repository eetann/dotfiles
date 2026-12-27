# zsh プラグインを~/.zsh/plugins/に配置
{ pkgs, lib, ... }:
let
  # nixpkgsにないプラグイン
  zeno-zsh = pkgs.fetchFromGitHub {
    owner = "yuki-yano";
    repo = "zeno.zsh";
    rev = "490121876701f472e7596b606048a7e1b73b5b03";
    hash = "sha256-sCZjmx13YjdUVJeG/OZ/O5hx34k5mo1enDS7smUv1K8=";
  };

  # gitstatus(powerlevel10kのgit表示)が使うフォーク版libgit2は、clang 23で
  # incompatible-pointer-typesのエラーになりビルドできないため、警告に下げて回避する。
  # Linux(gcc)では不要なリビルドを避けるためnixpkgsのものをそのまま使う。
  # nixpkgs側で修正されたら、この上書きは消して pkgs.zsh-powerlevel10k に戻す
  gitstatus = pkgs.gitstatus.override {
    callPackage =
      path: args:
      (pkgs.callPackage path args).overrideAttrs (old: {
        env = (old.env or { }) // {
          NIX_CFLAGS_COMPILE = toString [
            (old.env.NIX_CFLAGS_COMPILE or "")
            "-Wno-error=incompatible-pointer-types"
          ];
        };
      });
  };
  zsh-powerlevel10k =
    if pkgs.stdenv.cc.isClang then
      pkgs.zsh-powerlevel10k.override { inherit gitstatus; }
    else
      pkgs.zsh-powerlevel10k;
in
{
  # nixpkgsのプラグインを~/.zsh/plugins/に配置
  home.file.".zsh/plugins/zsh-autosuggestions".source =
    "${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions";
  home.file.".zsh/plugins/fast-syntax-highlighting".source =
    "${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting";
  home.file.".zsh/plugins/powerlevel10k".source =
    "${zsh-powerlevel10k}/share/zsh/themes/powerlevel10k";
  home.file.".zsh/plugins/fzf".source = "${pkgs.fzf}/share/fzf";

  # zenoはdenoを `--node-modules-dir=auto` で起動するため、
  # deno.jsonと同じ場所(=ソースディレクトリ)に node_modules を書き込もうとする。
  # /nix/store は読み取り専用なので symlink ではなく書き込み可能なコピーとして配置する。
  home.activation.installZeno = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.zsh/plugins"
    run rm -rf "$HOME/.zsh/plugins/zeno"
    run cp -r ${zeno-zsh} "$HOME/.zsh/plugins/zeno"
    run chmod -R u+w "$HOME/.zsh/plugins/zeno"
    # node_modulesを作り直した直後は依存パッケージ未キャッシュの状態になり、
    # シェル初回起動時のzeno-init(deno cache)が--quietなしのログを出して
    # zleのプロンプトを壊すことがあるため、activation時に事前キャッシュしておく。
    # deno 2.9.6以降は `--` の後ろのファイルを引数として扱わず何もせず終了するため、`--` は付けない
    run ${pkgs.deno}/bin/deno cache --node-modules-dir=auto --no-lock --no-check \
      "$HOME/.zsh/plugins/zeno/src/cli.ts" || true
  '';

  # zsh-completionsはfpath用（補完定義群）
  home.file.".zsh/completions".source = "${pkgs.zsh-completions}/share/zsh/site-functions";

  # zenoのhistory機能が依存するjsr:@db/sqliteは、デフォルトでGitHub Releaseの
  # プリビルドsqlite3バイナリをFFI経由でロードするが、そのバイナリはNixOS-WSL環境で
  # sqlite3_mallocのような基本的なメモリ確保処理を呼ぶだけでSIGSEGVを起こす
  # (Nixpkgsがビルドしたlibsqlite3.soでは同じ呼び出しが問題なく動作することを確認済み)。
  # DENO_SQLITE_PATHで明示的にNixpkgs版を指定することで回避する。
  # Nixストアパスは動的なため、zsh側の静的ファイルに直接書けず、ここで
  # 環境変数定義ファイルとして書き出し、zsh/plugin/zeno.zshからsourceする。
  home.file.".zsh/nix-env.zsh".text = ''
    export DENO_SQLITE_PATH="${pkgs.sqlite.out}/lib/libsqlite3${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}"
  '';
}
