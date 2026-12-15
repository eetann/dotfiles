-- 複数のNeovimを同時に終了したときのShaDa書き込み競合を回避する
--
-- Neovim 0.12系はmain.shadaを「削除してからrename」するため、その隙間に別のNeovimが
-- 終了処理に入るとE137で失敗し、main.shada.tmp.Xが残る。これがa〜zの26個溜まると、
-- 以降は終了のたびにE138と"Press any key to continue"が出る。
-- （端末ごと閉じた場合はキー入力を待ち続けるnvimプロセスが残る）
--
-- 0.13.0で修正済みなので、0.13以降に上げたらこのファイルは削除してよい
-- ref: https://github.com/neovim/neovim/pull/42152
if vim.fn.has("nvim-0.13") == 1 then
  return
end

-- 標準のShaDa書き込みの代わりに保存する。成功したらtrueを返す
local function write_shada()
  local main = vim.o.shadafile
  if main == "" then
    main = vim.fn.stdpath("state") .. "/shada/main.shada"
  end
  -- PIDごとのファイルにマージしてからrenameで置き換える（renameはアトミック）
  local own = ("%s.%d"):format(main, vim.fn.getpid())

  if vim.uv.fs_stat(main) and not vim.uv.fs_copyfile(main, own) then
    return false
  end
  local ok = pcall(vim.cmd.wshada, vim.fn.fnameescape(own))
  if ok and vim.uv.fs_rename(own, main) then
    return true
  end
  vim.uv.fs_unlink(own)
  return false
end

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if vim.o.shada == "" or vim.o.shadafile == "NONE" then
      return
    end
    if write_shada() then
      -- 保存済みなので、この後に走る標準のShaDa書き込みを止める
      vim.o.shada = ""
    end
  end,
  desc = "ShaDaを競合しない方法で保存する",
})
