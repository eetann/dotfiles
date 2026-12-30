---プロジェクトのnode_modules/.binにあるLSPサーバーを起動する`cmd`を作る
---
---モノレポではroot_dirがサブパッケージでも、node_modulesはリポジトリのルートにしか
---無いことがあるため、root_dirから上へ順に探す。
---@param name string 実行ファイル名
---@param ... string サーバーに渡す引数
---@return fun(dispatchers: vim.lsp.rpc.Dispatchers, config: vim.lsp.ClientConfig): vim.lsp.rpc.Client?
return function(name, ...)
  local args = { ... }
  return function(dispatchers, config)
    local dirs = vim.fs.find("node_modules", {
      path = config.root_dir,
      upward = true,
      limit = math.huge,
    })
    for _, dir in ipairs(dirs) do
      local bin = vim.fs.joinpath(dir, ".bin", name)
      if vim.fn.executable(bin) == 1 then
        return vim.lsp.rpc.start(
          { bin, unpack(args) },
          dispatchers,
          { cwd = config.root_dir }
        )
      end
    end
    -- 未インストールのプロジェクトでエラーを出さないよう、nilを返して起動をやめる
    return nil
  end
end
