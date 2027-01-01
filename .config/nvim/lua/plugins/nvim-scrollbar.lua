return {
  "petertriho/nvim-scrollbar",
  cond = not vim.g.vscode,
  event = { "VeryLazy" },
  opts = {
    -- 除外していたprompt/cmp_docs/cmp_menu/noiceはv2のデフォルトexcludeに含まれる
    scrollbar = {
      visibility = "active",
      hide_if_all_visible = true,
      overlap = {
        -- デフォルトのtrueはwrapcolumnオプションがないNeovimだとwrap時に効かず、
        -- 折り返した行の右端の文字がスクロールバーに隠れる
        reserve = "virtual_text",
      },
    },
    providers = {
      -- 大文字入りの単語を*や#で検索してハイライトが残っていると、放置中も
      -- 毎秒60回再描画してCPUを30%前後使い続けるため、検索連携を切る。
      -- SafeStateのたびに走るsmartcaseの判定（7d18dc0で追加）が原因。
      -- 上流で直ったらこの設定は消してよい
      search = false,
    },
  },
}
