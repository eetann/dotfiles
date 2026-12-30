# cc-safety-net: AIエージェントの破壊的なコマンドや秘密ファイルの読み取りを、実行前に止めるフック
# https://github.com/kenryu42/cc-safety-net
#
# Claude Codeは .claude/settings.json、Codexは .codex/hooks.json のPreToolUseから呼ぶ。
# 自作のルールは .config/cc-safety-net/rules にある。
#
# npmの配布物は依存なしのバンドル済みJSなので、展開してnodeのラッパーを作るだけでよい。
#
# バージョンを上げるときの手順（公開から3日以上経ったものを選ぶ）:
#   1. npm view cc-safety-net time で公開日時を確かめ、version を書き換える
#   2. nix store prefetch-file <srcのurl> で出た値を hash に書く
{
  lib,
  stdenvNoCC,
  fetchurl,
  nodejs,
  makeWrapper,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cc-safety-net";
  version = "2.12.3";

  src = fetchurl {
    url = "https://registry.npmjs.org/cc-safety-net/-/cc-safety-net-${finalAttrs.version}.tgz";
    hash = "sha256-J2n1tXdopYsX4i7dFAFj6uSYCnNLw5hEfO0JmVgXF+8=";
  };

  nativeBuildInputs = [ makeWrapper ];

  # CC_SAFETY_NET_HOMEは設定（rules/ と policy.json）の置き場所。
  # 既定の ~/.cc-safety-net には、実行しようとしたコマンドのログも書かれる。
  # dotfilesは公開リポジトリなので、設定だけを ~/.config 側に分けて管理する。
  installPhase = ''
    runHook preInstall

    libdir="$out/lib/cc-safety-net"
    mkdir -p "$libdir"
    cp -r dist package.json LICENSE "$libdir/"

    makeWrapper ${nodejs}/bin/node "$out/bin/cc-safety-net" \
      --run 'export CC_SAFETY_NET_HOME="''${CC_SAFETY_NET_HOME:-$HOME/.config/cc-safety-net}"' \
      --add-flags "$libdir/dist/bin/cc-safety-net.js"

    runHook postInstall
  '';

  meta = {
    description = "AIエージェントの破壊的なコマンドを実行前に止めるフック";
    homepage = "https://github.com/kenryu42/cc-safety-net";
    license = lib.licenses.mit;
    mainProgram = "cc-safety-net";
    platforms = lib.platforms.unix;
  };
})
