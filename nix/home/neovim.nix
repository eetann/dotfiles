# Neovim本体と、Neovimから使うLSPサーバー・フォーマッタの管理。
# サーバーごとの設定と有効化はLua側で行う（.config/nvim/after/lsp/ と
# .config/nvim/lua/plugins/lsp/server-register.lua）。ここに足すだけでは起動しない。
{ pkgs, lib, ... }:
let
  # biome・oxlint・oxfmtはプロジェクトのnode_modulesにあるものを使うため、ここには入れない
  tools = with pkgs; [
    # LSPサーバー
    astro-language-server
    lua-language-server
    nixd
    typescript-language-server
    vscode-langservers-extracted # cssls, eslint, jsonls
    yaml-language-server

    # フォーマッタ
    prettierd
    stylua
  ];
in
{
  programs.neovim = {
    enable = true;

    # home-managerが ~/.config/nvim/init.lua を生成すると、
    # ~/.config/nvim をディレクトリごとリンクしている default.nix と衝突する
    sideloadInitLua = true;

    withPython3 = false;
    withRuby = false;

    # extraPackagesはPATHの末尾に足すため、~/.bun/bin などに同名のコマンドがあると
    # そちらが優先される。Nixで固定したバージョンを確実に使うため、先頭に足す
    extraWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath tools)
    ];
  };
}
