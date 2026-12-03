return {
  "petertriho/nvim-scrollbar",
  cond = not vim.g.vscode,
  event = { "VeryLazy" },
  opts = {
    -- 除外していたprompt/cmp_docs/cmp_menu/noiceはv2のデフォルトexcludeに含まれる
    scrollbar = {
      visibility = "active",
      hide_if_all_visible = true,
    },
  },
}
