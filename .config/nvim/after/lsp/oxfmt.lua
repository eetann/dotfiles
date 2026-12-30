---@type vim.lsp.Config
return {
  cmd = require("plugins.lsp.node-modules-cmd")("oxfmt", "--lsp"),
  root_markers = { ".oxfmtrc.json", ".oxfmtrc.jsonc" },
}
