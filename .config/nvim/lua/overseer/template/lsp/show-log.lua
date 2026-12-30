---@type overseer.TemplateDefinition
return {
  name = "show lsp log",
  builder = function()
    vim.lsp.log.set_level("INFO")
    local logfile = vim.lsp.log.get_filename()
    ---@type overseer.TaskDefinition
    return {
      cmd = { "lnav" },
      args = { logfile },
      components = {
        { "open_output", direction = "horizontal" },
        "default",
      },
    }
  end,
  tags = { require("overseer").TAG.RUN },
  condition = {
    dir = "~/ghq/github.com/eetann/markdown-language-server",
  },
}
