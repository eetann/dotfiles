---@type vim.lsp.Config
return {
  cmd = require("plugins.lsp.node-modules-cmd")("biome", "lsp-proxy"),
  root_markers = { "biome.json", "biome.jsonc" },
}
