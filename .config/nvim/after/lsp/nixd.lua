-- オプションの補完・ホバーに使う定義は、このdotfilesのflakeから評価する
local flake = ('(builtins.getFlake "%s")'):format(vim.fn.expand("~/dotfiles"))
local is_mac = vim.fn.has("mac") == 1
local system_options = flake
  .. (
    is_mac and '.darwinConfigurations."eetann-mac".options'
    or '.nixosConfigurations."eetann-wsl".options'
  )

---@type vim.lsp.Config
return {
  settings = {
    nixd = {
      formatting = { command = { "nixfmt" } },
      nixpkgs = { expr = ("import %s.inputs.nixpkgs { }"):format(flake) },
      options = {
        [is_mac and "nix-darwin" or "nixos"] = { expr = system_options },
        ["home-manager"] = {
          expr = system_options .. ".home-manager.users.type.getSubOptions [ ]",
        },
      },
    },
  },
}
