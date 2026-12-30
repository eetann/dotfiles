local function open_float(_, bufnr)
  vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
end

local function attach_callback(ev)
  local bufopts = { noremap = true, silent = true, buffer = ev.buf }
  vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
  vim.keymap.set("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", bufopts)
  vim.keymap.set("n", "gd", function()
    -- 書き込みが走るとlivereloadなどで面倒なので一旦止める
    -- vim.api.nvim_create_autocmd("CursorMoved", {
    -- 	once = true,
    -- 	callback = function()
    -- 		local bufnr = vim.api.nvim_get_current_buf()
    -- 		local absolute_path = vim.api.nvim_buf_get_name(bufnr)
    -- 		local relative_path = vim.fn.fnamemodify(absolute_path, ":.")
    -- 		vim.api.nvim_buf_set_name(bufnr, relative_path)
    -- 		-- `E13: File exists`が出てしまうので、サイレントで書き込み
    -- 		--   書き込み時のフォーマットは一時的に止めておく
    -- 		local buf_disable_autoformat = vim.b.disable_autoformat
    -- 		vim.b.disable_autoformat = false
    -- 		vim.cmd("silent! write!")
    -- 		vim.b.disable_autoformat = buf_disable_autoformat
    -- 	end,
    -- })
    vim.lsp.buf.definition()
  end, bufopts)
  vim.keymap.set(
    "n",
    "gri",
    "<cmd>lua vim.lsp.buf.implementation()<CR>",
    bufopts
  )
  vim.keymap.set(
    "n",
    "<space>D",
    "<cmd>lua vim.lsp.buf.type_definition()<CR>",
    bufopts
  )
  vim.keymap.set("n", "K", "<cmd>lua vim.lsp.buf.signature_help()<CR>", bufopts)
  vim.keymap.set(
    "i",
    "<C-g>h",
    "<cmd>lua vim.lsp.buf.signature_help()<CR>",
    bufopts
  )
  vim.keymap.set("n", "grn", "<cmd>lua vim.lsp.buf.rename()<CR>", bufopts)
  vim.keymap.set(
    "n",
    "<leader>lc",
    "<cmd>lua vim.diagnostic.open_float()<CR>",
    bufopts
  )
  vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1, on_jump = open_float })
  end, bufopts)
  vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1, on_jump = open_float })
  end, bufopts)
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = "my_nvim_rc",
  callback = function(ev)
    attach_callback(ev)
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  group = "my_nvim_rc",
  pattern = { "yaml" },
  callback = function(ev)
    attach_callback(ev)
  end,
})

-- vim.lsp.log.set_format_func(function(item)
-- 	return (vim.inspect(item):gsub("[\r\n]+", ""))
-- end)

vim.api.nvim_create_user_command("LspLog", function()
  vim.cmd(string.format("edit %s", vim.lsp.log.get_filename()))
end, {
  desc = "Opens the Nvim LSP client log.",
})

vim.api.nvim_create_user_command("LspInfo", function()
  vim.cmd("vertical checkhealth vim.lsp")
end, {})
