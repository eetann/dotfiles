---@type vim.lsp.Config
return {
  cmd = require("plugins.lsp.node-modules-cmd")("oxlint", "--lsp"),
  root_markers = { ".oxlintrc.json", ".oxlintrc.jsonc" },
}
