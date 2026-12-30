# CLIパッケージ定義
# Brewfileから移行したパッケージをここで管理
{
  pkgs,
  inputs,
  lib,
  ...
}:
{
  home.packages =
    with pkgs;
    [
      # CLIツール
      awscli2
      ssm-session-manager-plugin
      bat
      bun
      delta
      deno
      direnv
      dust
      fd
      ffmpeg
      figlet
      findutils
      fzf
      gawk
      ghq
      git # NixOS側にはシステムgitがないため明示的に追加
      git-lfs
      # GNU sedは`gsed`という名前でだけ公開する。`sed`自体は各OSの標準のまま使う
      # （macOSはBSD sed、NixOSはシステムに入っているGNU sed）。
      # gnusedを丸ごと入れるとmacOSでも`sed`がGNU版になり、AIが端末に合わないsedを使ってしまうため
      (runCommandLocal "gsed" { } ''
        mkdir -p $out/bin
        ln -s ${gnused}/bin/sed $out/bin/gsed
      '')
      go
      gomi
      jq
      lazygit
      luarocks
      libredwg
      nb
      nodejs
      nvd # Nixプロファイルのdiff表示
      opencode
      pinact
      pnpm
      postgresql # psql用。nixpkgsのlibpqにはpsqlが含まれないためpostgresqlごと入れる（サーバーは起動しない）
      ripgrep
      shellcheck
      shfmt
      tmux
      tree
      tree-sitter # nvim-treesitterのparserビルドに必要 (:TSUpdate)
      uv
      vhs
      yarn-berry # Yarn Berry(4.x)。pkgs.yarnはYarn Classic(1.x)でnpmMinimalAgeGate(.yarnrc.yml)非対応のため使わない。bin名は同じ"yarn"
      yq

      # rclone - macOS向けにサービス含むパッケージを使用
      rclone

      # フォーマッタ
      nixfmt

      # textlint + AI語彙検出プリセット（nix/pkgs/textlint-ai-ja）。
      # natural-japaneseスキルがPATH上の textlint-ai-ja を呼ぶ（nix/skills/default.nix）
      (callPackage ../pkgs/textlint-ai-ja { })

      # AIエージェントの破壊的なコマンドを止めるフック（nix/pkgs/cc-safety-net）
      (callPackage ../pkgs/cc-safety-net { })

      # mise公式バイナリ（nix/pkgs/mise-bin）。更新は `update-mise` で行う
      (callPackage ../pkgs/mise-bin { })

      # go install で入れていたツール
      mmv
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      orbstack
      terminal-notifier # macOS固有
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      xsel # クリップボード操作。macOSはpbcopy/pbpasteが標準搭載のため不要
      gcc # tree-sitter buildなどCコンパイラが必要な処理向け。macOSはXcode Command Line Toolsのccを使うため不要
      claude-code # NixOSでは公式インストーラーが動かないためnixpkgs経由で導入。macOSは公式インストーラーで最新版を維持
      openssl # portlessがTLS証明書生成に使用。macOSは標準搭載のため不要
    ]
    ++ [
      # AI時代のcurl (github:yusukebe/ax)
      inputs.ax.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
}
