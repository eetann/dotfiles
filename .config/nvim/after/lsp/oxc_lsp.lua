---@type vim.lsp.Config
return {
  cmd = require("plugins.lsp.node-modules-cmd")("oxc_language_server"),
  root_markers = { ".oxlintrc.json", ".oxlintrc.jsonc" },
}
