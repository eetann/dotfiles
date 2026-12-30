# nix-darwinのエントリポイント
#
# darwin-rebuild switch --flake .#eetann-mac で適用
{ inputs, ... }:
{
  imports = [
    ./nix.nix
    ./system.nix
    ./allow-unfree.nix
    ./homebrew.nix
    ./portless.nix
    ../common/ca-blacklist.nix
  ];

  # ホスト名を統一（ターミナル、共有、Bonjour全て）
  networking.hostName = "eetann-mac";
  networking.computerName = "eetann-mac";
  networking.localHostName = "eetann-mac";

  # ↓を指定しないとtmuxのpopupで使えない
  environment.systemPath = [
    "/opt/homebrew/bin"
    "/Users/eetann/dotfiles/bin"
  ];

  # エディタをnvimに設定（デフォルトはnano）
  environment.variables.EDITOR = "nvim";

  # システム設定を適用するユーザー
  system.primaryUser = "eetann";

  # ユーザー設定（home-managerがhomeDirectoryを取得するために必要）
  users.users.eetann = {
    name = "eetann";
    home = "/Users/eetann";
  };

  # home-manager統合
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs; };
  home-manager.users.eetann = {
    imports = [
      inputs.agent-skills.homeManagerModules.default
      (import ../home)
    ];
  };

  # 高速起動のため自前で処理するので不要
  programs.zsh.enableCompletion = false;
  programs.zsh.promptInit = "";
}
