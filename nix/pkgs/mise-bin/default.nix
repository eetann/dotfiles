# mise公式のビルド済みバイナリ
#
# miseはほぼ毎日リリースされ、nixpkgsの更新が1ヶ月以上遅れることがあるため、
# nixpkgsの`mise`は使わずGitHub Releasesのバイナリをそのまま包む。
# `nix flake update` ではmiseは更新されない。
#
# バージョンを上げるときは `update-mise`（bin/update-mise）を実行する。
# 公開から3日以上経ったリリースだけを選んで sources.json を書き換えるので、
# sources.json は手で編集しない。
{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  writableTmpDirAsHomeHook,
}:
let
  sources = lib.importJSON ./sources.json;
  inherit (stdenvNoCC.hostPlatform) system;
  platform = sources.platforms.${system} or (throw "mise-bin: ${system} には対応していません");
in
stdenvNoCC.mkDerivation {
  # nvdの差分表示でnixpkgs版のmiseと同じパッケージとして扱われるよう、名前を揃える
  pname = "mise";
  inherit (sources) version;

  src = fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${sources.version}/mise-v${sources.version}-${platform.target}.tar.xz";
    inherit (platform) sha256;
  };

  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook # 補完の生成時にmiseがHOMEへ書き込めるようにする
  ];

  # stripするとmacOSのコード署名が壊れて起動できなくなる
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/mise $out/bin/mise
    installManPage man/man1/mise.1

    # 更新はNix経由で行うので `mise self-update` を無効にする（nixpkgs版と同じ方法）
    mkdir -p $out/lib/mise
    touch $out/lib/mise/.disable-self-update

    # 配布物にzsh補完が入っていないため生成する
    $out/bin/mise completion zsh > _mise
    installShellCompletion --zsh _mise

    runHook postInstall
  '';

  meta = {
    description = "開発ツールのバージョン・環境変数・タスクを管理するCLI（公式バイナリ）";
    homepage = "https://github.com/jdx/mise";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "mise";
    platforms = lib.attrNames sources.platforms;
  };
}
