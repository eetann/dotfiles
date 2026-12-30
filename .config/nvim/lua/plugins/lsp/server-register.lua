-- サーバー本体は nix/home/neovim.nix で入れる。
-- biome・oxc系だけはプロジェクトのnode_modulesにあるものを使う
local servers = {
  "astro",
  "biome",
  "cssls",
  "eslint",
  "jsonls",
  "lua_ls",
  "nixd",
  "oxc_lsp", -- 古い
  "oxfmt",
  "oxlint",
  "ts_ls",
  "yamlls",
  -- "markdown-language-server", -- disabled by default
  -- "ts_ls_for_without_install", -- disabled by default
}
vim.lsp.enable(servers)
